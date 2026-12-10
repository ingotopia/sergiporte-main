/// Search normalisation (business rule BR-31).
///
/// SQLite's `lower()` does not fold accents, so every searchable name is
/// stored a second time in this form and the user's query is normalised the
/// same way before it is compared: "PIRÃO", "pirão" and "pirao" all become
/// "pirao", and "São Cristóvão" becomes "sao cristovao".
String normaliseForSearch(String input) {
  final StringBuffer buffer = StringBuffer();
  bool pendingSpace = false;
  for (final int rune in input.toLowerCase().runes) {
    final String character = String.fromCharCode(rune);
    final String folded = _folding[character] ?? character;
    if (folded.trim().isEmpty) {
      // Runs of spaces, tabs and line breaks become a single space.
      pendingSpace = buffer.isNotEmpty;
      continue;
    }
    if (pendingSpace) {
      buffer.write(' ');
      pendingSpace = false;
    }
    buffer.write(folded);
  }
  return buffer.toString();
}

/// Accented letters of Portuguese (and a few common in names) mapped to
/// their plain letter. Hyphens and apostrophes count as spaces, so
/// "pé-de-moleque" matches "pe de moleque".
const Map<String, String> _folding = <String, String>{
  'á': 'a',
  'à': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'í': 'i',
  'ì': 'i',
  'î': 'i',
  'ï': 'i',
  'ó': 'o',
  'ò': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ú': 'u',
  'ù': 'u',
  'û': 'u',
  'ü': 'u',
  'ç': 'c',
  'ñ': 'n',
  '-': ' ',
  "'": ' ',
  '’': ' ',
};
