import 'package:flutter_test/flutter_test.dart';
import 'package:vp_afl3_group5/domain/models/game_failure.dart';
import 'package:vp_afl3_group5/domain/models/item.dart';
import 'package:vp_afl3_group5/domain/use_cases/buy_item_use_case.dart';

import 'fakes.dart';

void main() {
  group('BuyItemUseCase', () {
    test('TC-11: buy Biskuit x3 deducts 30 coins in one transaction', () async {
      final shop = FakeShop();
      final wallet = FakeWallet(100);
      final inventory = FakeInventory({'biskuit': 2});
      final clock = FakeClock();
      final useCase = BuyItemUseCase(
        shop: shop,
        wallet: wallet,
        inventory: inventory,
        clock: clock,
      );

      await useCase(ItemCatalog.biskuit, 3);

      expect(wallet.balance, 70);
      expect(inventory.countOf('biskuit'), 5);
      expect(wallet.transactions, hasLength(1));
      expect(wallet.transactions.single.amount, -30);
      expect(wallet.transactions.single.description, 'Beli Biskuit ×3');
    });

    test('TC-12: rejects bag full without contacting server', () async {
      final shop = FakeShop();
      final wallet = FakeWallet(100);
      final inventory = FakeInventory({'biskuit': 9});
      final useCase = BuyItemUseCase(
        shop: shop,
        wallet: wallet,
        inventory: inventory,
        clock: FakeClock(),
      );

      await expectLater(
        useCase(ItemCatalog.biskuit, 2),
        throwsA(GameFailure.bagFull),
      );
      expect(shop.purchaseCalls, 0);
      expect(wallet.balance, 100);
    });

    test('TC-13: server failure leaves coins and inventory unchanged', () async {
      final shop = FakeShop()..fail = true;
      final wallet = FakeWallet(100);
      final inventory = FakeInventory({'biskuit': 2});
      final useCase = BuyItemUseCase(
        shop: shop,
        wallet: wallet,
        inventory: inventory,
        clock: FakeClock(),
      );

      await expectLater(
        useCase(ItemCatalog.ikan, 1),
        throwsA(GameFailure.shopBusy),
      );
      expect(wallet.balance, 100);
      expect(inventory.countOf('ikan'), 0);
      expect(wallet.transactions, isEmpty);
    });

    test('TC-14: rejects buying Bola x2 or second Bola', () async {
      final shop = FakeShop();
      final wallet = FakeWallet(100);
      final inventory = FakeInventory();
      final useCase = BuyItemUseCase(
        shop: shop,
        wallet: wallet,
        inventory: inventory,
        clock: FakeClock(),
      );

      await expectLater(
        useCase(ItemCatalog.bola, 2),
        throwsA(GameFailure.ballLimit),
      );
      await useCase(ItemCatalog.bola, 1);
      await expectLater(
        useCase(ItemCatalog.bola, 1),
        throwsA(GameFailure.ballLimit),
      );
      expect(shop.purchaseCalls, 1);
    });
  });
}
