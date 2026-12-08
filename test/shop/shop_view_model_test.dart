import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:vp_afl3_group5/domain/models/item.dart';
import 'package:vp_afl3_group5/domain/use_cases/buy_item_use_case.dart';
import 'package:vp_afl3_group5/domain/use_cases/sell_item_use_case.dart';
import 'package:vp_afl3_group5/ui/shop/shop_view_model.dart';

import 'fakes.dart';

void main() {
  test('TC-26: tap Beli 3x hanya satu pembelian', () async {
    final shop = FakeShop()..gate = Completer<void>();
    final wallet = FakeWallet();
    final inventory = FakeInventory();
    final clock = FakeClock();
    final viewModel = ShopViewModel(
      shop: shop,
      wallet: wallet,
      inventory: inventory,
      clock: clock,
      buyItem: BuyItemUseCase(
        shop: shop,
        wallet: wallet,
        inventory: inventory,
        clock: clock,
      ),
      sellItem: SellItemUseCase(
        wallet: wallet,
        inventory: inventory,
        clock: clock,
      ),
    );

    final taps = [
      viewModel.buy(ItemCatalog.biskuit),
      viewModel.buy(ItemCatalog.biskuit),
      viewModel.buy(ItemCatalog.biskuit),
    ];
    expect(viewModel.isBuying, isTrue);
    shop.gate!.complete();
    await Future.wait(taps);

    expect(shop.purchaseCalls, 1);
    expect(wallet.transactions.length, 1);
    expect(viewModel.isBuying, isFalse);
  });
}