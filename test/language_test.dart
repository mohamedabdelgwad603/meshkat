import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat/core/api/api_consumer.dart';
import 'package:mishkat/core/api/end_points.dart';
import 'package:mishkat/core/services/local_storage/cache_helper.dart';
import 'package:mishkat/core/utills/interface_languages.dart';
import 'package:mishkat/features/language/data/datasources/language_local_data_source.dart';
import 'package:mishkat/features/language/data/models/translation_edition_model.dart';
import 'package:mishkat/features/language/data/repo_imp/language_repo_imp.dart';
import 'package:mishkat/features/language/data/requests_params/select_edition_params.dart';
import 'package:mishkat/features/language/data/requests_params/select_language_params.dart';
import 'package:mishkat/features/quran_translation/data/datasources/quran_translation_local_data_source.dart';
import 'package:mishkat/features/quran_translation/data/datasources/quran_translation_remote_data_source.dart';
import 'package:mishkat/features/quran_translation/data/models/ayah_translation_model.dart';
import 'package:mishkat/features/quran_translation/data/repo_imp/quran_translation_repo_imp.dart';
import 'package:mishkat/features/quran_translation/data/requests_params/ayah_translation_params.dart';
import 'package:mishkat/features/quran_translation/presentation/cubit/ayah_translation_cubit.dart';
import 'package:mishkat/features/quran_translation/presentation/cubit/ayah_translation_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Counts surah downloads so caching can be checked without the network.
class _FakeRemote implements QuranTranslationRemoteDataSource {
  int downloads = 0;

  // Returns two ayahs of the asked surah.
  @override
  Future<List<AyahTranslationModel>> getSurah(TranslationEditionModel edition, int surah) async {
    final editionKey = edition.key;
    downloads++;
    return [
      AyahTranslationModel(surah: surah, ayah: 1, text: '$editionKey $surah:1', footnotes: ''),
      AyahTranslationModel(surah: surah, ayah: 2, text: '$editionKey $surah:2', footnotes: '[1] note'),
    ];
  }

  // Returns one refreshed edition.
  @override
  Future<List<TranslationEditionModel>> getEditions() async => [
        TranslationEditionModel(
          key: 'english_saheeh',
          title: 'English Translation - Noor International Center',
          description: '',
          version: '9.9.9',
          lastUpdate: DateTime.utc(2027),
          rtl: false,
        ),
      ];
}

// Returns the English Saheeh edition at the given version.
TranslationEditionModel _saheeh(String version) => TranslationEditionModel(
      key: 'english_saheeh',
      title: 'English Translation - Noor International Center',
      description: '',
      version: version,
      lastUpdate: DateTime.utc(2026),
      rtl: false,
    );

// Records the requested URL and answers like the Quran.com translations API.
class _FakeApi implements ApiConsumer {
  String? lastPath;

  // Returns two Hebrew ayahs.
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters}) async {
    lastPath = path;
    return {
      'translations': [
        {'resource_id': 233, 'text': 'בשם אללה הרחמן הרחום,'},
        {'resource_id': 233, 'text': 'השבח לאללה, ריבון העולמים,'},
      ],
    };
  }

  // Not used by these tests.
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// Checks the interface files, the languages list, the saved choices and the translation cache.
void main() {
  final english = jsonDecode(File('assets/translations/en.json').readAsStringSync()) as Map<String, dynamic>;
  final languages = jsonDecode(File('assets/languages/languages.json').readAsStringSync()) as Map<String, dynamic>;

  // Creates a language data source over empty or given storage.
  Future<LanguageLocalDataSourceImp> languageSource([Map<String, Object> prefs = const {}]) async {
    SharedPreferences.setMockInitialValues(prefs);
    return LanguageLocalDataSourceImp(
      CacheHelper(await SharedPreferences.getInstance()),
      loadAsset: (p) => File(p).readAsString(),
    );
  }

  test('every interface language has a file whose keys and placeholders match English', () {
    for (final code in interfaceLanguages) {
      final file = File('assets/translations/$code.json');
      expect(file.existsSync(), isTrue, reason: code);
      final values = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      for (final e in values.entries) {
        expect(english.containsKey(e.key), isTrue, reason: '$code ${e.key}');
        final value = e.value;
        final base = english[e.key];
        if (value is Map<String, dynamic> && base is Map<String, dynamic>) {
          // Plural texts: the same forms as English, the general form keeps its number, and no form has more than one.
          expect(value.keys.toSet(), base.keys.toSet(), reason: '$code ${e.key}');
          expect('${value['other']}'.split('{}').length, '${base['other']}'.split('{}').length, reason: '$code ${e.key}');
          for (final form in value.values) {
            expect('$form'.split('{}').length, lessThanOrEqualTo(2), reason: '$code ${e.key}');
          }
          continue;
        }
        expect('$value'.split('{}').length, '$base'.split('{}').length, reason: '$code ${e.key}');
      }
    }
    final arabic = jsonDecode(File('assets/translations/ar.json').readAsStringSync()) as Map<String, dynamic>;
    expect(arabic.keys.toSet(), english.keys.toSet());
  });

  test('the languages list matches QuranEnc and the interface languages', () {
    final list = languages['languages'] as List<dynamic>;
    expect((list.first as Map)['code'], 'ar');
    expect((list.first as Map)['editions'], isEmpty);
    final editions = [for (final l in list) ...(l as Map)['editions'] as List<dynamic>];
    expect(editions.length, 78);
    expect({for (final e in editions) (e as Map)['key']}.length, 78);
    expect(editions.every((e) => (e as Map)['source'] == null), isTrue, reason: 'every translation is from QuranEnc');
    final hebrew = list.firstWhere((l) => (l as Map)['code'] == 'he') as Map;
    expect(((hebrew['editions'] as List).single as Map)['key'], 'hebrew_darussalam');
    expect({
      for (final l in list)
        if ((l as Map)['ui'] == true) l['code']
    }, interfaceLanguages.toSet());
  });

  test('a new user must choose; someone who already used the app keeps their language', () async {
    expect((await (await languageSource()).getSelection()).chosen, isFalse);
    final previous = await (await languageSource({'locale': 'en'})).getSelection();
    expect(previous.chosen, isTrue);
    expect(previous.languageCode, 'en');
  });

  test('choices are saved and refreshed versions replace the bundled ones', () async {
    final source = await languageSource();
    final repo = LanguageRepoImp(source);
    await repo.selectLanguage(const SelectLanguageParams('ur'));
    await repo.selectEdition(const SelectEditionParams(languageCode: 'en', editionKey: 'english_hilali_khan'));
    final selection = await source.getSelection();
    expect(selection.languageCode, 'ur');
    expect(selection.chosen, isTrue);
    expect(selection.editionByLanguage['en'], 'english_hilali_khan');
    await source.saveEditions(await _FakeRemote().getEditions());
    final en = (await source.getLanguages()).firstWhere((l) => l.code == 'en');
    expect(en.editions.firstWhere((e) => e.key == 'english_saheeh').version, '9.9.9');
  });

  test('a surah is downloaded once, read from the device after, and fetched again for a new version', () async {
    final dir = await Directory.systemTemp.createTemp('mishkat_translations');
    addTearDown(() => dir.delete(recursive: true));
    final remote = _FakeRemote();
    final repo = QuranTranslationRepoImp(
      remote,
      QuranTranslationLocalDataSourceImp(baseDirectory: () async => dir),
      await languageSource(),
    );
    final first = AyahTranslationParams(edition: _saheeh('1.0'), surah: 2, ayah: 2);
    final a = await repo.getAyahTranslation(first);
    final b = await repo.getAyahTranslation(
      AyahTranslationParams(edition: _saheeh('1.0'), surah: 2, ayah: 1),
    );
    expect(a.fold((_) => null, (t) => t.footnotes), '[1] note');
    expect(b.fold((_) => null, (t) => t.text), 'english_saheeh 2:1');
    expect(remote.downloads, 1);
    await repo.getAyahTranslation(
      AyahTranslationParams(edition: _saheeh('1.1'), surah: 2, ayah: 1),
    );
    expect(remote.downloads, 2);
    final folders = dir.listSync(recursive: true).whereType<Directory>().map((d) => d.path.split('/').last);
    expect(folders.where((f) => f.startsWith('english_saheeh_')), ['english_saheeh_1.1']);
    final missing = await repo.getAyahTranslation(
      AyahTranslationParams(edition: _saheeh('1.1'), surah: 2, ayah: 99),
    );
    expect(missing.isLeft(), isTrue);
  });

  test('translations served by Quran.com are fetched there and numbered by their order in the surah', () async {
    final api = _FakeApi();
    final hebrew = TranslationEditionModel.fromJson({
      'key': 'qurancom_233',
      'title': 'Hebrew Translation - Dar Al-Salam Center',
      'version': '',
      'lastUpdate': 0,
      'direction': 'rtl',
      'source': 'qurancom',
    });
    final ayahs = await QuranTranslationRemoteDataSourceImp(api).getSurah(hebrew, 1);
    expect(api.lastPath, EndPoints.quranComTranslation(233, 1));
    expect([for (final a in ayahs) a.ayah], [1, 2]);
    expect(ayahs.first.text, 'בשם אללה הרחמן הרחום,');
    expect(hebrew.rtl, isTrue);
  });

  test('Arabic shows no translation; other languages use the chosen or first translation', () async {
    final dir = await Directory.systemTemp.createTemp('mishkat_translations');
    addTearDown(() => dir.delete(recursive: true));
    final source = await languageSource({'locale': 'ar'});
    final languageRepo = LanguageRepoImp(source);
    final repo = QuranTranslationRepoImp(
      _FakeRemote(),
      QuranTranslationLocalDataSourceImp(baseDirectory: () async => dir),
      source,
    );
    final arabic = AyahTranslationCubit(repo, languageRepo);
    await arabic.load(1, 1);
    expect(arabic.state, isA<AyahTranslationInitial>());
    await languageRepo.selectLanguage(const SelectLanguageParams('tr'));
    await languageRepo.selectEdition(const SelectEditionParams(languageCode: 'tr', editionKey: 'turkish_shaban'));
    final turkish = AyahTranslationCubit(repo, languageRepo);
    await turkish.load(1, 2);
    final state = turkish.state as AyahTranslationSuccess;
    expect(state.edition.key, 'turkish_shaban');
    expect(state.translation.text, 'turkish_shaban 1:2');
  });
}
