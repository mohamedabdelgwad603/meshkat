"""Builds assets/recitations/classics.json: the "Timeless recitations" section of recordings by great reciters
who left no complete mushaf, and the ibtihalat of the great munshids.

Sources (fetched at build time; the app streams the audio from them):
  - mp3quran.net API v3: Sheikh Mohamed Refaat (241) and Sheikh Shaaban al-Sayyad (37), one file per surah,
    and the "contemporary reciters" section (see CONTEMPORARY).
  - archive.org item "z02402xxxxxxxxxxx" (an individual upload, no license stated): Sheikh Mohamed Ebada's
    murattal mushaf, one file per surah, for the contemporary section.
  - archive.org, uploader "jami3alturath" (licensed CC BY-NC-ND 4.0): Egyptian Radio studio recitations of
    Kamel Youssef al-Bahtimi, Abu al-Enein Shuaisha, Taha al-Fashni, Abdel Fattah al-Shashai and Abdel Azim Zaher.
  - archive.org collections titled per track by their uploaders: Mohamed Omran (recitations, adhans, ibtihalat),
    and the ibtihalat of Sayed al-Naqshbandi, Nasr el-Din Tobar, Taha al-Fashni and Kamel Youssef al-Bahtimi.
Each recitation is linked to the surahs named in its title so the app can show the names in any language,
and recitations are listed in mushaf order of their first surah.
The script stops if a recitation title names no known surah.

Run from the project root: python3 -I tool/classic_recitations/build_classics.py
"""

import json
import re
import sys
import urllib.parse
import urllib.request

UA = {"User-Agent": "Mozilla/5.0"}
OMRAN_RECITATIONS = "Tilawat-Nadira_Mohamed-3imran-mp3"
OMRAN_IBTIHALAT = "3emran_20250909"
RARE_IBTIHALAT = "Ebtihalet_uP_bY_mUSLEm"
JAMI_ALTURATH = "archive.org · جامع التراث"
EBADA_MUSHAF = "z02402xxxxxxxxxxx"
# Contemporary reciters from mp3quran.net: (id, mp3quran id, Arabic name, English name).
CONTEMPORARY = [
    ("hazza", 231, "هزاع البلوشي", "Hazza Al-Balushi"),
    ("islam_sobhi", 253, "إسلام صبحي", "Islam Sobhi"),
    ("raad_kurdi", 221, "رعد محمد الكردي", "Raad Al-Kurdi"),
    ("yasser_dosari", 92, "ياسر الدوسري", "Yasser Al-Dosari"),
    ("mansour_salimi", 245, "منصور السالمي", "Mansour Al-Salimi"),
    ("bandar_balilah", 217, "بندر بليلة", "Bandar Balilah"),
    ("abdulrahman_oosi", 225, "عبدالرحمن العوسي", "Abdulrahman Al-Ossi"),
]
SHORT_SURAHS = 0
NOISE = {"نسخه", "افضل", "اخري", "اصليه", "كامله", "توام", "توأم", "ثاني", "ثالث", "مبتوره", "الثانيه", "الثالثه",
         "الاولي", "مختلفه", "معدله", "مسجله", "من", "الاذاعه", "مباشر", "تلاوه", "منتصف", "الخمسينات", "واول",
         "و", "السور"}


# Downloads and decodes a JSON document.
def fetch(url):
    with urllib.request.urlopen(urllib.request.Request(url, headers=UA)) as res:
        return json.loads(res.read().decode("utf-8-sig"))


# Reduces Arabic text to bare letters so different spellings of a surah name match.
def norm(text):
    t = re.sub(r"[ً-ٰٟـۖ-ۭ]", "", text)
    t = re.sub("[أإآٱ]", "ا", t).replace("ى", "ي").replace("ة", "ه").replace("ؤ", "و").replace("ئ", "ي")
    return re.sub(r"\s+", " ", re.sub(r"[^ء-ي0-9 \-]", " ", t)).strip()


# Each surah's Arabic name without diacritics or the word "surah", for display.
ARABIC = {}
# Each surah's English name.
ENGLISH = {}


# Returns (number, normalized Arabic name, English name) for the 114 surahs, longest names first.
def surah_names():
    out = []
    for s in fetch("https://api.alquran.cloud/v1/surah")["data"]:
        name = s["name"].replace("آ", "آ")
        plain = re.sub(r"[ً-ٰٟـۖ-ۭ]", "", name).replace("ٱ", "ا")
        ARABIC[s["number"]] = re.sub(r"^سورة\s+", "", plain).strip()
        ENGLISH[s["number"]] = s["englishName"]
        name = norm(s["name"]).replace("سوره ", "").strip()
        out.append((s["number"], name, s["englishName"]))
    ARABIC[78] = "النبأ"
    extra = {"يس": 36, "طه": 20, "ال عمران": 3, "الاسراء": 17, "النبا": 78}
    for name, number in extra.items():
        out.append((number, name, ENGLISH[number]))
    return sorted(out, key=lambda x: -len(x[1]))


# Splits a leading "و" (and) off any word whose remainder is a surah name, as in "والنحل" or "وإبراهيم".
def split_and(text, names):
    known = {name for _, name, _ in names} | {"سوره", "القصار", "ال"}
    words = []
    for word in text.split():
        words += ["و", word[1:]] if word.startswith("و") and word[1:] in known else [word]
    return " ".join(words)


# Finds the surahs a title names, in reading order of the title, and the leftover text after removing them.
def match_surahs(title, names):
    text = " " + split_and(norm(title), names) + " "
    found = []
    for number, name, _ in names:
        pattern = " " + name + " "
        while pattern in text:
            found.append((text.index(pattern), number))
            text = text.replace(pattern, " " + "#" * len(name) + " ", 1)
    order = []
    for _, number in sorted(found):
        if number not in order:
            order.append(number)
    rest = re.sub(r"#+", " ", text)
    return order, re.sub(r"\s+", " ", rest).strip()


# Reads a clean "surah ayahs and surah ayahs" title into segments of (surah, ayah range, continues-to-next).
def segments(title, names):
    text = " " + split_and(norm(title), names) + " "
    for number, name, _ in names:
        text = text.replace(" " + name + " ", f" §{number} ")
    text = text.replace(" قصار ", f" §{SHORT_SURAHS} ").replace(" القصار ", f" §{SHORT_SURAHS} ")
    parts = []
    for token in text.split():
        if token.startswith("§"):
            parts.append({"surah": int(token[1:]), "ayahs": "", "to": False})
        elif re.fullmatch(r"\d+(-\d+)?", token) and parts:
            last = parts[-1]
            last["ayahs"] = f"{last['ayahs']}-{token}" if last["ayahs"] else token
        elif token in ("الي", "حتي") and parts:
            parts[-1]["to"] = True
        elif token not in NOISE and not re.fullmatch(r"\d+د", token):
            sys.exit(f"Unknown word {token!r} in title: {title!r}")
    if not any(p["surah"] for p in parts):
        sys.exit(f"No surah found in title: {title!r}")
    return parts


# Groups segments that run on into each other: a range written with "to", or a surah followed by the next one.
def runs(parts):
    groups = []
    for p in parts:
        prev = groups[-1][-1] if groups else None
        joined = prev is not None and (prev["to"] or (
            prev["surah"] and p["surah"] == prev["surah"] + 1 and "-" not in prev["ayahs"]))
        if joined:
            groups[-1].append(p)
        else:
            groups.append([p])
    return groups


# Writes segments as a display title with the given surah names, a run shown as its first and last surah.
def render(parts, name_of, short):
    def piece(p):
        return (name_of[p["surah"]] if p["surah"] else short) + (f" {p['ayahs']}" if p["ayahs"] else "")
    return " · ".join(piece(g[0]) if len(g) == 1 else f"{piece(g[0])} – {piece(g[-1])}" for g in runs(parts))


# Returns the first ayah a recitation title starts from, or 0 when it starts at the beginning of the surah.
def first_ayah(title):
    match = re.search(r"\d+", title)
    return int(match.group()) if match else 0


# Returns the mp3 files of an archive.org item with their titles and lengths, in file order.
def archive_files(identifier):
    meta = fetch(f"https://archive.org/metadata/{identifier}")
    files = [f for f in meta["files"] if f["name"].lower().endswith(".mp3") and f.get("source") == "original"]
    return sorted(files, key=lambda f: f["name"])


# Builds the url of one archive.org file.
def archive_url(identifier, name):
    return f"https://archive.org/download/{identifier}/{urllib.parse.quote(name)}"


# Builds a track record.
def track(id_, kind, title_ar, title_en, surahs, url, seconds, source):
    return {"id": id_, "kind": kind, "titleAr": title_ar, "titleEn": title_en, "surahs": surahs, "url": url,
            "seconds": seconds, "source": source}


# Numbers recordings of the same kind that share a title, as in "Al-Waqia (1)" and "Al-Waqia (2)".
def number_repeats(tracks):
    totals = {}
    for t in tracks:
        totals[(t["kind"], t["titleAr"])] = totals.get((t["kind"], t["titleAr"]), 0) + 1
    seen = {}
    for t in tracks:
        key = (t["kind"], t["titleAr"])
        if totals[key] > 1:
            seen[key] = seen.get(key, 0) + 1
            t["titleAr"] = f"{t['titleAr']} ({seen[key]})"
            if t["titleEn"]:
                t["titleEn"] = f"{t['titleEn']} ({seen[key]})"
    return tracks


# Orders recitations by their first surah, keeping the other kinds after them in their own order.
def in_mushaf_order(tracks):
    recitations = sorted((t for t in tracks if t["kind"] == "recitation"),
                         key=lambda t: (t["surahs"][0], first_ayah(t["titleEn"]), t["titleEn"]))
    return number_repeats(recitations + [t for t in tracks if t["kind"] != "recitation"])


# Builds a reciter's surahs from mp3quran.net, all of the given kind.
def mp3quran(rid, mp3quran_id, name_ar, name_en, kind="recitation"):
    reciter = fetch(f"https://www.mp3quran.net/api/v3/reciters?language=ar&reciter={mp3quran_id}")["reciters"][0]
    moshaf = reciter["moshaf"][0]
    tracks = [
        track(f"{rid}_{n}", kind, ARABIC[n], ENGLISH[n], [n], f"{moshaf['server']}{n:03d}.mp3", 0,
              "mp3quran.net")
        for n in sorted(int(s) for s in moshaf["surah_list"].split(","))
    ]
    return {"id": rid, "nameAr": name_ar, "nameEn": name_en, "tracks": tracks}


# Builds recitations from an archive.org item whose file names read "surah ayahs and surah ayahs".
def radio_recitations(rid, identifier, names, source):
    tracks = []
    for f in archive_files(identifier):
        parts = segments(f["name"][:-4], names)
        tracks.append(track(
            f"{rid}_{f['name']}", "recitation",
            render(parts, ARABIC, "قصار السور"), render(parts, ENGLISH, "Short surahs"),
            [p["surah"] for p in parts if p["surah"]],
            archive_url(identifier, f["name"]), int(float(f.get("length", 0))), source,
        ))
    return tracks


# Builds ibtihalat from an archive.org item, titling each with clean() and keeping those keep() accepts.
def ibtihalat(rid, identifier, clean, keep=lambda f: True):
    return [
        track(f"{rid}_ib_{f['name']}", "ibtihal", clean(f), "", [], archive_url(identifier, f["name"]),
              int(float(f.get("length", 0))), "archive.org")
        for f in archive_files(identifier) if keep(f)
    ]


# Removes a leading track number and tidies the spaces of a title.
def strip_number(text):
    return re.sub(r"\s+", " ", re.sub(r"^\d+\s*-?\s*", "", text)).strip(" .-")


# Builds Sheikh Mohamed Omran's recitations, adhans and ibtihalat from archive.org.
def omran(names):
    tracks = []
    for f in archive_files(OMRAN_RECITATIONS):
        title = re.sub(r"^\d+-", "", f.get("title") or f["name"]).strip(" .")
        seconds = int(float(f.get("length", 0)))
        url = archive_url(OMRAN_RECITATIONS, f["name"])
        if norm(title).startswith(("اذان", "الاذان")):
            tracks.append(track(f"omran_{f['name']}", "adhan", "الأذان", "Adhan", [], url, seconds, "archive.org"))
            continue
        surahs, _ = match_surahs(title, names)
        if not surahs:
            sys.exit(f"No surah found in title: {title!r}")
        label = " ".join(re.findall(r"\d+(?:-\d+)?", title))
        suffix = f" {label}" if label else ""
        tracks.append(track(f"omran_{f['name']}", "recitation", " · ".join(ARABIC[n] for n in surahs) + suffix,
                            " · ".join(ENGLISH[n] for n in surahs) + suffix, surahs, url, seconds, "archive.org"))
    tracks += ibtihalat("omran", OMRAN_IBTIHALAT,
                        lambda f: strip_number((f.get("title") or f["name"]).replace(".mp3", "")))
    return {"id": "omran", "nameAr": "محمد عمران", "nameEn": "Mohamed Omran", "tracks": in_mushaf_order(tracks)}


# Builds an archive.org reciter from his radio recitations and, when given, an ibtihalat collection.
def radio_reciter(rid, name_ar, name_en, identifier, names, extra=()):
    tracks = radio_recitations(rid, identifier, names, JAMI_ALTURATH) + list(extra)
    return {"id": rid, "nameAr": name_ar, "nameEn": name_en, "tracks": in_mushaf_order(tracks)}


# Builds Sheikh Mohamed Ebada's murattal mushaf from archive.org, reading each surah's number from its file name.
def ebada():
    tracks = []
    for f in archive_files(EBADA_MUSHAF):
        n = int(re.search(r"سورة\s+(\d{3})", f["name"]).group(1))
        tracks.append(track(f"ebada_{n}", "contemporary", ARABIC[n], ENGLISH[n], [n],
                            archive_url(EBADA_MUSHAF, f["name"]), int(float(f.get("length", 0))), "archive.org"))
    tracks.sort(key=lambda t: t["surahs"][0])
    if len(tracks) != 114:
        sys.exit(f"Expected 114 surahs from Sheikh Mohamed Ebada, found {len(tracks)}")
    return {"id": "ebada", "nameAr": "محمد عبادة", "nameEn": "Mohamed Ebada", "tracks": tracks}


# Keeps Sheikh Taha al-Fashni's religious ibtihalat, leaving out love poems and secular muwashshahat.
def fashni_keep(f):
    return not any(w in f["name"] for w in ("ليلى", "الحان راحي", "ثم حب الحسين", "العشاق", "الغرام", "YouTube"))


# Titles one of Sheikh Taha al-Fashni's ibtihalat from its file name.
def fashni_title(f):
    title = f["name"][:-4].split("طه الفشني")[0]
    return strip_number(re.sub(r"\s*(-\s*مختلفة|التسجيل كامل|-\s*ستيديو.*)\s*$", "", title.strip()))


# Writes the section file.
def main():
    names = surah_names()
    reciters = [
        {**mp3quran("refaat", 241, "محمد رفعت", "Mohamed Refaat")},
        omran(names),
        {"id": "naqshbandi", "nameAr": "سيد النقشبندي", "nameEn": "Sayed al-Naqshbandi",
         "tracks": ibtihalat("naqshbandi", "Naqshbandii", lambda f: strip_number(f["name"][:-4]))},
        {"id": "tobar", "nameAr": "نصر الدين طوبار", "nameEn": "Nasr el-Din Tobar",
         "tracks": number_repeats(ibtihalat(
             "tobar", RARE_IBTIHALAT,
             lambda f: strip_number(re.sub(r"[-_]\s*نصر الدين طوبار.*$", "", f["title"])),
             lambda f: "طوبار" in (f.get("title") or "")))},
        radio_reciter("bahtimi", "كامل يوسف البهتيمي", "Kamel Youssef al-Bahtimi",
                      "Tilawat-Sheikh-Kamel-Youssef-Al-Bahtimi-From-Egypt-Radio-Studio-Part3", names,
                      ibtihalat("bahtimi", "bahtimi_202509",
                                lambda f: strip_number(f["name"][:-4].split(" - الشيخ")[0]))),
        radio_reciter("shuaisha", "أبو العينين شعيشع", "Abu al-Enein Shuaisha",
                      "Tilawat-Sheikh-Abu-Al-Anin-Shaisha-From--Egypt-Radio-Studio-Part3", names),
        radio_reciter("fashni", "طه الفشني", "Taha al-Fashni",
                      "Tilawat-Sheikh-Taha-Al-Fashni-From-Egypt-Radio-Studio-Part3", names,
                      ibtihalat("fashni", "Sheikh-Taha-Al-Fashni-Ibtihalat", fashni_title, fashni_keep)),
        radio_reciter("shashai", "عبد الفتاح الشعشاعي", "Abdel Fattah al-Shashai",
                      "Tilawat-Sheikh-Abdel-Fattah-Al-Shash-From-Egypt-Radio-Studio-Part3", names),
        mp3quran("sayyad", 37, "شعبان الصياد", "Shaaban al-Sayyad"),
        radio_reciter("zaher", "عبد العظيم زاهر", "Abdel Azim Zaher",
                      "Tilawat-Sheikh-Abdul-Azim-Zaher-From-Egypt-Radio-Studio-Part2", names),
        mp3quran(*CONTEMPORARY[0], kind="contemporary"),
        ebada(),
        *(mp3quran(*c, kind="contemporary") for c in CONTEMPORARY[1:]),
    ]
    data = {
        "_readme": "Generated by tool/classic_recitations/build_classics.py; do not edit by hand. Audio is streamed "
                   "from mp3quran.net and archive.org; each track names its source.",
        "reciters": reciters,
    }
    with open("assets/recitations/classics.json", "w", encoding="utf-8") as out:
        json.dump(data, out, ensure_ascii=False, indent=1)
        out.write("\n")
    for r in reciters:
        kinds = {}
        for t in r["tracks"]:
            kinds[t["kind"]] = kinds.get(t["kind"], 0) + 1
        print(r["id"], kinds)


if __name__ == "__main__":
    main()
