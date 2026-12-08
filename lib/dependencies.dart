import 'dart:math';

import 'data/services/expedition_service.dart';
import 'data/services/shop_service.dart';
import 'data/services/storage_service.dart';

/// Assembles app-wide singleton services, repositories, and ViewModels
/// in one place (NFR-ARS-03, NFR-ARS-04).
class AppDependencies {
  AppDependencies._({
    required this.storageService,
    required this.shopService,
    required this.expeditionService,
  });

  final StorageService storageService;
  final ShopService shopService;
  final ExpeditionService expeditionService;

  /// Creates the full dependency graph. Pass [failureRate] and [random]
  /// during tests or defense demos to force deterministic server behavior.
  static Future<AppDependencies> create({
    StorageService? storageService,
    double failureRate = 0.1,
    Random? random,
  }) async {
    final storage = storageService ?? await StorageService.create();
    final shop = ShopService(failureRate: failureRate, random: random);
    final expedition = ExpeditionService(
      failureRate: failureRate,
      random: random,
    );

    // Module A, B, and C singleton repositories, use-cases, and ViewModels
    // plug in here once their branches merge into main.
    return AppDependencies._(
      storageService: storage,
      shopService: shop,
      expeditionService: expedition,
    );
  }
}
