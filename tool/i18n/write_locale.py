"""Writes assets/translations/<code>.json from "key = value" lines read on stdin.

Keys keep the order of en.json, "\\n" in a value becomes a line break, and the script refuses to write when a key is
unknown or when a value's "{}" placeholders do not match the English text. Keys left out fall back to English in the app.

Usage: python3 -I tool/i18n/write_locale.py <code> < lines.txt
"""

import json
import sys

code = sys.argv[1]
english = json.load(open("assets/translations/en.json", encoding="utf-8"))
values = {}
for raw in sys.stdin.read().splitlines():
    if not raw.strip() or raw.lstrip().startswith("#"):
        continue
    key, sep, value = raw.partition(" = ")
    key = key.strip()
    if not sep or key not in english:
        sys.exit(f"Unknown or malformed line: {raw!r}")
    value = value.strip().replace("\\n", "\n")
    if value.count("{}") != english[key].count("{}"):
        sys.exit(f"Placeholder mismatch for {key}: {value!r}")
    values[key] = value
ordered = {k: values[k] for k in english if k in values}
with open(f"assets/translations/{code}.json", "w", encoding="utf-8") as f:
    json.dump(ordered, f, ensure_ascii=False, indent=2)
    f.write("\n")
print(f"{code}: {len(ordered)} of {len(english)} keys")
