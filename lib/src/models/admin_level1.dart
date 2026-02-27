import 'geo_location.dart';

/// First-level administrative division (state/province/region).
class AdminLevel1 {
  /// Country code this state belongs to.
  final String? countryCode;

  /// Administrative level-1 code.
  final String? stateCode;

  /// Display name.
  final String? name;

  /// ASCII-safe variant of [name].
  final String? asciiName;

  /// GeoNames identifier when available.
  final int? geonameId;

  /// Optional representative location.
  final GeoLocation? location;

  /// Creates an admin level-1 model.
  const AdminLevel1({
    this.countryCode,
    this.stateCode,
    this.name,
    this.asciiName,
    this.geonameId,
    this.location,
  });

  /// Builds an [AdminLevel1] from a key-value map.
  factory AdminLevel1.fromMap(Map<String, dynamic> map) {
    return AdminLevel1(
      countryCode: map['countryCode'] as String?,
      stateCode: map['stateCode'] as String?,
      name: map['name'] as String?,
      asciiName: map['asciiName'] as String?,
      geonameId: map['geonameId'] as int?,
      location: map['location'] is Map<String, dynamic>
          ? GeoLocation.fromMap(map['location'] as Map<String, dynamic>)
          : null,
    );
  }

  /// Converts this model to a map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'countryCode': countryCode,
      'stateCode': stateCode,
      'name': name,
      'asciiName': asciiName,
      'geonameId': geonameId,
      'location': location?.toMap(),
    };
  }
}
