import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat/core/api/api_consumer.dart';
import 'package:mishkat/core/api/end_points.dart';
import 'package:mishkat/features/player/data/datasources/player_remote_data_source.dart';
import 'package:mishkat/features/player/data/requests_params/surah_audio_params.dart';

// Answers like Al Quran Cloud: a short editions list and a two-ayah surah.
class _FakeApi implements ApiConsumer {
  // Returns the editions list or a surah, depending on the path.
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters}) async {
    if (path == EndPoints.editions) {
      return {
        'data': [
          {'identifier': 'ar.alafasy', 'name': 'مشاري راشد العفاسي', 'englishName': 'Alafasy', 'type': 'versebyverse'},
          {'identifier': 'ar.faresabbad', 'name': 'فارس عباد', 'englishName': 'Fares Abbad', 'type': 'surahbysurah'},
          {'identifier': 'ar.nasseralqatami', 'name': 'ناصر القطامي', 'englishName': 'Nasser al-Qatami', 'type': 'surahbysurah'},
          {'identifier': 'ar.mohamedtablawi', 'name': 'محمد الطبلاوي', 'englishName': 'Mohamed at-Tablawi', 'type': 'surahbysurah'},
          {'identifier': 'ar.someoneelse', 'name': 'x', 'englishName': 'x', 'type': 'surahbysurah'},
          {'identifier': 'ar.minshawi', 'name': 'محمد صديق المنشاوي', 'englishName': 'Minshawi', 'type': 'translation'},
          {
            'identifier': 'ar.minshawimujawwad',
            'name': 'محمد صديق المنشاوي (المجود)',
            'englishName': 'Minshawy (Mujawwad)',
            'type': 'translation',
          },
        ],
      };
    }
    return {
      'data': {
        'ayahs': [
          {'number': 8, 'numberInSurah': 1, 'audio': null},
          {'number': 9, 'numberInSurah': 2, 'audio': null},
        ],
      },
    };
  }

  // Not used by these tests.
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// Checks that the added reciters are listed and play ayah by ayah from EveryAyah.
void main() {
  final source = PlayerRemoteDataSourceImp(_FakeApi());

  test('Fares Abbad, Nasser al-Qatami and al-Tablawi are listed; other surah-only editions are not', () async {
    final ids = (await source.getReciters()).map((r) => r.identifier).toSet();
    expect(ids, containsAll(['ar.faresabbad', 'ar.nasseralqatami', 'ar.mohamedtablawi', 'ar.alafasy']));
    expect(ids.contains('ar.someoneelse'), isFalse);
  });

  test('Al-Minshawi is listed both murattal and mujawwad, pinned at the top in that order', () async {
    final ids = (await source.getReciters()).map((r) => r.identifier).toList();
    expect(ids.indexOf('ar.minshawimujawwad'), ids.indexOf('ar.minshawi') + 1);
    expect(ids.indexOf('ar.minshawi'), lessThan(ids.indexOf('ar.alafasy')));
  });

  test('Al-Minshawi mujawwad plays the real mujawwad recording from EveryAyah, not the murattal one', () async {
    final ayahs = await source.getSurahAudio(const SurahAudioParams(surahNumber: 1, reciter: 'ar.minshawimujawwad'));
    expect(ayahs.first.audioUrl, 'https://everyayah.com/data/Minshawy_Mujawwad_64kbps/001001.mp3');
  });

  test('their ayahs play from the matching EveryAyah folder', () async {
    for (final entry in {
      'ar.faresabbad': 'Fares_Abbad_64kbps',
      'ar.nasseralqatami': 'Nasser_Alqatami_128kbps',
      'ar.mohamedtablawi': 'Mohammad_al_Tablaway_128kbps',
    }.entries) {
      final ayahs = await source.getSurahAudio(SurahAudioParams(surahNumber: 2, reciter: entry.key));
      expect(ayahs.map((a) => a.audioUrl), [
        'https://everyayah.com/data/${entry.value}/002001.mp3',
        'https://everyayah.com/data/${entry.value}/002002.mp3',
      ]);
    }
  });
}
