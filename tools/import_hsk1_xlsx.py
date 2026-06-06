#!/usr/bin/env python3
"""Import HSK1 vocabulary from Excel into JSON asset and Dart data file."""

import json
import os
from pathlib import Path

import openpyxl

ROOT = Path(__file__).resolve().parents[1]
XLSX = Path(r"c:\Users\PTC\Downloads\HSK1_200_tu_vung.xlsx")
JSON_OUT = ROOT / "assets" / "data" / "hsk1_words.json"
DART_OUT = ROOT / "lib" / "data" / "hsk1_words_data.dart"


def capitalize_meaning(text: str) -> str:
    text = (text or "").strip()
    if not text:
        return text
    return text[0].upper() + text[1:]


def dart_escape(text: str) -> str:
    return text.replace("\\", "\\\\").replace("'", "\\'")


def main() -> None:
    wb = openpyxl.load_workbook(XLSX, read_only=True)
    ws = wb["HSK Basic 200"]
    rows = list(ws.iter_rows(min_row=2, values_only=True))
    wb.close()

    words = []
    for row in rows:
        if not row or not row[1]:
            continue
        words.append(
            {
                "chinese": str(row[1]).strip(),
                "pinyin": str(row[2]).strip() if row[2] else "",
                "meaning": capitalize_meaning(str(row[3]) if row[3] else ""),
            }
        )

    JSON_OUT.parent.mkdir(parents=True, exist_ok=True)
    with JSON_OUT.open("w", encoding="utf-8") as f:
        json.dump(words, f, ensure_ascii=False, indent=2)

    dart_lines = [
        "// Generated from HSK1_200_tu_vung.xlsx — do not edit manually.",
        "import '../models/vocabulary_word.dart';",
        "",
        "const List<VocabularyWord> hsk1Words200 = [",
    ]
    for word in words:
        dart_lines.append(
            "  VocabularyWord("
            f"chinese: '{dart_escape(word['chinese'])}', "
            f"pinyin: '{dart_escape(word['pinyin'])}', "
            f"meaning: '{dart_escape(word['meaning'])}', "
            "source: 'hsk'),"
        )
    dart_lines.append("];")
    dart_lines.append("")

    with DART_OUT.open("w", encoding="utf-8") as f:
        f.write("\n".join(dart_lines))

    print(f"Parsed {len(words)} words")
    print(f"Wrote {JSON_OUT}")
    print(f"Wrote {DART_OUT}")


if __name__ == "__main__":
    main()
