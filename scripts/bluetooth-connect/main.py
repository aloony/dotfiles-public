#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.13"
# ///
import subprocess as sp
import sys
from argparse import ArgumentParser

EXECUTABLE = "bluetoothctl"


def get_args():
    arg_parser = ArgumentParser(
        prog="bluetooth-connect",
        description="Connect to a bluetooth device by name",
    )
    arg_parser.add_argument(
        "device",
        help="Name of the device to connect to. Can be shortened. Case-insensitive",
    )
    args = arg_parser.parse_args()
    return args


def exec(args: list[str]) -> str:
    """
    Runs `EXECUTABLE` with arguments and returns its stdout on success.
    Otherwise throws an error.
    """
    return sp.run(
        (EXECUTABLE, *args),
        capture_output=True,
        encoding="utf-8",
        check=True,
    ).stdout


def main():
    # Get arguments
    args = get_args()
    search_device: str = args.device

    # Get devices
    devices_output: list[str] = exec(["devices"]).splitlines()
    devices = list(
        filter(lambda line: line.split()[0].upper() == "DEVICE", devices_output)
    )

    # Get our device's MAC adress
    device_mac: str | None = None
    for device in devices:
        device_parts = device.split()
        if " ".join(device_parts[2:]).upper().startswith(search_device.upper()):
            device_mac = device_parts[1]
            break

    # Fail if device was not found
    if device_mac is None:
        print("Error: device not found", file=sys.stderr)
        exit(1)

    # Connect to the device
    exec(["connect", device_mac])


if __name__ == "__main__":
    main()
