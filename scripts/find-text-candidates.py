#!/usr/bin/env python3
"""Find likely uncompressed Japanese text runs in extracted game files.

This is a triage tool, not a full game-specific archive parser. Compressed,
encrypted, video-burned, and custom-encoded text will not be detected.
"""
from __future__ import annotations

import argparse
import csv
import re
from pathlib import Path

SHIFT_JIS_RUN = re.compile(rb'(?:[\x81-\x9f\xe0-\xfc][\x40-\x7e\x80-\xfc]){2,}')
JAPANESE_RUN = re.compile(r'[\u3040-\u30ff\u3400-\u4dbf\u4e00-\u9fff\u々\uー]{2,}')

def japanese_count(value: str) -> int:
    return sum(
        0x3040 <= ord(ch) <= 0x30FF
        or 0x3400 <= ord(ch) <= 0x4DBF
        or 0x4E00 <= ord(ch) <= 0x9FFF
        for ch in value
    )

def scan_file(path: Path, root: Path, max_bytes: int):
    try:
        data = path.read_bytes()
    except OSError:
        return
    if len(data) > max_bytes:
        return
    relative = path.relative_to(root).as_posix()
    seen = set()

    for match in SHIFT_JIS_RUN.finditer(data):
        try:
            text = match.group(0).decode('cp932')
        except UnicodeDecodeError:
            continue
        if japanese_count(text) >= 2:
            key = (match.start(), text, 'cp932')
            if key not in seen:
                seen.add(key)
                yield (relative, match.start(), 'cp932', text)

    # UTF-16LE strings are also common in tools and some game resources.
    try:
        decoded = data.decode('utf-16le', errors='ignore')
    except UnicodeError:
        decoded = ''
    for match in JAPANESE_RUN.finditer(decoded):
        text = match.group(0)
        if japanese_count(text) >= 2:
            offset = match.start() * 2
            key = (offset, text, 'utf-16le')
            if key not in seen:
                seen.add(key)
                yield (relative, offset, 'utf-16le', text)

def main() -> int:
    parser = argparse.ArgumentParser(description='Detect candidate Japanese text strings')
    parser.add_argument('input_dir', type=Path)
    parser.add_argument('output_csv', type=Path)
    parser.add_argument('--max-file-mb', type=int, default=256)
    args = parser.parse_args()
    root = args.input_dir.resolve()
    if not root.is_dir():
        parser.error(f'input directory not found: {root}')
    args.output_csv.parent.mkdir(parents=True, exist_ok=True)
    rows = []
    for path in root.rglob('*'):
        if path.is_file():
            rows.extend(scan_file(path, root, args.max_file_mb * 1024 * 1024) or [])
    with args.output_csv.open('w', encoding='utf-8-sig', newline='') as handle:
        writer = csv.writer(handle)
        writer.writerow(['source_file', 'offset_hex', 'encoding', 'source_ja', 'translation_pt_br', 'translator_notes'])
        for relative, offset, encoding, source in sorted(rows, key=lambda row: (row[0], row[1])):
            writer.writerow([relative, f'0x{offset:X}', encoding, source, '', ''])
    print(f'{len(rows)} candidate strings written to {args.output_csv}')
    print('Review every candidate: false positives are possible and packed files need format-specific tools.')
    return 0

if __name__ == '__main__':
    raise SystemExit(main())
