import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat/features/adhkar/data/models/dhikr_model.dart';

// Checks the bundled morning, evening and sleep adhkar files.
void main() {
  // Reads one bundled adhkar file as raw items.
  List<Map<String, dynamic>> items(String name) => [
        for (final item in (jsonDecode(File('assets/adhkar/$name.json').readAsStringSync())['items'] as List<dynamic>))
          item as Map<String, dynamic>,
      ];

  // Returns the ids of one file.
  Set<int> ids(String name) => items(name).map((i) => i['id'] as int).toSet();

  test('morning has Hisn al-Muslim 75-98 without the evening-only dhikr and with morning wording only', () {
    expect(ids('morning'), {for (var i = 75; i <= 98; i++) i}..remove(97));
    final texts = items('morning').map((i) => i['text'] as String);
    expect(texts.any((t) => t.contains('أمسينا') || t.contains('أمسيت') || t.contains('[')), isFalse);
  });

  test('evening has Hisn al-Muslim 75-98 without the morning-only adhkar and with the full evening wording', () {
    expect(ids('evening'), {for (var i = 75; i <= 98; i++) i}..removeAll({93, 94, 95}));
    final texts = items('evening').map((i) => i['text'] as String).toList();
    expect(texts.any((t) => t.startsWith('أمسينا وأمسى الملك')), isTrue);
    expect(texts.any((t) => t.contains('إني أمسيت أُشْهِدُكَ')), isTrue);
    expect(texts.any((t) => t.contains('أَصْبَحْنَا وَأَصْبَحَ') || t.contains('أَصْبَحْتُ')), isFalse);
    expect(texts.any((t) => t.contains('...') || t.contains('[')), isFalse);
  });

  test('sleep has the whole Hisn al-Muslim sleep chapter', () {
    expect(ids('sleep'), {for (var i = 99; i <= 111; i++) i});
  });

  test('every dhikr parses, has a count and a Hisn al-Muslim source, and is marked for review', () {
    for (final name in ['morning', 'evening', 'sleep']) {
      for (final item in items(name)) {
        final dhikr = DhikrModel.fromJson(item);
        expect(dhikr.text, isNotEmpty);
        expect(dhikr.count, greaterThan(0));
        expect(dhikr.source, startsWith('حصن المسلم'));
        expect(item['needs_review'], isTrue, reason: '$name ${item['id']}');
      }
    }
  });
}
