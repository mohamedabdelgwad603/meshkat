import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:mishkat/features/quran_translation/data/models/ayah_translation_model.dart';

// Keeps downloaded translation surahs as files, one folder per translation version.
abstract class QuranTranslationLocalDataSource {
  // Returns a saved surah, or null when it was not downloaded for this version yet.
  Future<List<AyahTranslationModel>?> readSurah(String editionKey, String version, int surah);

  // Saves a downloaded surah.
  Future<void> writeSurah(String editionKey, String version, int surah, List<AyahTranslationModel> ayahs);
}

// File implementation of QuranTranslationLocalDataSource.
class QuranTranslationLocalDataSourceImp implements QuranTranslationLocalDataSource {
  final Future<Directory> Function() _baseDirectory;

  // Creates the data source; the base folder can be replaced in tests.
  QuranTranslationLocalDataSourceImp({Future<Directory> Function()? baseDirectory})
      : _baseDirectory = baseDirectory ?? getApplicationSupportDirectory;

  // Returns a saved surah, or null when it was not downloaded for this version yet.
  @override
  Future<List<AyahTranslationModel>?> readSurah(String editionKey, String version, int surah) async {
    final file = await _file(editionKey, version, surah);
    if (!await file.exists()) return null;
    try {
      return [
        for (final a in jsonDecode(await file.readAsString()) as List<dynamic>)
          AyahTranslationModel.fromJson(a as Map<String, dynamic>),
      ];
    } on FormatException {
      await file.delete();
      return null;
    }
  }

  // Saves a downloaded surah and removes copies of older versions of the same translation.
  @override
  Future<void> writeSurah(String editionKey, String version, int surah, List<AyahTranslationModel> ayahs) async {
    final file = await _file(editionKey, version, surah);
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode([for (final a in ayahs) a.toJson()]));
    final root = file.parent.parent;
    await for (final entry in root.list()) {
      final name = entry.uri.pathSegments.where((s) => s.isNotEmpty).last;
      if (entry is Directory && name.startsWith('${editionKey}_') && name != _folder(editionKey, version)) {
        await entry.delete(recursive: true);
      }
    }
  }

  // Returns the file of one surah of one translation version.
  Future<File> _file(String editionKey, String version, int surah) async {
    final base = await _baseDirectory();
    return File('${base.path}/quran_translations/${_folder(editionKey, version)}/$surah.json');
  }

  // Returns the folder name of one translation version.
  static String _folder(String editionKey, String version) =>
      '${editionKey}_${version.replaceAll(RegExp(r'[^0-9A-Za-z.]'), '')}';
}
