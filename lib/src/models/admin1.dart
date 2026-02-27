/// First-level administrative region (state/province).
class Admin1 {
  /// Full admin1 code in `<ISO2>.<ADMIN1>` form, e.g. `US.CA`.
  final String code;

  /// Country ISO2 code.
  final String countryIso2;

  /// Raw admin1 segment from GeoNames.
  final String admin1;

  /// Display name.
  final String name;

  /// ASCII-safe display name.
  final String asciiName;

  /// GeoNames identifier.
  final int? geonameId;

  /// Creates an immutable admin1 record.
  const Admin1({
    required this.code,
    required this.countryIso2,
    required this.admin1,
    required this.name,
    required this.asciiName,
    this.geonameId,
  });

  /// Builds [Admin1] from a JSON map.
  factory Admin1.fromMap(Map<String, dynamic> map) {
    return Admin1(
      code: (map['code'] as String? ?? '').trim(),
      countryIso2: (map['countryIso2'] as String? ?? '').trim(),
      admin1: (map['admin1'] as String? ?? '').trim(),
      name: (map['name'] as String? ?? '').trim(),
      asciiName: (map['asciiName'] as String? ?? '').trim(),
      geonameId: map['geonameId'] as int?,
    );
  }

  /// Converts [Admin1] to JSON-ready map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'code': code,
      'countryIso2': countryIso2,
      'admin1': admin1,
      'name': name,
      'asciiName': asciiName,
      'geonameId': geonameId,
    };
  }
}
