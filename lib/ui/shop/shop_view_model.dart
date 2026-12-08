import 'package:flutter/foundation.dart';

import '../../data/repositories/game_clock_repository.dart';
import '../../data/repositories/inventory_repository.dart';
import '../../data/repositories/shop_repository.dart';
import '../../data/repositories/wallet_repository.dart';
import '../../domain/models/game_failure.dart';
import '../../domain/models/item.dart';
import '../../domain/rules/game_rules.dart';
import '../../domain/use_cases/buy_item_use_case.dart';
import '../../domain/use_cases/sell_item_use_case.dart';

/// Satu baris tas yang siap ditampilkan.
class InventoryEntry {
  const InventoryEntry(this.item, this.count, this.sellPrice);

  final Item item;
  final int count;
  final int sellPrice;
}

class ShopViewModel extends ChangeNotifier {
  ShopViewModel({
    required ShopRepository shop,
    required WalletRepository wallet,
    required InventoryRepository inventory,
    required GameClockRepository clock,
    required BuyItemUseCase buyItem,
    required SellItemUseCase sellItem,
  })  : _shop = shop,
        _wallet = wallet,
        _inventory = inventory,
        _clock = clock,
        _buyItem = buyItem,
        _sellItem = sellItem {
    _wallet.addListener(_notify);
    _inventory.addListener(_notify);
    _clock.addListener(_notify);
  }

  final ShopRepository _shop;
  final WalletRepository _wallet;
  final InventoryRepository _inventory;
  final GameClockRepository _clock;
  final BuyItemUseCase _buyItem;
  final SellItemUseCase _sellItem;

  List<Item> _catalog = const [];
  final Map<String, int> _quantities = {};
  bool _isLoading = false;
  bool _hasRequested = false;
  String? _buyingId;
  String? _loadError;
  String? _actionMessage;
  bool _disposed = false;

  List<Item> get catalog => _catalog;
  bool get isLoading => _isLoading;
  bool get isBuying => _buyingId != null;
  String? get buyingId => _buyingId;
  String? get loadError => _loadError;
  String? get actionMessage => _actionMessage;
  int get coins => _wallet.balance;
  int get hour => _clock.currentHour;
  int get bagCount => _inventory.totalCount;
  int get bagCapacity => GameRules.maxInventoryCapacity;
  List<int> get quantityOptions => [
      for (var q = 1; q <= GameRules.maxInventoryCapacity; q++) q
      ];

  List<InventoryEntry> get inventory => [
        for (final entry in _inventory.items.entries)
          InventoryEntry(
            ItemCatalog.byId(entry.key),
            entry.value,
            GameRules.sellPrice(ItemCatalog.byId(entry.key).price),
          ),
      ];

  int quantityOf(String itemId) =>
      _quantities[itemId] ?? 1;

  void setQuantity(String itemId, int quantity) {
    _quantities[itemId] = quantity;
    _notify();
  }

  /// Dipanggil saat layar Toko pertama kali dibuka (FR-TKO-01).
  Future<void> loadCatalogIfNeeded() async {
    if (!_hasRequested) await loadCatalog();
  }

  /// Dipakai juga oleh tombol Coba lagi.
  Future<void> loadCatalog() async {
    if (_isLoading) return;
    _hasRequested = true;
    _isLoading = true;
    _loadError = null;
    _notify();
    try {
      _catalog = await _shop.fetchCatalog();
    } on GameFailure catch (failure) {
      _loadError = failure.message;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<void> buy(Item item) async {
    // FR-TKO-08: penjaga dipasang SEBELUM await pertama.
    if (isBuying) return;
    _buyingId = item.id;
    _notify();
    try {
      await _buyItem(item, quantityOf(item.id));
    } on GameFailure catch (failure) {
      _actionMessage = failure.message;
    } finally {
      _buyingId = null;
      _notify();
    }
  }

  Future<void> sell(String itemId) async {
    try {
      await _sellItem(itemId);
    } on GameFailure catch (failure) {
      _actionMessage = failure.message;
      _notify();
    }
  }

  /// Pesan hanya ditampilkan sekali.
  void clearActionMessage() => _actionMessage = null;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _wallet.removeListener(_notify);
    _inventory.removeListener(_notify);
    _clock.removeListener(_notify);
    super.dispose();
  }
}