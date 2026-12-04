#!/usr/bin/env python3
"""Static project invariants. Runtime scene loading is in headless_tests.gd."""
from pathlib import Path
import re
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
SKIP_DIRS = {".git", ".godot", "build", "docs"}
TOKEN = re.compile(r'"""[\s\S]*?"""|\'\'\'[\s\S]*?\'\'\'|"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|#[^\n]*')
GLOBAL_RNG = re.compile(r'(?<![\w.])(?:randi|randf)\s*\(')
ASSET_PATH = re.compile(r'res://[^"\x27\n]+\.(?:glb|gltf|obj|fbx|blend|dae|mesh|png|jpe?g|webp|svg|dds|ktx|tga|exr|hdr|bmp|wav|ogg|mp3|flac|sample)(?=["\x27])', re.I)

def check_script(relative, source):
    errors = []
    # Ignore string/comment contents for code-only checks; preserve line count.
    # Keep a non-whitespace marker where a string starts; a leading quoted key
    # is code, not indentation. Blank comments and multiline string interiors.
    code = TOKEN.sub(lambda m: ("" if m.group().startswith("#") else "S") + "\n" * m.group().count("\n"), source)
    for number, line in enumerate(code.splitlines(), 1):
        if line.strip() and " " in re.match(r'^[ \t]*', line).group():
            errors.append(f"{relative}:{number}: use tabs for indentation")
    for match in GLOBAL_RNG.finditer(code):
        errors.append(f"{relative}:{code.count(chr(10), 0, match.start()) + 1}: global RNG is forbidden")
    if relative != "assets/asset_table.gd":
        for token in TOKEN.finditer(source):
            if not token.group().startswith("#") and ASSET_PATH.search(token.group()):
                errors.append(f"{relative}: asset path must be resolved through asset_table.gd")
    return errors

def scan(root):
    errors = []
    for path in sorted(root.rglob("*.gd")):
        relative = path.relative_to(root)
        if not any(part in SKIP_DIRS for part in relative.parts):
            errors.extend(check_script(relative.as_posix(), path.read_text(encoding="utf-8")))
    for name in ("project.godot", "core/game.gd", "core/settings.gd",
                 "audio/audio_director.gd", "assets/asset_table.gd",
                 "assets/LICENSES.md", "tests/headless_tests.gd"):
        if not (root / name).is_file():
            errors.append(f"missing required file: {name}")
    return errors

class ValidatorTests(unittest.TestCase):
    def test_global_rng(self):
        self.assertTrue(check_script("core/a.gd", "func f():\n\trandi()\n"))
        self.assertTrue(check_script("core/a.gd", "func f():\n\trandf()\n"))
        self.assertFalse(check_script("core/a.gd", 'func f():\n\trng.randf()\n\t# randi()\n\tprint("randf()")\n'))
    def test_indentation(self):
        self.assertTrue(check_script("core/a.gd", "func f():\n    pass\n"))
        self.assertFalse(check_script("core/a.gd", "func f():\n\tpass\n"))
    def test_quoted_indentation(self):
        valid = 'var data = {\n\t"quality": "deck",\n}\nfunc f(key):\n\tmatch key:\n\t\t"quality":\n\t\t\tpass\n'
        self.assertFalse(check_script("core/a.gd", valid))
        for tabbed in ['\t"quality": "deck"', '\t\t"quality":']:
            invalid = valid.replace(tabbed, "    " + tabbed.lstrip("\t"), 1)
            self.assertTrue(any("use tabs" in e for e in check_script("core/a.gd", invalid)))
        self.assertTrue(check_script("core/a.gd", 'var data = {\n\t "quality": "deck",\n}\n'))
        self.assertFalse(check_script("core/a.gd", 'func f():\n\t# ignored\n\tprint("""text\n    string contents\n""")\n'))
    def test_asset_table(self):
        source = 'var tex = preload("res://assets/thing.png")\n'
        self.assertTrue(check_script("core/a.gd", source))
        self.assertFalse(check_script("assets/asset_table.gd", source))
        self.assertFalse(check_script("core/a.gd", '# "res://assets/thing.png"\n'))
        self.assertFalse(check_script("core/a.gd", 'var scene = preload("res://levels/a.tscn")\n'))

if __name__ == "__main__":
    suite = unittest.defaultTestLoader.loadTestsFromTestCase(ValidatorTests)
    if not unittest.TextTestRunner(verbosity=2).run(suite).wasSuccessful():
        sys.exit(1)
    failures = scan(ROOT)
    if failures:
        print("\n".join(failures), file=sys.stderr)
        sys.exit(1)
    print("Static project validation passed.")
