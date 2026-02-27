/// Immutable country record used by the geo package.
class Country {
  /// ISO 3166-1 alpha-2 country code (for example: `US`).
  final String? code;

  /// ISO 3166-1 alpha-3 country code.
  final String? iso3Code;

  /// Human-readable country name.
  final String? name;

  /// E.164 phone prefix without the plus symbol.
  final String? phoneCode;

  /// Primary capital city name.
  final String? capital;

  /// Two-letter continent code.
  final String? continentCode;

  /// Default ISO currency code.
  final String? currencyCode;

  /// Creates a country model.
  const Country({
    this.code,
    this.iso3Code,
    this.name,
    this.phoneCode,
    this.capital,
    this.continentCode,
    this.currencyCode,
  });

  /// Builds a [Country] from a generic key-value map.
  factory Country.fromMap(Map<String, dynamic> map) {
    return Country(
      code: map['code'] as String?,
      iso3Code: map['iso3Code'] as String?,
      name: map['name'] as String?,
      phoneCode: map['phoneCode'] as String?,
      capital: map['capital'] as String?,
      continentCode: map['continentCode'] as String?,
      currencyCode: map['currencyCode'] as String?,
    );
  }

  /// Converts this model into a serializable map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'code': code,
      'iso3Code': iso3Code,
      'name': name,
      'phoneCode': phoneCode,
      'capital': capital,
      'continentCode': continentCode,
      'currencyCode': currencyCode,
    };
  }
}
