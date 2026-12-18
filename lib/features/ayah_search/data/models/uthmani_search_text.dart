// An ayah in the Uthmani script prepared for searching with plain Arabic typing, keeping where each letter came from.
class UthmaniSearchText {
  final String text;
  final List<int> _letters;
  final List<bool> _optional;
  final List<int> _sources;

  // Creates the prepared text; use UthmaniSearchText.parse to build one from an ayah.
  const UthmaniSearchText._(this.text, this._letters, this._optional, this._sources);

  static const int _space = 0x20;
  static const int _alef = 0x0627;
  static const int _yeh = 0x064A;
  static const int _waw = 0x0648;
  static const int _heh = 0x0647;
  static const int _teh = 0x062A;
  static const int _tehMarbuta = 0x0629;
  static const int _daggerAlef = 0x0670;
  static const int _tatweel = 0x0640;

  // Alef and hamza forms, the superscript alef and the hamza marks: all count as one letter, and the mushaf may write them where plain typing does not.
  static const Set<int> _alefForms = {
    0x0627, 0x0671, 0x0623, 0x0625, 0x0622, 0x0621, 0x0624, 0x0626, //
    0x0670, 0x0654, 0x0655, 0x0656,
  };

  // Small waw and small yeh letters of the mushaf, which plain typing may or may not write.
  static const Map<int, int> _smallLetters = {0x06E5: _waw, 0x06E6: _yeh, 0x06E7: _yeh};

  // Reads an ayah into searchable letters, dropping marks and noting which letters the reader may skip.
  factory UthmaniSearchText.parse(String text) {
    final letters = <int>[];
    final optional = <bool>[];
    final sources = <int>[];
    // Adds one letter with its position in the ayah.
    void add(int letter, bool canSkip, int source) {
      letters.add(letter);
      optional.add(canSkip);
      sources.add(source);
    }

    var afterSpace = true;
    for (var i = 0; i < text.length; i++) {
      final c = text.codeUnitAt(i);
      if (_isSpace(c)) {
        if (!afterSpace) add(_space, false, i);
        afterSpace = true;
        continue;
      }
      afterSpace = false;
      final small = _smallLetters[c];
      if (small != null) {
        add(small, true, i);
        continue;
      }
      if (_alefForms.contains(c)) {
        add(_alef, true, i);
        continue;
      }
      if (c == _tatweel || _isMark(c)) continue;
      add(_letterClass(c), c == _waw && _wawBeforeDaggerAlef(text, i), i);
    }
    while (letters.isNotEmpty && letters.last == _space) {
      letters.removeLast();
      optional.removeLast();
      sources.removeLast();
    }
    return UthmaniSearchText._(text, letters, optional, sources);
  }

  // Turns typed text into the letters to look for: no marks, alef and hamza forms unified, single spaces.
  static List<int> normalizeQuery(String query) {
    final out = <int>[];
    for (final c in query.trim().codeUnits) {
      if (_isSpace(c)) {
        if (out.isNotEmpty && out.last != _space) out.add(_space);
        continue;
      }
      if (_alefForms.contains(c)) {
        out.add(_alef);
        continue;
      }
      if (c == _tatweel || _isMark(c)) continue;
      out.add(_letterClass(c));
    }
    while (out.isNotEmpty && out.last == _space) {
      out.removeLast();
    }
    return out;
  }

  // Returns how many letters, not counting spaces, the typed text has.
  static int letterCount(String query) => normalizeQuery(query).where((c) => c != _space).length;

  // Finds the first place the typed letters occur and returns its start and end in the ayah text, or null.
  (int, int)? find(List<int> query) {
    if (query.isEmpty) return null;
    for (var start = 0; start < _letters.length; start++) {
      if (!_same(_letters[start], query.first)) continue;
      final end = _matchFrom(start, query, 0);
      if (end >= 0) return (_sources[start], _endOfLetter(_sources[end - 1]));
    }
    return null;
  }

  // Matches the typed letters from the given positions and returns where the match ends, or -1.
  int _matchFrom(int i, List<int> query, int j) {
    if (j == query.length) return i;
    if (query[j] == _space) {
      if (i < _letters.length && _letters[i] == _space) {
        final end = _matchFrom(i + 1, query, j + 1);
        if (end >= 0) return end;
      }
      return _matchFrom(i, query, j + 1);
    }
    if (i == _letters.length) return -1;
    final letter = _letters[i];
    if (letter != _space && _same(letter, query[j])) {
      final end = _matchFrom(i + 1, query, j + 1);
      if (end >= 0) return end;
    }
    return _optional[i] ? _matchFrom(i + 1, query, j) : -1;
  }

  // Returns the position just after a letter and the marks written on it.
  int _endOfLetter(int source) {
    var end = source + 1;
    while (end < text.length) {
      final c = text.codeUnitAt(end);
      if (_isSpace(c) || !(_isMark(c) || c == _tatweel || _alefForms.contains(c) || _smallLetters.containsKey(c))) {
        break;
      }
      end++;
    }
    return end;
  }

  // Tells whether a mushaf letter answers a typed letter; taa marbuta also answers haa and taa.
  static bool _same(int letter, int typed) {
    if (letter == typed) return true;
    if (letter == _tehMarbuta) return typed == _heh || typed == _teh;
    if (typed == _tehMarbuta) return letter == _heh || letter == _teh;
    return false;
  }

  // Maps alef maqsura to yeh so both spellings match.
  static int _letterClass(int c) => c == 0x0649 ? _yeh : c;

  // Tells whether a waw carries a superscript alef, as in الصلوٰة, so it may stand for a typed alef.
  static bool _wawBeforeDaggerAlef(String text, int i) {
    var j = i + 1;
    while (j < text.length && _isMark(text.codeUnitAt(j))) {
      j++;
    }
    return j < text.length && text.codeUnitAt(j) == _daggerAlef;
  }

  // Tells whether a character is a space, including the no-break space.
  static bool _isSpace(int c) => c == _space || c == 0x00A0 || c == 0x0009 || c == 0x000A;

  // Tells whether a character is a vowel, Quranic annotation or symbol that searching ignores.
  static bool _isMark(int c) =>
      (c >= 0x0610 && c <= 0x061A) ||
      (c >= 0x064B && c <= 0x065F && c != 0x0654 && c != 0x0655 && c != 0x0656) ||
      (c >= 0x06D6 && c <= 0x06ED && !_smallLetters.containsKey(c)) ||
      (c >= 0x08D3 && c <= 0x08FF);
}
