import 'package:flutter/foundation.dart';

import '../../domain/models/game_failure.dart';
import '../../domain/rules/game_rules.dart';
import '../services/storage_service.dart';
import 'inventory_repository.dart';

/// Single owner of player inventory and daily purchase counts
/// (NFR-ARS-07, FR-TKO-02, NFR-DAT-01).
class InventoryRepositoryImpl extends ChangeNotifier
    implements InventoryRepository {
  InventoryRepositoryImpl(this._storage) {
    _restore();
  }

  final StorageService _storage;
  final Map<String, int> _items = {'biskuit': 2};
  final Map<String, int> _purchaseLog = {};

  @override
  Map<String, int> get items => Map.unmodifiable(_items);

  @override
  int get totalCount => _items.values.fold(0, (sum, count) => sum + count);

  @override
  int countOf(String itemId) => _items[itemId] ?? 0;

  void _restore() {
    final savedItems = _storage.getJsonMap(StorageKeys.inventory);
    if (savedItems != null) {
      _items.clear();
      savedItems.forEach((key, value) {
        if (value is int && value > 0) _items[key] = value;
      });
    }

    final savedLog = _storage.getJsonMap(StorageKeys.purchaseLog);
    if (savedLog != null) {
      _purchaseLog.clear();
      savedLog.forEach((key, value) {
        if (value is int && value > 0) _purchaseLog[key] = value;
      });
    }
  }

  Future<void> _persistItems() =>
      _storage.setJsonMap(StorageKeys.inventory, _items);

  Future<void> _persistLog() =>
      _storage.setJsonMap(StorageKeys.purchaseLog, _purchaseLog);

  @override
  Future<void> add(String itemId, [int quantity = 1]) async {
    if (totalCount + quantity > GameRules.maxInventoryCapacity) {
      throw GameFailure.bagFull;
    }
    _items[itemId] = countOf(itemId) + quantity;
    await _persistItems();
    notifyListeners();
  }

  @override
  Future<void> remove(String itemId) async {
    final current = countOf(itemId);
    if (current <= 0) {
      throw GameFailure.outOfStock;
    }
    if (current == 1) {
      _items.remove(itemId);
    } else {
      _items[itemId] = current - 1;
    }
    await _persistItems();
    notifyListeners();
  }

  @override
  int purchasedOn(int day, String itemId) => _purchaseLog['$day:$itemId'] ?? 0;

  @override
  Future<void> recordPurchase(int day, String itemId, int quantity) async {
    final key = '$day:$itemId';
    _purchaseLog[key] = (_purchaseLog[key] ?? 0) + quantity;
    await _persistLog();
  }
}
