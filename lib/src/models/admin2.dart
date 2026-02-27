/// Second-level administrative region (district/county).
class Admin2 {
  /// Full admin2 code in `<ISO2>.<ADMIN1>.<ADMIN2>` form.
  final String code;

  /// Country ISO2 code.
  final String countryIso2;

  /// Parent admin1 code in `<ISO2>.<ADMIN1>` form.
  final String admin1Code;

  /// Raw admin2 segment from GeoNames.
  final String admin2;

  /// Display name.
  final String name;

  /// ASCII-safe display name.
  final String asciiName;

  /// GeoNames identifier.
  final int? geonameId;

  /// Creates an immutable admin2 record.
  const Admin2({
    required this.code,
    required this.countryIso2,
    required this.admin1Code,
    required this.admin2,
    required this.name,
    required this.asciiName,
    this.geonameId,
  });

  /// Builds [Admin2] from a JSON map.
  factory Admin2.fromMap(Map<String, dynamic> map) {
    return Admin2(
      code: (map['code'] as String? ?? '').trim(),
      countryIso2: (map['countryIso2'] as String? ?? '').trim(),
      admin1Code: (map['admin1Code'] as String? ?? '').trim(),
      admin2: (map['admin2'] as String? ?? '').trim(),
      name: (map['name'] as String? ?? '').trim(),
      asciiName: (map['asciiName'] as String? ?? '').trim(),
      geonameId: map['geonameId'] as int?,
    );
  }

  /// Converts [Admin2] to JSON-ready map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'code': code,
      'countryIso2': countryIso2,
      'admin1Code': admin1Code,
      'admin2': admin2,
      'name': name,
      'asciiName': asciiName,
      'geonameId': geonameId,
    };
  }
}
