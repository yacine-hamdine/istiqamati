#!/usr/bin/env python3
"""Build indexed FTS5 SQLite data packs (.sqlite.gz) and manifest.json.

Pure Python 3 standard-library script for generating Istiqamati's offline
read-only SQLite data packs from open-source corpora:
  - Tanzil XML (<quran><sura><aya/>) or KFGQPC/Tanzil JSON Quran dumps
  - fawazahmed0/hadith-api JSON dumps (Kutub al-Tis'a in AR/EN/FR)

All generated databases match the exact schemas expected by
`lib/core/database/pack_sqlite_reader.dart` and the manifest matches
`DataPackDescriptor.fromJson` in `lib/features/packs/domain/pack_models.dart`.

Usage examples:
  # Build a Quran text or translation pack from Tanzil XML
  python tools/build_data_packs.py quran \
    --input data/quran-uthmani-warsh.xml \
    --pack-id quran_warsh_ar \
    --category quran_text \
    --title "Mushaf Warsh 'an Nafi'" \
    --arabic-title "مصحف ورش عن نافع" \
    --language ar \
    --script warsh \
    --version 1.0.0 \
    --output-dir dist/packs \
    --base-url https://github.com/istiqamati/istiqamati-packs/releases/download/v1.0.0

  # Build a Hadith pack from fawazahmed0/hadith-api JSON
  python tools/build_data_packs.py hadith \
    --input data/ara-bukhari.json \
    --pack-id hadith_bukhari_ar \
    --book-key bukhari \
    --title "Sahih al-Bukhari (AR)" \
    --arabic-title "صحيح البخاري" \
    --language ar \
    --version 1.0.0 \
    --output-dir dist/packs \
    --base-url https://github.com/istiqamati/istiqamati-packs/releases/download/v1.0.0

  # Batch-build multiple packs defined in a JSON config file
  python tools/build_data_packs.py build-all \
    --config tools/packs_config.json \
    --output-dir dist/packs \
    --base-url https://github.com/istiqamati/istiqamati-packs/releases/download/v1.0.0
"""

from __future__ import annotations

import argparse
import datetime as dt
import gzip
import hashlib
import json
import re
import sqlite3
import sys
import xml.etree.ElementTree as ET
from pathlib import Path
from typing import Any, Iterable

# Arabic diacritics, Quranic annotation marks, and tatweel
_ARABIC_DIACRITICS_RE = re.compile(r"[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED]")
_ALEF_VARIANTS_RE = re.compile(r"[إأآٱ]")
_WHITESPACE_RE = re.compile(r"\s+")


def normalize_arabic_for_search(text: str) -> str:
    """Strip diacritics/tatweel and normalize Alef/Ya/Ta Marbuta for FTS5."""
    cleaned = _ARABIC_DIACRITICS_RE.sub("", text)
    cleaned = cleaned.replace("\u0640", "")  # tatweel
    cleaned = _ALEF_VARIANTS_RE.sub("ا", cleaned)
    cleaned = cleaned.replace("ى", "ي").replace("ة", "ه")
    return _WHITESPACE_RE.sub(" ", cleaned).strip()


def sha256_file(path: Path) -> str:
    """Compute lowercase hex SHA-256 digest of a file using streaming reads."""
    digest = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def compress_deterministic_gzip(source_path: Path, target_path: Path) -> None:
    """Compress `source_path` into a reproducible gzip archive (mtime=0)."""
    target_path.parent.mkdir(parents=True, exist_ok=True)
    with source_path.open("rb") as src, target_path.open("wb") as raw_out:
        with gzip.GzipFile(
            filename="",
            mode="wb",
            fileobj=raw_out,
            compresslevel=9,
            mtime=0,
        ) as gz_out:
            for chunk in iter(lambda: src.read(1024 * 1024), b""):
                gz_out.write(chunk)


def _init_meta_table(conn: sqlite3.Connection, meta: dict[str, str]) -> None:
    conn.execute(
        """
        CREATE TABLE pack_meta (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
        );
        """
    )
    conn.executemany(
        "INSERT INTO pack_meta (key, value) VALUES (?, ?);",
        [(k, v) for k, v in meta.items() if v is not None],
    )


def _finalize_db(conn: sqlite3.Connection, fts_table: str) -> None:
    conn.execute(f"INSERT INTO {fts_table}({fts_table}) VALUES('optimize');")
    conn.commit()
    conn.execute("ANALYZE;")
    conn.execute("VACUUM;")
    conn.close()


# ---------------------------------------------------------------------------
# Quran parsers & builder
# ---------------------------------------------------------------------------


def parse_tanzil_xml(xml_path: Path) -> list[dict[str, Any]]:
    """Parse standard Tanzil XML (`<quran><sura index name><aya index text/>`)."""
    tree = ET.parse(xml_path)
    root = tree.getroot()
    rows: list[dict[str, Any]] = []

    for sura_el in root.findall("sura"):
        surah_num = int(sura_el.attrib["index"])
        surah_name_ar = sura_el.attrib.get("name", "")
        surah_name_en = sura_el.attrib.get("ename", sura_el.attrib.get("tname", ""))
        for aya_el in sura_el.findall("aya"):
            ayah_num = int(aya_el.attrib["index"])
            text = (aya_el.attrib.get("text") or "").strip()
            rows.append(
                {
                    "surah": surah_num,
                    "ayah": ayah_num,
                    "text": text,
                    "surah_name_ar": surah_name_ar or None,
                    "surah_name_en": surah_name_en or None,
                    "juz": int(aya_el.attrib["juz"]) if "juz" in aya_el.attrib else None,
                    "hizb": int(aya_el.attrib["hizb"]) if "hizb" in aya_el.attrib else None,
                    "page": int(aya_el.attrib["page"]) if "page" in aya_el.attrib else None,
                }
            )
    return rows


def parse_quran_json(json_path: Path) -> list[dict[str, Any]]:
    """Parse KFGQPC / Tanzil JSON dumps.

    Supports:
      - Flat list of objects: `[{"sura_no": 1, "aya_no": 1, "aya_text": "..."}]`
      - Generic flat list: `[{"surah": 1, "ayah": 1, "text": "..."}]`
      - Nested dict: `{"quran": [{"chapter": 1, "verse": 1, "text": "..."}]}`
      - Nested surah list: `[{"number": 1, "name": "...", "ayahs": [...]}]`
    """
    payload = json.loads(json_path.read_text(encoding="utf-8"))
    if isinstance(payload, dict):
        if "quran" in payload and isinstance(payload["quran"], list):
            records = payload["quran"]
        elif "data" in payload and isinstance(payload["data"], list):
            records = payload["data"]
        elif "surahs" in payload and isinstance(payload["surahs"], list):
            records = payload["surahs"]
        else:
            raise ValueError(f"Unsupported Quran JSON object keys: {list(payload.keys())}")
    elif isinstance(payload, list):
        records = payload
    else:
        raise ValueError("Unsupported Quran JSON root type.")

    rows: list[dict[str, Any]] = []
    for item in records:
        if not isinstance(item, dict):
            continue
        if "ayahs" in item and isinstance(item["ayahs"], list):
            surah_num = int(item.get("number") or item.get("id") or item.get("surah"))
            surah_name_ar = item.get("name") or item.get("name_ar")
            surah_name_en = item.get("englishName") or item.get("name_en")
            for aya in item["ayahs"]:
                rows.append(
                    {
                        "surah": surah_num,
                        "ayah": int(aya.get("numberInSurah") or aya.get("ayah") or aya.get("verse")),
                        "text": str(aya.get("text") or "").strip(),
                        "surah_name_ar": surah_name_ar,
                        "surah_name_en": surah_name_en,
                        "juz": aya.get("juz"),
                        "hizb": aya.get("hizb") or aya.get("hizbQuarter"),
                        "page": aya.get("page"),
                    }
                )
        else:
            surah_num = int(
                item.get("surah")
                or item.get("sura_no")
                or item.get("chapter")
                or item.get("sura")
            )
            ayah_num = int(
                item.get("ayah")
                or item.get("aya_no")
                or item.get("verse")
                or item.get("aya")
            )
            text = str(item.get("text") or item.get("aya_text") or "").strip()
            rows.append(
                {
                    "surah": surah_num,
                    "ayah": ayah_num,
                    "text": text,
                    "surah_name_ar": item.get("sura_name_ar") or item.get("surah_name_ar"),
                    "surah_name_en": item.get("sura_name_en") or item.get("surah_name_en"),
                    "juz": item.get("jozz") or item.get("juz"),
                    "hizb": item.get("hizb"),
                    "page": item.get("page"),
                }
            )
    return rows


def build_quran_pack(
    *,
    input_path: Path,
    output_dir: Path,
    pack_id: str,
    category: str,
    title: str,
    language: str,
    version: str,
    base_url: str,
    arabic_title: str | None = None,
    script: str | None = None,
    source: str | None = None,
    description: str | None = None,
) -> dict[str, Any]:
    """Build an indexed FTS5 Quran text or translation `.sqlite.gz` pack."""
    if input_path.suffix.lower() == ".xml":
        rows = parse_tanzil_xml(input_path)
    elif input_path.suffix.lower() == ".json":
        rows = parse_quran_json(input_path)
    else:
        raise ValueError(f"Unsupported Quran input format: {input_path.suffix}")

    if not rows:
        raise ValueError(f"No ayahs parsed from {input_path}")

    work_dir = output_dir / ".work"
    work_dir.mkdir(parents=True, exist_ok=True)
    sqlite_path = work_dir / f"{pack_id}.sqlite"
    if sqlite_path.exists():
        sqlite_path.unlink()

    conn = sqlite3.connect(str(sqlite_path))
    conn.execute("PRAGMA journal_mode = OFF;")
    conn.execute("PRAGMA synchronous = OFF;")
    conn.execute("PRAGMA page_size = 4096;")

    meta = {
        "pack_id": pack_id,
        "category": category,
        "title": title,
        "language": language,
        "version": version,
        "script": script or "",
        "source": source or input_path.name,
        "built_at": dt.datetime.now(dt.timezone.utc).isoformat(),
    }
    _init_meta_table(conn, meta)

    conn.execute(
        """
        CREATE TABLE quran_ayahs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            surah INTEGER NOT NULL,
            ayah INTEGER NOT NULL,
            text TEXT NOT NULL,
            text_search TEXT NOT NULL,
            surah_name_ar TEXT,
            surah_name_en TEXT,
            juz INTEGER,
            hizb INTEGER,
            page INTEGER,
            UNIQUE(surah, ayah)
        );
        """
    )
    conn.execute("CREATE INDEX idx_quran_surah_ayah ON quran_ayahs (surah, ayah);")
    conn.execute("CREATE INDEX idx_quran_page ON quran_ayahs (page);")
    conn.execute(
        """
        CREATE VIRTUAL TABLE quran_ayahs_fts USING fts5(
            text_search,
            content='quran_ayahs',
            content_rowid='id',
            tokenize='unicode61 remove_diacritics 2'
        );
        """
    )

    prepared = [
        (
            r["surah"],
            r["ayah"],
            r["text"],
            normalize_arabic_for_search(r["text"]),
            r.get("surah_name_ar"),
            r.get("surah_name_en"),
            r.get("juz"),
            r.get("hizb"),
            r.get("page"),
        )
        for r in rows
    ]
    conn.executemany(
        """
        INSERT INTO quran_ayahs (
            surah, ayah, text, text_search,
            surah_name_ar, surah_name_en, juz, hizb, page
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?);
        """,
        prepared,
    )
    conn.execute(
        """
        INSERT INTO quran_ayahs_fts (rowid, text_search)
        SELECT id, text_search FROM quran_ayahs;
        """
    )
    _finalize_db(conn, "quran_ayahs_fts")

    gz_filename = f"{pack_id}-{version}.sqlite.gz"
    gz_path = output_dir / gz_filename
    compress_deterministic_gzip(sqlite_path, gz_path)

    entry = _build_manifest_entry(
        pack_id=pack_id,
        category=category,
        title=title,
        arabic_title=arabic_title,
        language=language,
        version=version,
        base_url=base_url,
        gz_filename=gz_filename,
        gz_path=gz_path,
        sqlite_path=sqlite_path,
        description=description,
    )
    sqlite_path.unlink(missing_ok=True)
    return entry


# ---------------------------------------------------------------------------
# Hadith parser & builder (fawazahmed0/hadith-api format)
# ---------------------------------------------------------------------------


def parse_hadith_json(json_path: Path) -> list[dict[str, Any]]:
    """Parse a `fawazahmed0/hadith-api` edition JSON file."""
    payload = json.loads(json_path.read_text(encoding="utf-8"))
    if not isinstance(payload, dict):
        raise ValueError("Expected JSON object at root of hadith-api dump.")

    metadata = payload.get("metadata") or {}
    sections: dict[str, str] = metadata.get("sections") or {}
    section_by_hadith: dict[str, str] = {}

    section_details = metadata.get("section_details") or {}
    hadiths_raw = payload.get("hadiths") or []
    if not isinstance(hadiths_raw, list):
        raise ValueError("Expected `hadiths` list in hadith-api dump.")

    # Map section number ranges when present
    ranges: list[tuple[float, float, str]] = []
    for sec_num, detail in section_details.items():
        if isinstance(detail, dict):
            first = detail.get("hadithnumber_first")
            last = detail.get("hadithnumber_last")
            if first is not None and last is not None:
                ranges.append((float(first), float(last), str(sec_num)))

    rows: list[dict[str, Any]] = []
    for h in hadiths_raw:
        if not isinstance(h, dict):
            continue
        raw_num = h.get("hadithnumber") or h.get("arabicnumber") or ""
        text = str(h.get("text") or "").strip()
        if not text:
            continue

        ref = h.get("reference") or {}
        chapter_num = str(ref.get("book")) if ref.get("book") is not None else ""
        if not chapter_num and raw_num != "":
            try:
                num_val = float(raw_num)
                for start, end, sec_num in ranges:
                    if start <= num_val <= end:
                        chapter_num = sec_num
                        break
            except (TypeError, ValueError):
                pass

        chapter_title = sections.get(chapter_num) or section_by_hadith.get(str(raw_num))
        grades = h.get("grades") or []
        grade_str: str | None = None
        if isinstance(grades, list) and grades:
            first_grade = grades[0]
            if isinstance(first_grade, dict):
                grade_str = str(first_grade.get("grade") or "").strip() or None
            else:
                grade_str = str(first_grade).strip() or None

        rows.append(
            {
                "hadith_number": str(raw_num),
                "chapter_number": chapter_num or None,
                "chapter_title": chapter_title or None,
                "text": text,
                "grade": grade_str,
            }
        )
    return rows


def build_hadith_pack(
    *,
    input_path: Path,
    output_dir: Path,
    pack_id: str,
    book_key: str,
    title: str,
    language: str,
    version: str,
    base_url: str,
    arabic_title: str | None = None,
    source: str | None = None,
    description: str | None = None,
) -> dict[str, Any]:
    """Build an indexed FTS5 Hadith `.sqlite.gz` pack."""
    rows = parse_hadith_json(input_path)
    if not rows:
        raise ValueError(f"No hadiths parsed from {input_path}")

    work_dir = output_dir / ".work"
    work_dir.mkdir(parents=True, exist_ok=True)
    sqlite_path = work_dir / f"{pack_id}.sqlite"
    if sqlite_path.exists():
        sqlite_path.unlink()

    conn = sqlite3.connect(str(sqlite_path))
    conn.execute("PRAGMA journal_mode = OFF;")
    conn.execute("PRAGMA synchronous = OFF;")
    conn.execute("PRAGMA page_size = 4096;")

    meta = {
        "pack_id": pack_id,
        "category": "hadith",
        "title": title,
        "book_key": book_key,
        "language": language,
        "version": version,
        "source": source or input_path.name,
        "built_at": dt.datetime.now(dt.timezone.utc).isoformat(),
    }
    _init_meta_table(conn, meta)

    conn.execute(
        """
        CREATE TABLE hadiths (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            book_key TEXT NOT NULL,
            hadith_number TEXT NOT NULL,
            chapter_number TEXT,
            chapter_title TEXT,
            text TEXT NOT NULL,
            text_search TEXT NOT NULL,
            grade TEXT
        );
        """
    )
    conn.execute("CREATE INDEX idx_hadiths_number ON hadiths (hadith_number);")
    conn.execute("CREATE INDEX idx_hadiths_chapter ON hadiths (chapter_number);")
    conn.execute(
        """
        CREATE VIRTUAL TABLE hadiths_fts USING fts5(
            text_search,
            content='hadiths',
            content_rowid='id',
            tokenize='unicode61 remove_diacritics 2'
        );
        """
    )

    prepared = [
        (
            book_key,
            r["hadith_number"],
            r.get("chapter_number"),
            r.get("chapter_title"),
            r["text"],
            normalize_arabic_for_search(r["text"]),
            r.get("grade"),
        )
        for r in rows
    ]
    conn.executemany(
        """
        INSERT INTO hadiths (
            book_key, hadith_number, chapter_number,
            chapter_title, text, text_search, grade
        ) VALUES (?, ?, ?, ?, ?, ?, ?);
        """,
        prepared,
    )
    conn.execute(
        """
        INSERT INTO hadiths_fts (rowid, text_search)
        SELECT id, text_search FROM hadiths;
        """
    )
    _finalize_db(conn, "hadiths_fts")

    gz_filename = f"{pack_id}-{version}.sqlite.gz"
    gz_path = output_dir / gz_filename
    compress_deterministic_gzip(sqlite_path, gz_path)

    entry = _build_manifest_entry(
        pack_id=pack_id,
        category="hadith",
        title=title,
        arabic_title=arabic_title,
        language=language,
        version=version,
        base_url=base_url,
        gz_filename=gz_filename,
        gz_path=gz_path,
        sqlite_path=sqlite_path,
        description=description,
    )
    sqlite_path.unlink(missing_ok=True)
    return entry


# ---------------------------------------------------------------------------
# Manifest helpers
# ---------------------------------------------------------------------------


def _build_manifest_entry(
    *,
    pack_id: str,
    category: str,
    title: str,
    arabic_title: str | None,
    language: str,
    version: str,
    base_url: str,
    gz_filename: str,
    gz_path: Path,
    sqlite_path: Path,
    description: str | None,
) -> dict[str, Any]:
    clean_base = base_url.rstrip("/")
    download_url = f"{clean_base}/{gz_filename}" if clean_base else ""
    entry: dict[str, Any] = {
        "pack_id": pack_id,
        "category": category,
        "title": title,
        "language": language,
        "version": version,
        "download_url": download_url,
        "download_size_bytes": gz_path.stat().st_size,
        "size_bytes": sqlite_path.stat().st_size,
        "sha256": sha256_file(gz_path),
        "sqlite_sha256": sha256_file(sqlite_path),
    }
    if arabic_title:
        entry["arabic_title"] = arabic_title
    if description:
        entry["description"] = description
    return entry


def upsert_manifest(
    manifest_path: Path,
    entries: Iterable[dict[str, Any]],
    manifest_version: str,
) -> None:
    """Create or update `manifest.json` merging entries by `pack_id`."""
    existing_by_id: dict[str, dict[str, Any]] = {}
    if manifest_path.exists():
        data = json.loads(manifest_path.read_text(encoding="utf-8"))
        for pack in data.get("packs", []):
            if isinstance(pack, dict) and pack.get("pack_id"):
                existing_by_id[str(pack["pack_id"])] = pack

    for entry in entries:
        existing_by_id[str(entry["pack_id"])] = entry

    manifest = {
        "manifest_version": manifest_version,
        "generated_at": dt.datetime.now(dt.timezone.utc).isoformat(),
        "packs": sorted(existing_by_id.values(), key=lambda p: (p["category"], p["pack_id"])),
    }
    manifest_path.parent.mkdir(parents=True, exist_ok=True)
    manifest_path.write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )


# ---------------------------------------------------------------------------
# CLI
# ---------------------------------------------------------------------------


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Build Istiqamati FTS5 .sqlite.gz data packs and manifest.json",
    )
    sub = parser.add_subparsers(dest="command", required=True)

    # quran
    p_quran = sub.add_parser("quran", help="Build a Quran text or translation pack.")
    p_quran.add_argument("--input", required=True, type=Path)
    p_quran.add_argument("--pack-id", required=True)
    p_quran.add_argument(
        "--category",
        choices=("quran_text", "quran_translation"),
        default="quran_text",
    )
    p_quran.add_argument("--title", required=True)
    p_quran.add_argument("--arabic-title")
    p_quran.add_argument("--language", required=True)
    p_quran.add_argument("--script", default="")
    p_quran.add_argument("--source")
    p_quran.add_argument("--description")
    p_quran.add_argument("--version", default="1.0.0")
    p_quran.add_argument("--output-dir", required=True, type=Path)
    p_quran.add_argument("--base-url", default="")
    p_quran.add_argument("--manifest-version", default="1.0.0")

    # hadith
    p_hadith = sub.add_parser("hadith", help="Build a Hadith pack from hadith-api JSON.")
    p_hadith.add_argument("--input", required=True, type=Path)
    p_hadith.add_argument("--pack-id", required=True)
    p_hadith.add_argument("--book-key", required=True)
    p_hadith.add_argument("--title", required=True)
    p_hadith.add_argument("--arabic-title")
    p_hadith.add_argument("--language", required=True)
    p_hadith.add_argument("--source")
    p_hadith.add_argument("--description")
    p_hadith.add_argument("--version", default="1.0.0")
    p_hadith.add_argument("--output-dir", required=True, type=Path)
    p_hadith.add_argument("--base-url", default="")
    p_hadith.add_argument("--manifest-version", default="1.0.0")

    # build-all
    p_all = sub.add_parser("build-all", help="Batch-build packs from a JSON config file.")
    p_all.add_argument("--config", required=True, type=Path)
    p_all.add_argument("--output-dir", required=True, type=Path)
    p_all.add_argument("--base-url", default="")
    p_all.add_argument("--manifest-version", default="1.0.0")

    args = parser.parse_args(argv)
    args.output_dir.mkdir(parents=True, exist_ok=True)
    manifest_path = args.output_dir / "manifest.json"

    built_entries: list[dict[str, Any]] = []
    if args.command == "quran":
        entry = build_quran_pack(
            input_path=args.input,
            output_dir=args.output_dir,
            pack_id=args.pack_id,
            category=args.category,
            title=args.title,
            arabic_title=args.arabic_title,
            language=args.language,
            script=args.script,
            source=args.source,
            description=args.description,
            version=args.version,
            base_url=args.base_url,
        )
        built_entries.append(entry)
    elif args.command == "hadith":
        entry = build_hadith_pack(
            input_path=args.input,
            output_dir=args.output_dir,
            pack_id=args.pack_id,
            book_key=args.book_key,
            title=args.title,
            arabic_title=args.arabic_title,
            language=args.language,
            source=args.source,
            description=args.description,
            version=args.version,
            base_url=args.base_url,
        )
        built_entries.append(entry)
    elif args.command == "build-all":
        config_data = json.loads(args.config.read_text(encoding="utf-8"))
        for spec in config_data.get("packs", []):
            input_path = Path(spec["input"])
            if spec["category"] in ("quran_text", "quran_translation"):
                entry = build_quran_pack(
                    input_path=input_path,
                    output_dir=args.output_dir,
                    pack_id=spec["pack_id"],
                    category=spec["category"],
                    title=spec["title"],
                    arabic_title=spec.get("arabic_title"),
                    language=spec["language"],
                    script=spec.get("script"),
                    source=spec.get("source"),
                    description=spec.get("description"),
                    version=spec.get("version", "1.0.0"),
                    base_url=args.base_url,
                )
            elif spec["category"] == "hadith":
                entry = build_hadith_pack(
                    input_path=input_path,
                    output_dir=args.output_dir,
                    pack_id=spec["pack_id"],
                    book_key=spec["book_key"],
                    title=spec["title"],
                    arabic_title=spec.get("arabic_title"),
                    language=spec["language"],
                    source=spec.get("source"),
                    description=spec.get("description"),
                    version=spec.get("version", "1.0.0"),
                    base_url=args.base_url,
                )
            else:
                raise ValueError(f"Unknown pack category: {spec['category']}")
            built_entries.append(entry)

    upsert_manifest(manifest_path, built_entries, args.manifest_version)
    print(f"Built {len(built_entries)} pack(s) -> {manifest_path}")
    for entry in built_entries:
        print(
            f"  - {entry['pack_id']} v{entry['version']}: "
            f"{entry['download_size_bytes']} B gz / {entry['size_bytes']} B sqlite "
            f"(sha256={entry['sha256'][:12]}...)"
        )

    # Clean up empty .work directory
    work_dir = args.output_dir / ".work"
    if work_dir.exists() and not any(work_dir.iterdir()):
        work_dir.rmdir()

    return 0


if __name__ == "__main__":
    sys.exit(main())
