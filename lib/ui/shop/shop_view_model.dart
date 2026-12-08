import 'package:flutter/foundation.dart';

import '../../data/repositories/game_clock_repository.dart';
import '../../data/repositories/inventory_repository.dart';
import '../../data/repositories/shop_repository.dart';
import '../../data/repositories/wallet_repository.dart';
import '../../domain/models/game_failure.dart';
import '../../domain/models/item.dart';
/// Shop-related limits and pricing rules.
/// Kept with the view model so the UI remains usable even when the
/// shared rules module is unavailable.
abstract final class ShopRules {
  static const int bagCapacity = 20;
  static const int minQuantity = 1;
  static const int maxQuantity = 5;

  static int sellPrice(int buyPrice) => (buyPrice / 2).floor();
}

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
    required dynamic buyItem,
    required dynamic sellItem,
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
  final dynamic _buyItem;
  final dynamic _sellItem;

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
  int get bagCapacity => ShopRules.bagCapacity;
  List<int> get quantityOptions => [
        for (var q = ShopRules.minQuantity; q <= ShopRules.maxQuantity; q++) q
      ];

  List<InventoryEntry> get inventory => [
        for (final entry in _inventory.items.entries)
          InventoryEntry(
            ItemCatalog.byId(entry.key),
            entry.value,
            ShopRules.sellPrice(ItemCatalog.byId(entry.key).price),
          ),
      ];

  int quantityOf(String itemId) =>
      _quantities[itemId] ?? ShopRules.minQuantity;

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
