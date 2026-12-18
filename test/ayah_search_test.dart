import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat/features/ayah_search/data/models/uthmani_search_text.dart';
import 'package:mishkat/features/ayah_search/data/requests_params/ayah_search_params.dart';

// Checks the ayah search against the bundled Hafs text, with counts that can be checked in any Quran concordance.
void main() {
  final json = jsonDecode(File('assets/quran/hafs_v18.json').readAsStringSync()) as Map<String, dynamic>;
  final ayahs = <(int, int, UthmaniSearchText)>[
    for (final entry in json.entries)
      for (var i = 0; i < (entry.value as List).length; i++)
        (int.parse(entry.key), i + 1, UthmaniSearchText.parse((entry.value as List)[i]['text'] as String)),
  ];

  // Returns the "surah:ayah" keys of the ayahs containing the typed words.
  List<String> search(String query) {
    final letters = UthmaniSearchText.normalizeQuery(query);
    return [for (final a in ayahs) if (a.$3.find(letters) != null) '${a.$1}:${a.$2}'];
  }

  // Returns the matched text of the given ayah.
  String matched(String query, int surah, int ayah) {
    final script = ayahs.firstWhere((a) => a.$1 == surah && a.$2 == ayah).$3;
    final match = script.find(UthmaniSearchText.normalizeQuery(query))!;
    return script.text.substring(match.$1, match.$2);
  }

  test('the whole text is indexed', () => expect(ayahs.length, 6236));

  test('well-known phrases are found the number of times they occur', () {
    expect(search('يا أيها الذين آمنوا').length, 89);
    expect(search('ياأيها الذين امنوا').length, 89);
    expect(search('لا إله إلا هو').length, 29);
    expect(search('الرحمن الرحيم').length, 6);
    expect(search('مسؤولا'), ['17:34', '17:36', '25:16', '33:15']);
    expect(search('داود').length, 16);
    expect(search('قل هو الله أحد'), ['112:1']);
  });

  test('plain spelling finds the Uthmani spelling, and the match covers one whole word of the ayah with its marks', () {
    // Tells whether the match is exactly one of the ayah's words as written in the file.
    bool wholeWord(String query, int surah, int ayah) {
      final script = ayahs.firstWhere((a) => a.$1 == surah && a.$2 == ayah).$3;
      return script.text.split(RegExp('[ \u00a0]')).contains(matched(query, surah, ayah));
    }

    expect(wholeWord('الصلاة', 2, 3), isTrue);
    expect(wholeWord('الصلاه', 2, 3), isTrue);
    expect(wholeWord('السماوات', 2, 33), isTrue);
    expect(wholeWord('إبراهيم', 2, 124), isTrue);
    expect(wholeWord('القرآن', 2, 185), isTrue);
    expect(wholeWord('يسألونك', 2, 189), isTrue);
    expect(wholeWord('اسرائيل', 2, 40), isTrue);
  });

  test('typed words do not run across a word break in the ayah', () {
    expect(search('داود'), isNot(contains('2:58')));
    expect(search('رءوف'), isNot(contains('2:26')));
  });

  test('a search needs two letters, not counting marks and spaces', () {
    expect(const AyahSearchParams(query: 'م').isSearchable, isFalse);
    expect(const AyahSearchParams(query: ' مَ ').isSearchable, isFalse);
    expect(const AyahSearchParams(query: 'من').isSearchable, isTrue);
  });
}
