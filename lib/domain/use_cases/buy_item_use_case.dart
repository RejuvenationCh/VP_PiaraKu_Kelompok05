import '../../data/repositories/game_clock_repository.dart';
import '../../data/repositories/inventory_repository.dart';
import '../../data/repositories/shop_repository.dart';
import '../../data/repositories/wallet_repository.dart';
import '../models/game_failure.dart';
import '../models/item.dart';
import '../rules/game_rules.dart';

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

  static const int maxBalls = 5;

  final ShopRepository _shop;
  final WalletRepository _wallet;
  final InventoryRepository _inventory;
  final GameClockRepository _clock;

  Future<void> call(Item item, int quantity) async {
    final hour = _clock.currentHour;
    final day = GameRules.dayOf(hour);
    final total = item.price * quantity;

    // Validasi lokal, sebelum menghubungi server.
    if (quantity < 1 || quantity > GameRules.maxInventoryCapacity) {
      throw GameFailure.invalidQuantity;
    }
    if (item.id == ItemCatalog.bola.id &&
        _inventory.countOf(item.id) + quantity > maxBalls) {
      throw GameFailure.ballLimit;
    }
    if (_inventory.totalCount + quantity > GameRules.maxInventoryCapacity) {
      throw GameFailure.bagFull;
    }
    if (item.id == ItemCatalog.obat.id &&
        _inventory.purchasedOn(day, item.id) + quantity > 3) {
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