import 'package:flutter_test/flutter_test.dart';
import 'package:vp_afl3_group5/domain/use_cases/sell_item_use_case.dart';

import 'fakes.dart';

void main() {
  test('TC-15: jual Ikan Bakar +12 lalu Biskuit +5', () async {
    final wallet = FakeWallet();
    final sell = SellItemUseCase(
      wallet: wallet,
      inventory: FakeInventory({'ikan': 1, 'biskuit': 1}),
      clock: FakeClock(),
    );

    await sell('ikan');
    await sell('biskuit');

    expect([for (final t in wallet.transactions) t.amount], [12, 5]);
    expect(wallet.transactions.first.description, 'Jual Ikan Bakar');
  });
}
