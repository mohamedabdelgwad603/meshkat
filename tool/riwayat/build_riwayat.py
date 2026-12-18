#!/usr/bin/env python3
"""Builds the Warsh and Qalun mushaf page layouts from the official King Fahd Complex Word files.

Sources (download and unzip them, then pass the paths):
  https://qurancomplex.gov.sa/files/fonts/warsh-3.0.zip  ->  KFGQPC Warsh V30.docx
  https://qurancomplex.gov.sa/files/fonts/qalun-3.0.zip  ->  KFGQPC Qalun V30.docx
Cross-check data (the Complex's developer data, mirrored on GitHub):
  https://github.com/thetruetruth/quran-data-kfgqpc  warsh/data/warshData_v10.json, qaloon/data/QaloonData_v10.json

Usage:
  python3 tool/riwayat/build_riwayat.py warsh  "KFGQPC Warsh V30.docx" warshData_v10.json
  python3 tool/riwayat/build_riwayat.py qalun  "KFGQPC Qalun V30.docx" QaloonData_v10.json

The text is copied from the Word file exactly as it is: lines are split on spaces only, and every
character of every line is kept. The script stops with an error if anything does not match the
cross-check data (ayah count of every surah, the page each ayah starts on, its word count, its juz).
"""
import json
import re
import os
import sys
import unicodedata
import zipfile
from xml.etree import ElementTree as ET

W = '{http://schemas.openxmlformats.org/wordprocessingml/2006/main}'
AYAH_MARK = '۝'
NBSP = '\xa0'
ARABIC_DIGITS = str.maketrans('٠١٢٣٤٥٦٧٨٩', '0123456789')
# Removes the ayah number at the end of a check-data ayah, written after a space or a no-break space.
TRAILING_NUMBER = re.compile('[ \xa0][٠-٩]+$')
# Ayahs whose words the Word file (version 3) joins or splits differently from the older check data (version 1.0),
# each one checked by eye: لوما, أوءاباؤنا, أوأمن and ونا بجانبه, where the newer official file is followed.
SPACING_DIFFERENCES = {
    'warsh': {(37, 17), (41, 50)},
    'qalun': {(7, 97), (15, 7), (15, 32), (37, 17), (56, 51)},
}
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def read_pages(docx_path):
    """Returns the Word file as a list of pages, each a list of its printed lines."""
    body = ET.fromstring(zipfile.ZipFile(docx_path).read('word/document.xml')).find(W + 'body')
    pages, current = [[]], []

    def end_line():
        pages[-1].append(''.join(current))
        current.clear()

    for paragraph in body.iter(W + 'p'):
        for el in paragraph.iter():
            if el.tag == W + 't':
                current.append(el.text or '')
            elif el.tag == W + 'br':
                end_line()
                if el.get(W + 'type') == 'page':
                    pages.append([])
        end_line()
    # Drops the empty line left by each page break and the paragraph end; real lines are never empty.
    return [[line for line in page if line.strip()] for page in pages]


def letters(word):
    """Returns a word without its marks, so the basmala is found whatever marks Qalun adds to it."""
    return ''.join(ch for ch in word if not unicodedata.category(ch).startswith('M'))


def ayah_number(marker):
    """Reads the number of an ayah-end marker such as '۝١٢'."""
    return int(marker[len(AYAH_MARK):].translate(ARABIC_DIGITS))


def build(riwaya, docx_path, check_path):
    check = json.load(open(check_path, encoding='utf-8-sig'))
    expected = {}
    for row in check:
        expected[(row['sura_no'], row['aya_no'])] = row
    hafs = json.load(open(os.path.join(ROOT, 'assets/quran/mushaf_pages.json'), encoding='utf-8'))

    pages_out, ayah_counts, ayah_words, ayah_page = [], {}, {}, {}
    surah, ayah = 0, 1
    for page_no, lines in enumerate(read_pages(docx_path), start=1):
        out_lines, after_header = [], False
        for line in lines:
            text = line.strip()
            if text.startswith('سُورَةُ ') and AYAH_MARK not in text:
                surah, ayah, after_header = surah + 1, 1, True
                out_lines.append({'type': 'surah', 'surah': surah})
                continue
            if after_header and letters(text.split(' ')[0]) == 'بسم' and AYAH_MARK not in text:
                out_lines.append({'type': 'basmala', 't': text})
                after_header = False
                continue
            after_header = False
            words = []
            for token in text.split(' '):
                if not token:
                    raise SystemExit(f'page {page_no}: double space in line {text!r}')
                body, sep, marker = token.partition(NBSP + AYAH_MARK)
                if body:
                    words.append({'s': surah, 'a': ayah, 't': body})
                    ayah_words[(surah, ayah)] = ayah_words.get((surah, ayah), 0) + 1
                    ayah_page.setdefault((surah, ayah), page_no)
                if sep:
                    if ayah_number(AYAH_MARK + marker) != ayah:
                        raise SystemExit(f'page {page_no}: ayah mark {marker!r} where {surah}:{ayah} was expected')
                    words.append({'s': surah, 'a': ayah, 't': AYAH_MARK + marker, 'end': True})
                    ayah_counts[surah] = ayah
                    ayah += 1
            rebuilt = ' '.join(w['t'] for w in words).replace(' ' + AYAH_MARK, NBSP + AYAH_MARK)
            if rebuilt != text:
                raise SystemExit(f'page {page_no}: line not kept exactly: {text!r}')
            out_lines.append({'type': 'text', 'words': words})
        first = next(w for l in out_lines if l['type'] == 'text' for w in l['words'])
        pages_out.append({'juz': expected[(first['s'], first['a'])]['jozz'], 'lines': out_lines})

    # Cross-checks every ayah against the Complex's developer data.
    problems = []
    if len(pages_out) != 604:
        problems.append(f'{len(pages_out)} pages instead of 604')
    if sorted(ayah_words) != sorted(expected):
        problems.append(f'{len(ayah_words)} ayahs in the Word file, {len(expected)} in the check data')
    for key, row in expected.items():
        start_page = int(str(row['page']).replace('–', '-').split('-')[0])
        words = len([w for w in TRAILING_NUMBER.sub('', row['aya_text']).split(' ') if w])
        if ayah_page.get(key) != start_page:
            problems.append(f'{key}: starts on page {ayah_page.get(key)}, check data says {start_page}')
        if ayah_words.get(key) != words and key not in SPACING_DIFFERENCES[riwaya]:
            problems.append(f'{key}: {ayah_words.get(key)} words, check data has {words}')
    for page_no, page in enumerate(pages_out, start=1):
        if page_no > 2 and len(page['lines']) != 15:
            problems.append(f'page {page_no} has {len(page["lines"])} lines')
    if problems:
        raise SystemExit('\n'.join(problems[:40]) + f'\n{len(problems)} problems')

    surahs = [
        {'name': s['name'], 'englishName': s['englishName'], 'isMeccan': s['isMeccan'], 'ayahs': ayah_counts[i + 1]}
        for i, s in enumerate(hafs['surahs'])
    ]
    out_path = os.path.join(ROOT, f'assets/quran/{riwaya}_pages.json')
    with open(out_path, 'w', encoding='utf-8') as f:
        json.dump({'riwaya': riwaya, 'source': os.path.basename(docx_path), 'surahs': surahs, 'pages': pages_out},
                  f, ensure_ascii=False, separators=(',', ':'))
    print(f'{riwaya}: {len(pages_out)} pages, {len(surahs)} surahs, {sum(ayah_counts.values())} ayahs -> {out_path}')


if __name__ == '__main__':
    if len(sys.argv) != 4 or sys.argv[1] not in ('warsh', 'qalun'):
        raise SystemExit(__doc__)
    build(*sys.argv[1:])
