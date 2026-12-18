"""Prints the /dev/gpiochip number of the Raspberry Pi's 40-pin header.

MAULT's controller only finds the Pi 5 chip (pinctrl-rp1) by itself. Pi 3 boards use pinctrl-bcm2835 and
Pi 4 boards pinctrl-bcm2711, so the service passes this number as --gpio-chip.
"""

import glob
import sys

HEADER_CHIP_LABELS = ("pinctrl-rp1", "pinctrl-bcm2712", "pinctrl-bcm2711", "pinctrl-bcm2835")


def choose(chips):
    """chips: list of (number, label). Returns the header chip's number, or None."""
    for wanted in HEADER_CHIP_LABELS:
        for number, label in sorted(chips):
            if label == wanted:
                return number
    return None


def list_chips():
    import lgpio

    chips = []
    for path in glob.glob("/dev/gpiochip*"):
        number = int(path.split("gpiochip")[-1])
        handle = lgpio.gpiochip_open(number)
        try:
            chips.append((number, lgpio.gpio_get_chip_info(handle)[3]))
        finally:
            lgpio.gpiochip_close(handle)
    return chips


def main():
    chips = list_chips()
    number = choose(chips)
    if number is None:
        print(f"No Raspberry Pi header GPIO chip found among {chips}", file=sys.stderr)
        return 1
    print(number)
    return 0


if __name__ == "__main__":
    sys.exit(main())
