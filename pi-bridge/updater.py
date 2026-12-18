"""Nightly updater for the SortnScan Pi: the Bluetooth bridge and MAULT's sorter controller.

For each source it fetches the newest commit, runs that source's unit tests on the
new code, restarts both services and checks they stay up. Any failure puts every
source back on the commit it was running before. It never runs while the phone has
sent commands in the last 15 minutes, so a sort is never interrupted.
"""

import argparse
import json
import os
import subprocess
import sys
import time
from dataclasses import dataclass
from pathlib import Path

STATE = Path("/var/lib/sortscan")
ACTIVITY_FILE = STATE / "activity"
STATUS_FILE = STATE / "update-status.json"
QUIET_SECONDS = 15 * 60
SERVICES = ("sortscan-controller.service", "sortscan-bridge.service")
HEALTH_WAIT_SECONDS = 12


@dataclass
class Source:
    name: str
    directory: Path
    branch: str
    test_directory: str
    test_command: tuple
    changes_units: bool = False


def default_sources(root):
    return [
        Source(
            name="SortnScan bridge",
            directory=root / "SortnScan",
            branch="main",
            test_directory="pi-bridge",
            test_command=(sys.executable, "-m", "unittest", "test_bridge", "test_updater", "test_gpio_chip"),
            changes_units=True,
        ),
        Source(
            name="MAULT controller",
            directory=root / "mault",
            branch=os.environ.get("SORTSCAN_CONTROLLER_BRANCH", "master"),
            test_directory=".",
            test_command=(sys.executable, "-m", "unittest", "scripts.pi.controller.test_controller"),
        ),
    ]


class Runner:
    def run(self, command, cwd=None, check=True):
        result = subprocess.run(command, cwd=cwd, capture_output=True, text=True, timeout=600)
        if check and result.returncode != 0:
            raise RuntimeError(f"{' '.join(map(str, command))} failed: {(result.stderr or result.stdout).strip()[-400:]}")
        return result

    def sleep(self, seconds):
        time.sleep(seconds)


def git(runner, source, *arguments, check=True):
    return runner.run(("git", "-C", str(source.directory), *arguments), check=check)


def head(runner, source):
    return git(runner, source, "rev-parse", "HEAD").stdout.strip()


def recently_active(activity_file, now, quiet_seconds=QUIET_SECONDS):
    try:
        return now - activity_file.stat().st_mtime < quiet_seconds
    except FileNotFoundError:
        return False


def services_healthy(runner):
    runner.sleep(HEALTH_WAIT_SECONDS)
    for service in SERVICES:
        if runner.run(("systemctl", "is-active", "--quiet", service), check=False).returncode != 0:
            return False
    return Path(STATE / "controller.sock").exists() if STATE.exists() else True


def restart(runner, reinstall_units, root):
    if reinstall_units:
        runner.run(("bash", str(root / "SortnScan" / "pi-bridge" / "install.sh"), "--units-only"))
    runner.run(("systemctl", "restart", *SERVICES))


def update(runner, sources, root, now=None, force=False, check_only=False, activity_file=ACTIVITY_FILE):
    now = time.time() if now is None else now
    if not force and recently_active(activity_file, now):
        return {"result": "skipped", "reason": "the sorter was used in the last 15 minutes"}

    pending = []
    for source in sources:
        git(runner, source, "fetch", "--quiet", "--depth", "1", "origin", source.branch)
        current = head(runner, source)
        latest = git(runner, source, "rev-parse", "FETCH_HEAD").stdout.strip()
        if latest != current:
            pending.append((source, current, latest))

    if not pending:
        return {"result": "up-to-date"}
    if check_only:
        return {"result": "available", "sources": [source.name for source, _, _ in pending]}

    switched = []
    try:
        for source, current, latest in pending:
            git(runner, source, "checkout", "--quiet", "--force", latest)
            switched.append((source, current, latest))
            runner.run(source.test_command, cwd=str(source.directory / source.test_directory))
        restart(runner, any(source.changes_units for source, _, _ in switched), root)
        if not services_healthy(runner):
            raise RuntimeError("services did not stay running after the update")
    except Exception as error:
        for source, previous, _ in switched:
            git(runner, source, "checkout", "--quiet", "--force", previous, check=False)
        restart(runner, any(source.changes_units for source, _, _ in switched), root)
        return {"result": "rolled-back", "reason": str(error)}

    return {"result": "updated", "sources": {source.name: latest[:12] for source, _, latest in switched}}


def main():
    parser = argparse.ArgumentParser(description="Update the SortnScan Pi software")
    parser.add_argument("--root", default="/opt/sortnscan", help="folder holding the SortnScan and mault checkouts")
    parser.add_argument("--force", action="store_true", help="update even if the sorter was used recently")
    parser.add_argument("--check", action="store_true", help="only report whether an update is available")
    arguments = parser.parse_args()

    root = Path(arguments.root)
    status = update(Runner(), default_sources(root), root, force=arguments.force, check_only=arguments.check)
    status["checked_at"] = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())
    print(json.dumps(status), flush=True)
    if not arguments.check:
        STATE.mkdir(parents=True, exist_ok=True)
        STATUS_FILE.write_text(json.dumps(status, indent=2) + "\n")
    return 1 if status["result"] == "rolled-back" else 0


if __name__ == "__main__":
    sys.exit(main())
