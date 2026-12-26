"""Write the Traditional Chinese of locales/zh-Hant.json into every `tr!`.

Run it after merging Enji, which only has Simplified Chinese and English:

    uv run --no-project python scripts/apply_zh_hant.py

A text it has no translation for is listed and the exit status is 1. A value
is the translation, or an object keyed by the English text where one Chinese
text needs two.
"""

import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
TEXT = r'"((?:[^"\\]|\\.)*)"'
ENTRY = re.compile(
    rf'("zh-Hans"\s*=>\s*{TEXT}\s*,)(\s*)(?:"zh-Hant"\s*=>\s*{TEXT}\s*,\s*)?("en"\s*=>\s*{TEXT})'
)


def main() -> int:
    texts = json.loads((ROOT / "locales" / "zh-Hant.json").read_text(encoding="utf-8"))
    missing: set[str] = set()
    used: set[str] = set()

    def translate(match: re.Match[str]) -> str:
        hans, simplified, space, _, tail, english = match.groups()
        shown = texts.get(simplified)
        if isinstance(shown, dict):
            shown = shown.get(english)
        if shown is None:
            missing.add(f"{simplified} | {english}")
            return match[0]
        used.add(simplified)
        return f'{hans}{space}"zh-Hant" => "{shown}",{space}{tail}'

    changed = 0
    for folder in ("modules", "shell"):
        for path in sorted((ROOT / folder).rglob("*.rs")):
            source = path.read_bytes().decode("utf-8")
            result = ENTRY.sub(translate, source)
            if result != source:
                path.write_bytes(result.encode("utf-8"))
                changed += 1
    print(f"{changed} files changed, {len(used)} texts used")
    for text in sorted(texts.keys() - used):
        print(f"no longer used: {text}")
    for text in sorted(missing):
        print(f"missing: {text}")
    return 1 if missing else 0


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main())
