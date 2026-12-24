import 'package:flutter/services.dart';

import '../domain/star_catalog.dart';

abstract interface class StarCatalogRepository {
  Future<StarCatalog> load();
}

class AssetStarCatalogRepository implements StarCatalogRepository {
  AssetStarCatalogRepository({AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  Future<StarCatalog>? _cached;

  @override
  Future<StarCatalog> load() => _cached ??= _load();

  Future<StarCatalog> _load() async => StarCatalog.decode(
    await _bundle.loadString('assets/catalogs/bright_stars_v1.json'),
  );
}
