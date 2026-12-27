import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/models/cosmic_object.dart';
import '../../domain/models/star_data.dart';

abstract class CosmosCatalogRepository {
  Future<List<CosmicObject>> loadObjects();
  Future<StarCatalogData> loadStarCatalog();
}

class AssetCosmosCatalogRepository implements CosmosCatalogRepository {
  const AssetCosmosCatalogRepository({AssetBundle? bundle}) : _bundle = bundle;

  final AssetBundle? _bundle;
  AssetBundle get _effectiveBundle => _bundle ?? rootBundle;

  @override
  Future<List<CosmicObject>> loadObjects() async {
    final raw =
        await _effectiveBundle.loadString('assets/data/cosmic_objects.json');
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => CosmicObject.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<StarCatalogData> loadStarCatalog() async {
    final raw =
        await _effectiveBundle.loadString('assets/data/star_catalog.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return StarCatalogData.fromJson(json);
  }
}
