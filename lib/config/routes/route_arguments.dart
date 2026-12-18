import 'package:mishkat/features/riwayat/data/models/riwaya.dart';

// Arguments for opening the mushaf reader on a surah and optional ayah.
class ReaderArgs {
  final int surahNumber;
  final int initialAyah;
  final bool highlightAyah;

  // Creates reader arguments; highlightAyah shades the opened ayah until the page changes or another ayah is tapped.
  const ReaderArgs({required this.surahNumber, this.initialAyah = 1, this.highlightAyah = false});
}

// Arguments for opening the tafsir of an ayah.
class TafsirArgs {
  final int surahNumber;
  final int ayahNumber;

  // Creates tafsir arguments.
  const TafsirArgs({required this.surahNumber, required this.ayahNumber});
}

// Arguments for opening the memorization setup on a surah starting from an ayah.
class HifzArgs {
  final int surahNumber;
  final int fromAyah;

  // Creates memorization arguments.
  const HifzArgs({required this.surahNumber, this.fromAyah = 1});
}

// Arguments for opening the similar phrases of an ayah.
class MutashabihatArgs {
  final int surahNumber;
  final int ayahNumber;

  // Creates mutashabihat arguments.
  const MutashabihatArgs({required this.surahNumber, required this.ayahNumber});
}

// Arguments for opening one similar phrase with all its ayahs.
class MutashabihPhraseArgs {
  final int phraseId;

  // Creates phrase arguments.
  const MutashabihPhraseArgs({required this.phraseId});
}

// Arguments for opening the player on a surah starting from an ayah.
class PlayerArgs {
  final int surahNumber;
  final int startAyah;

  // Creates player arguments.
  const PlayerArgs({required this.surahNumber, this.startAyah = 1});
}

// Arguments for opening the language list; firstLaunch opens the app afterwards instead of going back.
class LanguageArgs {
  final bool firstLaunch;

  // Creates language arguments.
  const LanguageArgs({this.firstLaunch = false});
}

// Arguments for opening the mushaf in a reading other than Hafs.
class RiwayaReaderArgs {
  final Riwaya riwaya;
  final int pageIndex;

  // Creates the reading reader arguments.
  const RiwayaReaderArgs({required this.riwaya, this.pageIndex = 0});
}

// Arguments for opening the ayah search, optionally with words already typed.
class AyahSearchArgs {
  final String initialQuery;

  // Creates ayah search arguments.
  const AyahSearchArgs({this.initialQuery = ''});
}
