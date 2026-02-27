/// Loads geo dataset assets from the package bundle.
///
/// Parsing and transformation are intentionally out of scope for this layer.
abstract class GeoAssetDataSource {
  /// Loads a UTF-8 text asset as a string.
  Future<String> loadTextAsset(String assetPath) => throw UnimplementedError();

  /// Loads a binary asset as bytes.
  Future<List<int>> loadBinaryAsset(String assetPath) =>
      throw UnimplementedError();
}
