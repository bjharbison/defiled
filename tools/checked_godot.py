#!/usr/bin/env python3
"""Stream command output; reject Godot script diagnostics even on exit zero."""
import argparse
import re
import subprocess
import sys

ANSI = re.compile(r"\x1b\[[0-?]*[ -/]*[@-~]")
SCRIPT_FAILURE = re.compile(
    r"\b(?:SCRIPT ERROR:|Parse Error:|Compile Error:|Failed to load script\b|Failed to compile depended scripts\b)",
    re.IGNORECASE,
)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--require-marker")
    parser.add_argument("command", nargs=argparse.REMAINDER)
    args = parser.parse_args()
    command = args.command
    if command and command[0] == "--":
        command = command[1:]
    if not command:
        parser.error("command required after --")
    bad = False
    marker_seen = args.require_marker is None
    with subprocess.Popen(
        command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
        text=True, encoding="utf-8", errors="replace", bufsize=1,
    ) as child:
        for line in child.stdout:
            print(line, end="", flush=True)
            clean = ANSI.sub("", line)
            if SCRIPT_FAILURE.search(clean):
                bad = True
            if args.require_marker is not None and args.require_marker in clean:
                marker_seen = True
        status = child.wait()
    if bad:
        print("Unexpected script diagnostic; rejecting verification.", file=sys.stderr)
    if not marker_seen:
        print(f"Missing completion marker: {args.require_marker}", file=sys.stderr)
    if status:
        return status if status > 0 else 128 - status
    return 1 if bad or not marker_seen else 0


if __name__ == "__main__":
    sys.exit(main())
