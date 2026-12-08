import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vp_afl3_group5/data/repositories/shop_repository_impl.dart';
import 'package:vp_afl3_group5/data/services/shop_service.dart';
import 'package:vp_afl3_group5/domain/models/game_failure.dart';

void main() {
  test('NFR-TST-02: error service diubah jadi GameFailure', () async {
    final repository = ShopRepositoryImpl(
        shopService: ShopService(failureRate: 1, random: Random(42)));

    await expectLater(
        repository.fetchCatalog(), throwsA(GameFailure.shopUnavailable));
    await expectLater(
        repository.purchase('ikan', 1), throwsA(GameFailure.shopBusy));
  });
}