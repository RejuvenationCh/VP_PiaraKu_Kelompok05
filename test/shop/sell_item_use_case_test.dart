import 'package:vp_afl3_group5/data/repositories/game_clock_repository.dart';
import 'package:vp_afl3_group5/data/repositories/inventory_repository.dart';
import 'package:vp_afl3_group5/domain/repositories/wallet_repository.dart';
import 'package:vp_afl3_group5/domain/models/item.dart'; // berisi ItemCatalog
import 'package:vp_afl3_group5/domain/rules/game_rules.dart';

/// Jual satu item dari tas dengan harga GameRules.sellPercent dari harga beli.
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
      amount: GameRules.sellPrice(item.price),
      hour: _clock.currentHour,
      description: 'Jual ${item.name}',
    );
  }
}