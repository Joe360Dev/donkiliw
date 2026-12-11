/// Folds text for search so that case, look-alike letters and accents don't
/// matter. Must match normalize_for_search() in scripts/rebuild_static_db.py,
/// which fills the hymn.search_text column with the same folding.
const Map<String, String> _searchFold = {
  'ε': 'ɛ', 'ↄ': 'ɔ', 'ɳ': 'ɲ', 'ı': 'i', //
  '’': "'", '‘': "'", ' ': ' ',
  'à': 'a', 'á': 'a', 'â': 'a', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
  'í': 'i', 'î': 'i', 'ï': 'i', 'ó': 'o', 'ô': 'o', 'ú': 'u', 'û': 'u',
  'ç': 'c', 'а': 'a', 'е': 'e', 'о': 'o', 'к': 'k',
};

String normalizeForSearch(String text) {
  final buffer = StringBuffer();
  for (final rune in text.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_searchFold[char] ?? char);
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}
