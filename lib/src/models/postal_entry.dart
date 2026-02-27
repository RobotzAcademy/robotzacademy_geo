/// Postal record from processed GeoNames postal shards.
class PostalEntry {
  /// Country ISO2 code.
  final String countryIso2;

  /// Postal code text.
  final String postalCode;

  /// Place name.
  final String placeName;

  /// Parent admin1 code in `<ISO2>.<ADMIN1>` form.
  final String admin1Code;

  /// Optional parent admin2 code in `<ISO2>.<ADMIN1>.<ADMIN2>` form.
  final String? admin2Code;

  /// Latitude.
  final double? lat;

  /// Longitude.
  final double? lon;

  /// Creates an immutable postal entry.
  const PostalEntry({
    required this.countryIso2,
    required this.postalCode,
    required this.placeName,
    required this.admin1Code,
    this.admin2Code,
    this.lat,
    this.lon,
  });

  /// Builds [PostalEntry] from a JSON map.
  factory PostalEntry.fromMap(Map<String, dynamic> map) {
    return PostalEntry(
      countryIso2: (map['countryIso2'] as String? ?? '').trim(),
      postalCode: (map['postalCode'] as String? ?? '').trim(),
      placeName: (map['placeName'] as String? ?? '').trim(),
      admin1Code: (map['admin1Code'] as String? ?? '').trim(),
      admin2Code: (map['admin2Code'] as String?)?.trim().isEmpty ?? true
          ? null
          : (map['admin2Code'] as String?)?.trim(),
      lat: (map['lat'] as num?)?.toDouble(),
      lon: (map['lon'] as num?)?.toDouble(),
    );
  }

  /// Converts [PostalEntry] to JSON-ready map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'countryIso2': countryIso2,
      'postalCode': postalCode,
      'placeName': placeName,
      'admin1Code': admin1Code,
      'admin2Code': admin2Code,
      'lat': lat,
      'lon': lon,
    };
  }
}
