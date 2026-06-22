#!/usr/bin/env -S uv run --script
# /// script
# dependencies = ["rich"]
# ///

import sys
from subprocess import run
from rich.pretty import pprint

aliases = {
    "mt": "monadtall",
    "c": "columns",
    "mtrx": "matrix",
    "fl": "floating",
    "p": "plasma",
    "rt": "ratiotile",
    "ss": "screensplit",
    "t": "tile",
    "tt": "treetab",
    "vt": "verticaltile",
    "mtc": "monadthreecol",
    "mw": "monadwide",
    "z": "zoomy",
}

if len(sys.argv) > 2:
    exit(1)

if len(sys.argv) == 1 or sys.argv[1] == "--help" or sys.argv[1] == "-h":
    pprint(aliases, expand_all=True)
else:
    run(
        f"qtile cmd-obj -o group -f setlayout -a {aliases.get(sys.argv[1], sys.argv[1])}",
        shell=True,
    )
