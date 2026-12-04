"""Bluetooth bridge between the SortScan Android app and the Pi sorter controller.

Advertises the Nordic UART Service, the same BLE service the ESP32 firmware uses,
and relays newline-delimited JSON between the phone and the controller's Unix
socket. The controller does all motion; this process only moves bytes.
"""

import argparse
import asyncio
import contextlib
import hashlib
import time
from pathlib import Path

NUS_SERVICE_UUID = "6e400001-b5a3-f393-e0a9-e50e24dcca9e"
NUS_RX_UUID = "6e400002-b5a3-f393-e0a9-e50e24dcca9e"
NUS_TX_UUID = "6e400003-b5a3-f393-e0a9-e50e24dcca9e"
NOTIFY_CHUNK_BYTES = 20
MAX_LINE_BYTES = 255
ACTIVITY_WRITE_SECONDS = 30


class ActivityMarker:
    """Touches a file while the phone is sending commands, so the updater never restarts mid-sort."""

    def __init__(self, path, clock=time.monotonic):
        self.path = Path(path) if path else None
        self.clock = clock
        self.last_write = None

    def touch(self):
        if self.path is None:
            return False
        now = self.clock()
        if self.last_write is not None and now - self.last_write < ACTIVITY_WRITE_SECONDS:
            return False
        self.last_write = now
        with contextlib.suppress(OSError):
            self.path.touch()
        return True


class LineBuffer:
    def __init__(self, max_line_bytes=MAX_LINE_BYTES):
        self.pending = bytearray()
        self.max_line_bytes = max_line_bytes
        self.overflowed = False

    def feed(self, data):
        lines = []
        for byte in bytes(data):
            if byte in (0x0A, 0x0D):
                if self.overflowed:
                    lines.append(b'{"error":"command too long"}')
                elif self.pending.strip():
                    lines.append(bytes(self.pending))
                self.pending.clear()
                self.overflowed = False
                continue
            if len(self.pending) >= self.max_line_bytes:
                self.overflowed = True
                continue
            self.pending.append(byte)
        return lines


def chunks(line, size=NOTIFY_CHUNK_BYTES):
    data = line if line.endswith(b"\n") else line + b"\n"
    return [data[start:start + size] for start in range(0, len(data), size)]


def advertised_name(machine_id):
    suffix = hashlib.sha256((machine_id + ":sortscan-bridge").encode()).hexdigest()[:6].upper()
    return f"SortScan Pi {suffix}"


class Bridge:
    def __init__(self, socket_path, name, activity=None):
        self.socket_path = socket_path
        self.activity = activity or ActivityMarker(None)
        self.name = name
        self.server = None
        self.writer = None
        self.from_phone = LineBuffer()
        self.notify_lock = asyncio.Lock()
        self.loop = None

    async def start_ble(self):
        from bless import BlessServer, GATTAttributePermissions, GATTCharacteristicProperties

        self.loop = asyncio.get_running_loop()
        self.server = BlessServer(name=self.name, loop=self.loop)
        self.server.read_request_func = lambda characteristic, **kwargs: characteristic.value
        self.server.write_request_func = self.on_write
        await self.server.add_new_service(NUS_SERVICE_UUID)
        await self.server.add_new_characteristic(
            NUS_SERVICE_UUID,
            NUS_RX_UUID,
            GATTCharacteristicProperties.write | GATTCharacteristicProperties.write_without_response,
            None,
            GATTAttributePermissions.writeable,
        )
        await self.server.add_new_characteristic(
            NUS_SERVICE_UUID,
            NUS_TX_UUID,
            GATTCharacteristicProperties.notify | GATTCharacteristicProperties.read,
            None,
            GATTAttributePermissions.readable,
        )
        await self.server.start()
        print(f"Advertising as {self.name}", flush=True)

    def on_write(self, characteristic, value, **kwargs):
        if str(characteristic.uuid).lower() != NUS_RX_UUID:
            return
        self.loop.call_soon_threadsafe(self.forward, bytes(value))

    def forward(self, value):
        for line in self.from_phone.feed(value):
            self.activity.touch()
            if line.startswith(b'{"error"'):
                self.loop.create_task(self.notify(line))
            elif self.writer is None:
                self.loop.create_task(
                    self.notify(b'{"error":"controller offline","reason":"sorter controller is not running"}'))
            else:
                self.writer.write(line + b"\n")

    async def notify(self, line):
        async with self.notify_lock:
            characteristic = self.server.get_characteristic(NUS_TX_UUID)
            for part in chunks(line):
                characteristic.value = bytearray(part)
                self.server.update_value(NUS_SERVICE_UUID, NUS_TX_UUID)
                await asyncio.sleep(0.01)

    async def relay_controller(self):
        while True:
            try:
                reader, writer = await asyncio.open_unix_connection(self.socket_path)
            except (FileNotFoundError, ConnectionRefusedError, OSError):
                await asyncio.sleep(2)
                continue
            self.writer = writer
            print(f"Connected to controller at {self.socket_path}", flush=True)
            try:
                while True:
                    raw = await reader.readline()
                    if not raw:
                        break
                    await self.notify(raw.rstrip(b"\r\n"))
            except (ConnectionError, OSError):
                pass
            finally:
                self.writer = None
                with contextlib.suppress(ConnectionError, OSError):
                    writer.close()
                    await writer.wait_closed()
            print("Controller connection lost; retrying", flush=True)
            await asyncio.sleep(1)


async def run(arguments):
    machine_id = Path("/etc/machine-id").read_text().strip() if Path("/etc/machine-id").exists() else "sortscan"
    bridge = Bridge(arguments.socket, arguments.name or advertised_name(machine_id), ActivityMarker(arguments.activity_file))
    await bridge.start_ble()
    await bridge.relay_controller()


def main():
    parser = argparse.ArgumentParser(description="SortScan Bluetooth bridge for the Pi sorter controller")
    parser.add_argument("--socket", required=True, help="controller Unix socket path")
    parser.add_argument("--name", help="Bluetooth name to advertise")
    parser.add_argument("--activity-file", help="file touched while the phone sends commands (read by the updater)")
    asyncio.run(run(parser.parse_args()))


if __name__ == "__main__":
    main()
