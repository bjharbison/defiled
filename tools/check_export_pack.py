#!/usr/bin/env python3
"""Inspect an unencrypted Godot 4.4 PCK v2 directory; fail closed on unknown paths."""
import argparse
import re
import struct
from pathlib import Path

RUNTIME_ROOTS = {"core", "audio", "assets", "player", "world", "horror",
                 "investigation", "ui", "npc", "levels", "story"}
RUNTIME_EXTENSIONS = {".gd", ".gdc", ".tscn", ".scn", ".tres", ".res", ".remap",
                      ".import", ".uid", ".ctex", ".stex", ".mesh", ".fontdata",
                      ".translation", ".oggvorbisstr", ".sample", ".shader",
                      ".gdshader", ".gdshaderinc", ".tex", ".material", ".json"}
ROOT_FILES = {"project.binary", "project.godot", "default_bus_layout.tres",
              ".godot/global_script_class_cache.cfg", ".godot/uid_cache.bin",
              ".godot/extension_list.cfg"}
BLOCKED_COMPONENTS = {"docs", "source", "inbox", "tools", "tests", "build",
                      "raw", "fixtures", ".git", ".github", "__pycache__"}
SENSITIVE = re.compile(r"(?:secret|credential|password|token|private[_-]?key|novella|manuscript)", re.I)


def validate_path(raw):
    name = raw.removeprefix("res://")
    parts = name.split("/")
    if (not name or "\\" in name or ":" in name or
            any(p in ("", ".", "..") or p.lower() in BLOCKED_COMPONENTS or
                SENSITIVE.search(p) for p in parts)):
        raise ValueError(f"Forbidden pack path: {name}")
    if name in ROOT_FILES:
        return name
    if parts[0] == ".godot":
        if len(parts) < 3 or parts[1] not in {"exported", "imported"}:
            raise ValueError(f"Unknown generated pack path: {name}")
        if re.search(r"\.(pdf|blend|psd|xcf|zip|pem|key)(?:[.-]|$)", name, re.I):
            raise ValueError(f"Forbidden imported source: {name}")
    elif parts[0] not in RUNTIME_ROOTS or any(p.startswith(".") for p in parts):
        raise ValueError(f"Unapproved runtime path: {name}")
    if Path(name).suffix.lower() not in RUNTIME_EXTENSIONS:
        raise ValueError(f"Unapproved runtime file type: {name}")
    return name


def inspect_pack(path):
    with Path(path).open("rb") as stream:
        def read_exact(n):
            data = stream.read(n)
            if len(data) != n:
                raise ValueError("Truncated PCK directory")
            return data

        magic, version, major, minor, patch, flags, _base = struct.unpack(
            "<4sIIIIIQ", read_exact(32))
        if (magic, version, major, minor, patch) != (b"GDPC", 2, 4, 4, 1) or flags & ~2:
            raise ValueError("Unsupported or encrypted Godot 4.4.1 pack")
        read_exact(64)
        count, = struct.unpack("<I", read_exact(4))
        if not 1 <= count <= 100000:
            raise ValueError("Invalid PCK entry count")
        names = set()
        for _ in range(count):
            length, = struct.unpack("<I", read_exact(4))
            if not 1 <= length <= 16384:
                raise ValueError("Invalid PCK path length")
            raw = read_exact(length).rstrip(b"\0").decode("utf-8")
            if "\0" in raw:
                raise ValueError("Embedded NUL in path")
            name = validate_path(raw)
            if name in names:
                raise ValueError(f"Duplicate pack entry: {name}")
            names.add(name)
            _offset, _size, _digest, file_flags = struct.unpack("<QQ16sI", read_exact(36))
            if file_flags:
                raise ValueError("Encrypted or unsupported file flags")
        if "project.binary" not in names or not (
                {"core/bootstrap.tscn", "core/bootstrap.tscn.remap"} & names):
            raise ValueError("Missing exported project or bootstrap scene")
        for module in (
                "core/bootstrap", "core/game", "core/save", "core/settings", "core/tuning",
                "audio/audio_director", "audio/station_soundscape", "audio/pulse_haptics",
                "assets/asset_table", "player/fp_controller", "player/input_adapter", "player/interactable",
                "world/drift_zone", "world/zone_selector", "world/corridor_lighting",
                "levels/test_corridor/corridor_root", "ui/subtitles", "ui/prompts", "ui/input_glyphs"):
            if module + ".gd" not in names and not ({module + ".gdc", module + ".gd.remap"} <= names):
                raise ValueError(f"Missing required runtime script: {module}")
        for scene in ("levels/test_corridor/test_corridor", "assets/generated/lower_ring_greybox",
                      "player/fp_controller", "ui/corridor_hud", "ui/subtitles", "ui/prompts"):
            if not ({scene + ".tscn", scene + ".tscn.remap"} & names):
                raise ValueError(f"Missing required runtime scene: {scene}")
        return sorted(names)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("pack", type=Path)
    parser.add_argument("--inventory", type=Path, required=True)
    args = parser.parse_args()
    names = inspect_pack(args.pack)
    args.inventory.write_text("\n".join(names) + "\n", encoding="utf-8")
    print(f"Verified {len(names)} approved runtime paths in {args.pack.name}")
