import 'package:vp_afl3_group5/data/repositories/game_clock_repository.dart';
import 'package:vp_afl3_group5/data/repositories/inventory_repository.dart';
import 'package:vp_afl3_group5/data/repositories/shop_repository.dart';
import 'package:vp_afl3_group5/domain/repositories/wallet_repository.dart';
import 'package:vp_afl3_group5/domain/models/game_failure.dart';
import 'package:vp_afl3_group5/domain/models/item.dart';
import 'package:vp_afl3_group5/domain/rules/game_rules.dart'; // berisi GameRules & ShopRules

/// Beli item: validasi dulu, baru hubungi server, lalu ubah dompet dan tas.
class BuyItemUseCase {
  BuyItemUseCase({
    required ShopRepository shop,
    required WalletRepository wallet,
    required InventoryRepository inventory,
    required GameClockRepository clock,
  })  : _shop = shop,
        _wallet = wallet,
        _inventory = inventory,
        _clock = clock;

  final ShopRepository _shop;
  final WalletRepository _wallet;
  final InventoryRepository _inventory;
  final GameClockRepository _clock;

  Future<void> call(Item item, int quantity) async {
    final hour = _clock.currentHour;
    final day = GameRules.dayOf(hour);
    final total = item.price * quantity;

    // Validasi lokal, sebelum menghubungi server.
    if (_inventory.totalCount + quantity > ShopRules.bagCapacity) {
      throw GameFailure.bagFull;
    }
    if (item.id == 'bola' &&
        _inventory.countOf('bola') + quantity > ShopRules.maxBall) {
      throw GameFailure.ballLimit;
    }
    if (item.id == 'obat' &&
        _inventory.purchasedOn(day, 'obat') + quantity >
            ShopRules.medicinePerDay) {
      throw GameFailure.medicineSoldOut;
    }
    if (_wallet.balance < total) {
      throw GameFailure.notEnoughCoins;
    }

    // Kalau server gagal, exception keluar di sini dan tidak ada yang berubah.
    await _shop.purchase(item.id, quantity);

    await _wallet.addTransaction(
      hour: hour,
      amount: -total,
      description: 'Beli ${item.name} ×$quantity',
    );
    await _inventory.add(item.id, quantity);
    await _inventory.recordPurchase(day, item.id, quantity);
  }
}