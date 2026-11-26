final RegExp _marks = RegExp(r'[ؐ-ًؚ-ٰٟۖ-ۭـ]');
final RegExp _alef = RegExp('[ٱأإآ]');
final RegExp _symbols = RegExp(r"[-_'’`.,;:()\[\]/\\]");
final RegExp _spaces = RegExp(r'\s+');

// Lowercases text and strips Arabic diacritics, tatweel and letter variants (alef forms, taa marbuta, alef maqsura) so searches match plain typing.
String normalizeSearch(String text) => text
    .toLowerCase()
    .replaceAll(_marks, '')
    .replaceAll(_alef, 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه')
    .replaceAll(_symbols, ' ')
    .replaceAll(_spaces, ' ')
    .trim();
