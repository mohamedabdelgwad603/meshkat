// One ayah that contains the searched words, with the part of its text to show and the match inside it.
class AyahSearchResultModel {
  final int surahNumber;
  final int ayahNumber;
  final int page;
  final String surahName;
  final String surahEnglishName;
  final String snippet;
  final int matchStart;
  final int matchEnd;
  final bool cutBefore;
  final bool cutAfter;

  // Creates the result.
  const AyahSearchResultModel({
    required this.surahNumber,
    required this.ayahNumber,
    required this.page,
    required this.surahName,
    required this.surahEnglishName,
    required this.snippet,
    required this.matchStart,
    required this.matchEnd,
    this.cutBefore = false,
    this.cutAfter = false,
  });

  // Returns the surah name suited to the current language.
  String displaySurah(bool isArabic) => isArabic || surahEnglishName.isEmpty ? surahName : surahEnglishName;

  // Builds a placeholder result for Skeletonizer loading states.
  factory AyahSearchResultModel.dummy() => const AyahSearchResultModel(
        surahNumber: 1,
        ayahNumber: 2,
        page: 1,
        surahName: 'الفاتحة',
        surahEnglishName: 'Al-Faatiha',
        snippet: 'ٱلۡحَمۡدُ لِلَّهِ رَبِّ ٱلۡعَٰلَمِينَ',
        matchStart: 0,
        matchEnd: 9,
      );
}
