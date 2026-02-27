/// Geographic coordinates and optional precision metadata.
class GeoLocation {
  /// Decimal latitude coordinate.
  final double? latitude;

  /// Decimal longitude coordinate.
  final double? longitude;

  /// Optional precision radius in kilometers.
  final double? accuracyRadiusKm;

  /// Creates an immutable geo location model.
  const GeoLocation({
    this.latitude,
    this.longitude,
    this.accuracyRadiusKm,
  });

  /// Builds a [GeoLocation] from a map.
  factory GeoLocation.fromMap(Map<String, dynamic> map) {
    return GeoLocation(
      latitude: map['latitude'] as double?,
      longitude: map['longitude'] as double?,
      accuracyRadiusKm: map['accuracyRadiusKm'] as double?,
    );
  }

  /// Converts this model into a serializable map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'latitude': latitude,
      'longitude': longitude,
      'accuracyRadiusKm': accuracyRadiusKm,
    };
  }
}
