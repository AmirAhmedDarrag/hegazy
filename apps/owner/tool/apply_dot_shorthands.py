#!/usr/bin/env python3
"""Context-safe dot shorthands (Dart 3.11+). Skips comments heuristic: whole-file regex only on safe forms."""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SKIP_DIRS = {".dart_tool", "build", ".git"}

REPLACEMENTS: list[tuple[re.Pattern[str], str]] = [
    (re.compile(r"mainAxisAlignment:\s*MainAxisAlignment\."), "mainAxisAlignment: ."),
    (re.compile(r"crossAxisAlignment:\s*CrossAxisAlignment\."), "crossAxisAlignment: ."),
    (re.compile(r"mainAxisSize:\s*MainAxisSize\."), "mainAxisSize: ."),
    (re.compile(r"textAlign:\s*TextAlign\."), "textAlign: ."),
    (re.compile(r"overflow:\s*TextOverflow\."), "overflow: ."),
    (re.compile(r"textBaseline:\s*TextBaseline\."), "textBaseline: ."),
    (re.compile(r"verticalDirection:\s*VerticalDirection\."), "verticalDirection: ."),
    (re.compile(r"direction:\s*ShimmerDirection\."), "direction: ."),
    (re.compile(r"fit:\s*BoxFit\."), "fit: ."),
    (re.compile(r"blendMode:\s*BlendMode\."), "blendMode: ."),
    (re.compile(r"alignment:\s*Alignment\."), "alignment: ."),
    (re.compile(r"fontWeight:\s*FontWeight\."), "fontWeight: ."),
    (re.compile(r"refreshStyle:\s*RefreshStyle\."), "refreshStyle: ."),
    (re.compile(r"loadStyle:\s*LoadStyle\."), "loadStyle: ."),
    (re.compile(r"contentType:\s*AndroidContentType\."), "contentType: ."),
    (re.compile(r"usageType:\s*AndroidUsageType\."), "usageType: ."),
    (re.compile(r"audioFocus:\s*AndroidAudioFocus\."), "audioFocus: ."),
    (re.compile(r"await\s+p\.setPlayerMode\(PlayerMode\."), "await p.setPlayerMode(."),
    (re.compile(r"await\s+_player\.setPlayerMode\(PlayerMode\."), "await _player.setPlayerMode(."),
    (re.compile(r"==\s*TargetPlatform\."), "== ."),
    (re.compile(r"==\s*Brightness\."), "== ."),
    (re.compile(r"!=\s*Brightness\."), "!= ."),
    (re.compile(r"==\s*RefreshStatus\."), "== ."),
    (re.compile(r"!=\s*RefreshStatus\."), "!= ."),
    (re.compile(r"==\s*AnimationStatus\."), "== ."),
    (re.compile(r"shape\s*=\s*BoxShape\."), "shape = ."),
    (re.compile(r"shape\s*==\s*BoxShape\."), "shape == ."),
    (re.compile(r"case\s+LoadStatus\."), "case ."),
    # ThemeMode: only switch / ternary RHS patterns (not .values)
    (re.compile(r"ThemeMode\.(dark|light|system)\s*=>"), r".\1 =>"),
    (re.compile(r"=>\s*ThemeMode\.(dark|light|system)(?=\s*[,;}\)])"), r"=> .\1"),
    (re.compile(r"\b_themeMode\s*=\s*ThemeMode\.(dark|light|system)\b"), r"_themeMode = .\1"),
    (re.compile(r"_themeMode\s*==\s*ThemeMode\.(dark|light|system)\b"), r"_themeMode == .\1"),
    (re.compile(r"orElse:\s*\(\)\s*=>\s*ThemeMode\.(dark|light|system)\b"), r"orElse: () => .\1"),
]


def should_skip(path: Path) -> bool:
    parts = path.parts
    return any(p in SKIP_DIRS for p in parts) or path.name.endswith(".g.dart")


def process_file(path: Path) -> bool:
    text = path.read_text(encoding="utf-8")
    orig = text
    for pat, repl in REPLACEMENTS:
        text = pat.sub(repl, text)
    if text != orig:
        path.write_text(text, encoding="utf-8")
        return True
    return False


def main() -> None:
    changed = 0
    for path in ROOT.rglob("*.dart"):
        if should_skip(path):
            continue
        if process_file(path):
            print(path.relative_to(ROOT))
            changed += 1
    print(f"Updated {changed} files", file=sys.stderr)


if __name__ == "__main__":
    main()
