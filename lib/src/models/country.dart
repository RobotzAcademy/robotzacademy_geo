/// Country metadata parsed from GeoNames `countryInfo.txt`.
class Country {
  /// ISO 3166-1 alpha-2 code.
  final String iso2;

  /// ISO 3166-1 alpha-3 code.
  final String iso3;

  /// Display name.
  final String name;

  /// Telephone prefix.
  final String phone;

  /// Default ISO 4217 currency code.
  final String currencyCode;

  /// Optional postal code validation regex.
  final String? postalCodeRegex;

  /// Comma-split language codes supported in the country.
  final List<String> languages;

  /// Creates an immutable country record.
  const Country({
    required this.iso2,
    required this.iso3,
    required this.name,
    required this.phone,
    required this.currencyCode,
    this.postalCodeRegex,
    required this.languages,
  });

  /// Builds [Country] from a JSON map.
  factory Country.fromMap(Map<String, dynamic> map) {
    final languagesValue = map['languages'];
    return Country(
      iso2: (map['iso2'] as String? ?? '').trim(),
      iso3: (map['iso3'] as String? ?? '').trim(),
      name: (map['name'] as String? ?? '').trim(),
      phone: (map['phone'] as String? ?? '').trim(),
      currencyCode: (map['currencyCode'] as String? ?? '').trim(),
      postalCodeRegex:
          (map['postalCodeRegex'] as String?)?.trim().isEmpty ?? true
          ? null
          : (map['postalCodeRegex'] as String?)?.trim(),
      languages: languagesValue is List
          ? languagesValue
                .whereType<String>()
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .toList(growable: false)
          : const <String>[],
    );
  }

  /// Converts [Country] to JSON-ready map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'iso2': iso2,
      'iso3': iso3,
      'name': name,
      'phone': phone,
      'currencyCode': currencyCode,
      'postalCodeRegex': postalCodeRegex,
      'languages': languages,
    };
  }
}
