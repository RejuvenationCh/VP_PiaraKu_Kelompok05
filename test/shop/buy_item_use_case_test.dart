import 'package:flutter_test/flutter_test.dart';
import 'package:vp_afl3_group5/domain/models/game_failure.dart';
import 'package:vp_afl3_group5/domain/models/item.dart';
import 'package:vp_afl3_group5/domain/use_cases/buy_item_use_case.dart';

import 'fakes.dart';

void main() {
  late FakeShop shop;
  late FakeWallet wallet;
  late FakeInventory inventory;
  late FakeClock clock;

  BuyItemUseCase build({int coins = 100, Map<String, int>? bag}) {
    shop = FakeShop();
    wallet = FakeWallet(coins);
    inventory = FakeInventory(bag ?? {'biskuit': 2});
    clock = FakeClock();
    return BuyItemUseCase(
        shop: shop, wallet: wallet, inventory: inventory, clock: clock);
  }

  test('TC-11: beli Biskuit x3 jadi satu transaksi', () async {
    final buy = build();

    await buy(ItemCatalog.biskuit, 3);

    expect(wallet.balance, 70);
    expect(inventory.countOf('biskuit'), 5);
    expect(wallet.transactions.single.amount, -30);
    expect(wallet.transactions.single.description, 'Beli Biskuit ×3');
  });

  test('TC-12: tas penuh ditolak tanpa menghubungi server', () async {
    final buy = build(bag: {'biskuit': 9});

    await expectLater(
        buy(ItemCatalog.biskuit, 2), throwsA(GameFailure.bagFull));

    expect(shop.purchaseCalls, 0);
    expect(wallet.balance, 100);
  });

  test('TC-13: server gagal, tidak ada yang berubah', () async {
    final buy = build();
    shop.fail = true;

    await expectLater(buy(ItemCatalog.ikan, 1), throwsA(GameFailure.shopBusy));

    expect(wallet.transactions, isEmpty);
    expect(inventory.items, {'biskuit': 2});
  });

  test('TC-14: Bola maksimal 1', () async {
    final buy = build(bag: {'bola': 1});
    await expectLater(
        buy(ItemCatalog.bola, 1), throwsA(GameFailure.ballLimit));

    final buyTwo = build(bag: {});
    await expectLater(
        buyTwo(ItemCatalog.bola, 2), throwsA(GameFailure.ballLimit));
  });

  test('TW-07: maksimal 2 Obat per hari, reset di hari berikutnya', () async {
    final buy = build(coins: 500);

    await buy(ItemCatalog.obat, 2);
    clock.hour = 23; // masih Hari 1
    await expectLater(
        buy(ItemCatalog.obat, 1), throwsA(GameFailure.medicineSoldOut));

    clock.hour = 24; // Hari 2
    await buy(ItemCatalog.obat, 1);
    expect(inventory.countOf('obat'), 3);
  });
}
