import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:vp_afl3_group5/data/repositories/game_clock_repository.dart';
import 'package:vp_afl3_group5/data/repositories/inventory_repository.dart';
import 'package:vp_afl3_group5/data/repositories/shop_repository.dart';
import 'package:vp_afl3_group5/domain/repositories/wallet_repository.dart';
import 'package:vp_afl3_group5/domain/models/coin_transaction.dart';
import 'package:vp_afl3_group5/domain/models/game_failure.dart';
import 'package:vp_afl3_group5/domain/models/item.dart';

class FakeClock extends ChangeNotifier implements GameClockRepository {
  @override
  int hour = 0;

  @override
  int advance() => ++hour;
}

class FakeWallet extends ChangeNotifier implements WalletRepository {
  FakeWallet([this.startBalance = 100]);

  final int startBalance;

  @override
  final List<CoinTransaction> transactions = [];

  @override
  int get balance =>
      transactions.fold(startBalance, (total, t) => total + t.amount);

  @override
  Future<void> addCoins({
    required int amount,
    required int hour,
    required String description,
  }) =>
      addTransaction(hour: hour, amount: amount, description: description);

  @override
  Future<void> addTransaction({
    required int hour,
    required int amount,
    required String description,
  }) async {
    if (balance + amount < 0) throw GameFailure.notEnoughCoins;
    transactions.add(CoinTransaction(
        hour: hour, amount: amount, description: description));
    notifyListeners();
  }
}

class FakeInventory extends ChangeNotifier implements InventoryRepository {
  FakeInventory([Map<String, int>? start])
      : items = {...?start};

  @override
  final Map<String, int> items;
  final Map<String, int> _purchases = {};

  @override
  int get totalCount => items.values.fold(0, (total, n) => total + n);

  @override
  int countOf(String itemId) => items[itemId] ?? 0;

  @override
  Future<void> add(String itemId, [int quantity = 1]) async {
    items[itemId] = countOf(itemId) + quantity;
    notifyListeners();
  }

  @override
  Future<void> remove(String itemId) async {
    items[itemId] = countOf(itemId) - 1;
    notifyListeners();
  }

  @override
  int purchasedOn(int day, String itemId) => _purchases['$day:$itemId'] ?? 0;

  @override
  Future<void> recordPurchase(int day, String itemId, int quantity) async {
    _purchases['$day:$itemId'] = purchasedOn(day, itemId) + quantity;
  }
}

class FakeShop implements ShopRepository {
  int purchaseCalls = 0;
  bool fail = false;

  /// Isi dengan Completer untuk meniru server yang lambat.
  Completer<void>? gate;

  @override
  Future<List<Item>> fetchCatalog() async => ItemCatalog.all;

  @override
  Future<void> purchase(String itemId, int quantity) async {
    purchaseCalls++;
    await gate?.future;
    if (fail) throw GameFailure.shopBusy;
  }
}
