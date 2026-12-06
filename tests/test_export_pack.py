"""M0-7 pack inventory privacy regression tests; run with unittest."""
import importlib.util
import struct
import tempfile
import unittest
from pathlib import Path

SPEC = importlib.util.spec_from_file_location(
    "check_export_pack", Path(__file__).resolve().parents[1] / "tools/check_export_pack.py")
CHECK = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(CHECK)


def pack(paths, flags=0):
    header = struct.pack("<4sIIIIIQ", b"GDPC", 2, 4, 4, 1, flags, 0)
    result = bytearray(header + bytes(64) + struct.pack("<I", len(paths)))
    for name in paths:
        raw = name.encode("utf-8")
        raw += bytes((-len(raw)) % 4)
        result += struct.pack("<I", len(raw)) + raw
        result += struct.pack("<QQ16sI", 0, 0, bytes(16), 0)
    return result


class ExportPrivacyTests(unittest.TestCase):
    modules = ("core/bootstrap", "core/game", "core/save", "core/settings", "core/tuning", "audio/audio_director", "audio/station_soundscape", "audio/pulse_haptics", "assets/asset_table", "player/fp_controller", "player/input_adapter", "player/interactable", "world/drift_zone", "world/zone_selector", "world/corridor_lighting", "levels/test_corridor/corridor_root", "ui/subtitles", "ui/prompts", "ui/input_glyphs")
    scenes = ("core/bootstrap", "levels/test_corridor/test_corridor", "assets/generated/lower_ring_greybox", "player/fp_controller", "ui/corridor_hud", "ui/subtitles", "ui/prompts")
    valid = ["res://project.binary"] + [
        "res://" + m + suffix for m in modules for suffix in (".gd.remap", ".gdc")
    ] + ["res://" + m + ".tscn.remap" for m in scenes]

    def inspect(self, data):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "game.pck"
            path.write_bytes(data)
            return CHECK.inspect_pack(path)

    def test_valid_inventory(self):
        self.assertEqual(len(self.inspect(pack(self.valid))), len(self.valid))

    def test_forbidden_paths(self):
        for path in ("", "res://", "docs/source/novella.pdf", "res://tools/screenshot.gd",
                     "tests/headless_tests.gdc", "assets/inbox/raw.blend",
                     "assets/source/raw.glb", "story/novella.pdf",
                     "core/.env", "core/private.pem", "res://../docs/source.txt",
                     "res://.git/config", "res://.godot/imported/novella.pdf-abc.res",
                     "res://core/secret.json", "res://tools/bot_player.gdc",\n                     "res://levels/fixtures/cp1.tscn", "res://assets/generated/extra.pdf"):
            with self.subTest(path=path), self.assertRaises(ValueError):
                self.inspect(pack(self.valid + [path]))

    def test_missing_bootstrap_and_duplicate(self):
        for paths in (self.valid[1:], [self.valid[0]], self.valid + [self.valid[0]]):
            with self.assertRaises(ValueError):
                self.inspect(pack(paths))

    def test_required_runtime_dependencies(self):
        for module in self.modules + self.scenes:
            with self.subTest(module=module), self.assertRaises(ValueError):
                self.inspect(pack([p for p in self.valid if not p.startswith("res://" + module + ".")]))

    def test_unsupported_or_truncated(self):
        for data in (pack(self.valid, flags=1), pack(self.valid)[:-1], b"not a pack"):
            with self.assertRaises(ValueError):
                self.inspect(data)


if __name__ == "__main__":
    unittest.main()
