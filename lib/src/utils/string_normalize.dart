/// Utility helpers for case/diacritic-insensitive matching.
class StringNormalize {
  /// Prevents instantiation.
  const StringNormalize._();

  /// Lowercases, trims, and removes common Latin diacritics.
  static String normalize(String input) {
    var value = input.trim().toLowerCase();
    if (value.isEmpty) {
      return value;
    }

    const replacements = <String, String>{
      'á': 'a',
      'à': 'a',
      'â': 'a',
      'ä': 'a',
      'ã': 'a',
      'å': 'a',
      'ā': 'a',
      'ă': 'a',
      'ą': 'a',
      'ç': 'c',
      'ć': 'c',
      'č': 'c',
      'ď': 'd',
      'é': 'e',
      'è': 'e',
      'ê': 'e',
      'ë': 'e',
      'ē': 'e',
      'ĕ': 'e',
      'ė': 'e',
      'ę': 'e',
      'ě': 'e',
      'ğ': 'g',
      'í': 'i',
      'ì': 'i',
      'î': 'i',
      'ï': 'i',
      'ī': 'i',
      'į': 'i',
      'ł': 'l',
      'ñ': 'n',
      'ń': 'n',
      'ó': 'o',
      'ò': 'o',
      'ô': 'o',
      'ö': 'o',
      'õ': 'o',
      'ø': 'o',
      'ō': 'o',
      'ř': 'r',
      'ś': 's',
      'š': 's',
      'ş': 's',
      'ß': 'ss',
      'ť': 't',
      'ú': 'u',
      'ù': 'u',
      'û': 'u',
      'ü': 'u',
      'ū': 'u',
      'ů': 'u',
      'ý': 'y',
      'ÿ': 'y',
      'ž': 'z',
      'ź': 'z',
      'ż': 'z',
      'æ': 'ae',
      'œ': 'oe',
    };

    replacements.forEach((key, replacement) {
      value = value.replaceAll(key, replacement);
    });

    return value;
  }
}
