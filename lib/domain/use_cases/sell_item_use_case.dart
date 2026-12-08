import '../../data/repositories/game_clock_repository.dart';
import '../../data/repositories/inventory_repository.dart';
import '../../data/repositories/wallet_repository.dart';
import '../models/item.dart';
import '../rules/game_rules.dart';

/// Jual satu item dari tas dengan harga 50% dari harga beli.
class SellItemUseCase {
  SellItemUseCase({
    required WalletRepository wallet,
    required InventoryRepository inventory,
    required GameClockRepository clock,
  })  : _wallet = wallet,
        _inventory = inventory,
        _clock = clock;

  final WalletRepository _wallet;
  final InventoryRepository _inventory;
  final GameClockRepository _clock;

  Future<void> call(String itemId) async {
    if (_inventory.countOf(itemId) <= 0) return;

    final item = ItemCatalog.byId(itemId);
    await _inventory.remove(itemId);
    await _wallet.addTransaction(
      hour: _clock.currentHour,
      amount: GameRules.sellPrice(item.price),
      description: 'Jual ${item.name}',
    );
  }
}