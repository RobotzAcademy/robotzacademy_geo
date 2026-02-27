/// City entry from processed GeoNames city shards.
class City {
  /// GeoNames numeric id.
  final int id;

  /// Display name.
  final String name;

  /// Latitude.
  final double lat;

  /// Longitude.
  final double lon;

  /// Country ISO2 code.
  final String countryIso2;

  /// Parent admin1 code in `<ISO2>.<ADMIN1>` form.
  final String admin1Code;

  /// Optional parent admin2 code in `<ISO2>.<ADMIN1>.<ADMIN2>` form.
  final String? admin2Code;

  /// Time zone id.
  final String? tz;

  /// Creates an immutable city entry.
  const City({
    required this.id,
    required this.name,
    required this.lat,
    required this.lon,
    required this.countryIso2,
    required this.admin1Code,
    this.admin2Code,
    this.tz,
  });

  /// Builds [City] from a JSON map.
  factory City.fromMap(Map<String, dynamic> map) {
    return City(
      id: map['id'] as int? ?? 0,
      name: (map['name'] as String? ?? '').trim(),
      lat: (map['lat'] as num?)?.toDouble() ?? 0,
      lon: (map['lon'] as num?)?.toDouble() ?? 0,
      countryIso2: (map['countryIso2'] as String? ?? '').trim(),
      admin1Code: (map['admin1Code'] as String? ?? '').trim(),
      admin2Code: (map['admin2Code'] as String?)?.trim().isEmpty ?? true
          ? null
          : (map['admin2Code'] as String?)?.trim(),
      tz: (map['tz'] as String?)?.trim().isEmpty ?? true
          ? null
          : (map['tz'] as String?)?.trim(),
    );
  }

  /// Converts [City] to JSON-ready map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'lat': lat,
      'lon': lon,
      'countryIso2': countryIso2,
      'admin1Code': admin1Code,
      'admin2Code': admin2Code,
      'tz': tz,
    };
  }
}
