"""Builds assets/geo/cities.json from GeoNames (CC BY 4.0) and CLDR (Unicode License).

Usage: python3 -I tool/cities/build_cities.py <data dir> <output json>

<data dir> must contain, downloaded from their official sources:
  cities15000.txt         https://download.geonames.org/export/dump/cities15000.zip
  alternateNamesV2.txt    https://download.geonames.org/export/dump/alternateNamesV2.zip
  ar_territories.json     https://cdn.jsdelivr.net/npm/cldr-localenames-full@45.0.0/main/ar/territories.json
  en_territories.json     https://cdn.jsdelivr.net/npm/cldr-localenames-full@45.0.0/main/en/territories.json

Keeps every capital and every city of at least 100,000 people, with its English and Arabic names,
coordinates, ISO country code and IANA timezone. Arabic city names come from GeoNames alternate
names (isolanguage=ar, preferring names marked preferred and skipping historic and colloquial
ones); cities without one keep the English name.
"""
import csv
import json
import sys

MIN_POPULATION = 100_000


def load_cities(path):
    cities = {}
    with open(path, encoding='utf-8') as f:
        for row in csv.reader(f, delimiter='\t', quoting=csv.QUOTE_NONE):
            geoname_id, name, _ascii, _alt, lat, lng, _fclass, fcode, country = row[:9]
            population = int(row[14] or 0)
            timezone = row[17]
            if not timezone or not country:
                continue
            if population < MIN_POPULATION and fcode != 'PPLC':
                continue
            cities[geoname_id] = {
                'en': name,
                'lat': round(float(lat), 4),
                'lng': round(float(lng), 4),
                'cc': country,
                'tz': timezone,
                'pop': population,
            }
    return cities


def load_arabic_names(path, ids):
    best = {}
    with open(path, encoding='utf-8') as f:
        for line in f:
            parts = line.rstrip('\n').split('\t')
            if len(parts) < 4 or parts[2] != 'ar' or parts[1] not in ids:
                continue
            is_preferred = len(parts) > 4 and parts[4] == '1'
            is_short = len(parts) > 5 and parts[5] == '1'
            is_colloquial = len(parts) > 6 and parts[6] == '1'
            is_historic = len(parts) > 7 and parts[7] == '1'
            if is_colloquial or is_historic:
                continue
            score = (2 if is_preferred else 0) + (0 if is_short else 1)
            current = best.get(parts[1])
            if current is None or score > current[0]:
                best[parts[1]] = (score, parts[3].strip())
    return {k: v[1] for k, v in best.items()}


def load_territories(path, locale):
    data = json.load(open(path, encoding='utf-8'))
    return data['main'][locale]['localeDisplayNames']['territories']


def main(data_dir, out_path):
    cities = load_cities(f'{data_dir}/cities15000.txt')
    arabic = load_arabic_names(f'{data_dir}/alternateNamesV2.txt', set(cities))
    ar_countries = load_territories(f'{data_dir}/ar_territories.json', 'ar')
    en_countries = load_territories(f'{data_dir}/en_territories.json', 'en')
    rows = []
    for geoname_id, city in sorted(cities.items(), key=lambda c: (-c[1]['pop'], c[1]['en'])):
        cc = city['cc']
        rows.append({
            'id': int(geoname_id),
            'en': city['en'],
            'ar': arabic.get(geoname_id, city['en']),
            'cc': cc,
            'lat': city['lat'],
            'lng': city['lng'],
            'tz': city['tz'],
        })
    countries = {
        cc: {'en': en_countries.get(cc, cc), 'ar': ar_countries.get(cc, en_countries.get(cc, cc))}
        for cc in sorted({r['cc'] for r in rows})
    }
    with open(out_path, 'w', encoding='utf-8') as f:
        json.dump({'countries': countries, 'cities': rows}, f, ensure_ascii=False, separators=(',', ':'))
    with_ar = sum(1 for r in rows if r['ar'] != r['en'])
    print(f'cities: {len(rows)}, with Arabic name: {with_ar}, countries: {len(countries)}')


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
