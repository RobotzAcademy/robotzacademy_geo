/// Utility entry points for future string normalization behavior.
class StringNormalizer {
  /// Prevents instantiation.
  const StringNormalizer._();

  /// Normalizes a value for search (trim/lowercase/accent handling).
  static String normalizeForSearch(String value) => throw UnimplementedError();

  /// Removes diacritics from a value.
  static String removeAccents(String value) => throw UnimplementedError();

  /// Returns a lowercase, trimmed value.
  static String toLowerTrimmed(String value) => throw UnimplementedError();
}
