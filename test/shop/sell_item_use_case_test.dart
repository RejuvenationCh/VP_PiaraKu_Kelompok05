import 'package:flutter_test/flutter_test.dart';
import 'package:vp_afl3_group5/domain/use_cases/sell_item_use_case.dart';

import 'fakes.dart';

void main() {
  test('TC-15: sells Ikan Bakar (+12) and Biskuit (+5) offline', () async {
    final wallet = FakeWallet(100);
    final inventory = FakeInventory({'ikan': 1, 'biskuit': 1});
    final clock = FakeClock()..hour = 4;
    final useCase = SellItemUseCase(
      wallet: wallet,
      inventory: inventory,
      clock: clock,
    );

    await useCase('ikan');
    await useCase('biskuit');

    expect(wallet.balance, 117);
    expect(inventory.totalCount, 0);
    expect(wallet.transactions, hasLength(2));
    expect(wallet.transactions[0].amount, 12);
    expect(wallet.transactions[0].description, 'Jual Ikan Bakar');
    expect(wallet.transactions[1].amount, 5);
    expect(wallet.transactions[1].description, 'Jual Biskuit');
  });
}
