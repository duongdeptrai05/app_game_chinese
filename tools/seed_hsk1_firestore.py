#!/usr/bin/env python3
"""
Upload HSK 1 book (200 words) to Firestore collection `books/hsk1`.

Usage:
  1. Firebase Console → Project settings → Service accounts → Generate new private key
  2. Save as tools/serviceAccountKey.json (do NOT commit this file)
  3. pip install firebase-admin
  4. python tools/seed_hsk1_firestore.py
"""

import json
from pathlib import Path

import firebase_admin
from firebase_admin import credentials, firestore

ROOT = Path(__file__).resolve().parents[1]
JSON_PATH = ROOT / "assets" / "data" / "hsk1_words.json"
KEY_PATH = ROOT / "tools" / "serviceAccountKey.json"
PROJECT_ID = "chinese-dba48"


def main() -> None:
    if not KEY_PATH.exists():
        raise SystemExit(
            f"Missing {KEY_PATH}\n"
            "Download service account key from Firebase Console and save it there."
        )
    if not JSON_PATH.exists():
        raise SystemExit(f"Missing {JSON_PATH}. Run tools/import_hsk1_xlsx.py first.")

    with JSON_PATH.open(encoding="utf-8") as f:
        words = json.load(f)

    if firebase_admin._apps:
        app = firebase_admin.get_app()
    else:
        cred = credentials.Certificate(str(KEY_PATH))
        app = firebase_admin.initialize_app(cred, {"projectId": PROJECT_ID})

    db = firestore.client(app)
    db.collection("books").document("hsk1").set(
        {
            "title": "HSK 1 - Cơ bản",
            "description": "200 từ vựng HSK 1 chuẩn cho người mới bắt đầu.",
            "price": 0,
            "level": "HSK 1",
            "wordCount": len(words),
            "words": [
                {
                    "chinese": w["chinese"],
                    "pinyin": w["pinyin"],
                    "meaning": w["meaning"],
                    "source": "hsk",
                }
                for w in words
            ],
        }
    )

    print(f"Seeded books/hsk1 with {len(words)} words to project {PROJECT_ID}")


if __name__ == "__main__":
    main()
