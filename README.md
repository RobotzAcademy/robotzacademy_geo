<!--
This README describes the package. If you publish this package to pub.dev,
this README's contents appear on the landing page for your package.

For information about how to write a good package README, see the guide for
[writing package pages](https://dart.dev/tools/pub/writing-package-pages).

For general information about developing packages, see the Dart guide for
[creating packages](https://dart.dev/guides/libraries/create-packages)
and the Flutter guide for
[developing packages and plugins](https://flutter.dev/to/develop-packages).
-->

TODO: Put a short description of the package here that helps potential users
know whether this package might be useful for them.

## Features

TODO: List what your package can do. Maybe include images, gifs, or videos.

## Getting started

TODO: List prerequisites and provide or point to information on how to
start using the package.

## Usage

TODO: Include short and useful examples for package users. Add longer examples
to `/example` folder.

```dart
const like = 'sample';
```

## Additional information

TODO: Tell users more about the package: where to find more information, how to
contribute to the package, how to file issues, what response they can expect
from the package authors, and more.

## Architecture Overview

- Models layer: Pure, serializable geo entities (`Country`, `AdminLevel1`,
  `AdminLevel2`, `City`, `PostalCode`, `GeoLocation`) with no business logic.
- Data source layer: Isolated contracts for asset loading, raw parsing, and
  processed dataset loading.
- Cache layer: In-memory cache containers and a placeholder index abstraction
  for fast lookup/search support.
- Service layer: `GeoRepository` as the package's public async API surface.
- Raw vs processed assets: `assets/geonames/raw/` stores original source files,
  while `assets/geonames/processed/` is reserved for prebuilt runtime datasets.
- Tool directory: `tool/` is reserved for future build-time generation and
  preprocessing scripts.
