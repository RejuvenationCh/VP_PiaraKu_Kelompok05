import 'package:flutter/foundation.dart';

import '../../domain/models/coin_transaction.dart';
import '../../domain/models/game_failure.dart';
import '../../domain/repositories/wallet_repository.dart' as module_c;
import '../../domain/rules/game_rules.dart';
import '../Repository/inter_module_contracts.dart' as module_a;
import '../services/storage_service.dart';
import 'wallet_repository.dart';

/// Single owner of coins and transaction history across Modules A, B, and C
/// (NFR-ARS-04, NFR-ARS-07, FR-TKO-05..07, NFR-DAT-01).
class WalletRepositoryImpl extends ChangeNotifier
    implements
        WalletRepository,
        module_c.WalletRepository,
        module_a.WalletRepository {
  WalletRepositoryImpl(this._storage) {
    _restore();
  }

  final StorageService _storage;
  List<CoinTransaction> _transactions = [];

  @override
  List<CoinTransaction> get transactions => List.unmodifiable(_transactions);

  @override
  int get balance => _transactions.fold(
    GameRules.initialCoins,
    (sum, tx) => sum + tx.amount,
  );

  void _restore() {
    final saved = _storage.getJsonList(StorageKeys.transactions);
    if (saved == null) return;
    _transactions = [
      for (final json in saved) CoinTransaction.fromJson(json),
    ];
  }

  Future<void> _persist() => _storage.setJsonList(
    StorageKeys.transactions,
    _transactions.map((tx) => tx.toJson()).toList(),
  );

  @override
  Future<void> addTransaction({
    required int hour,
    required int amount,
    required String description,
  }) async {
    if (balance + amount < 0) {
      throw GameFailure.notEnoughCoins;
    }
    _transactions = [
      ..._transactions,
      CoinTransaction(hour: hour, amount: amount, description: description),
    ];
    await _persist();
    notifyListeners();
  }

  @override
  Future<void> addCoins({
    required int amount,
    required int hour,
    required String description,
  }) => addTransaction(hour: hour, amount: amount, description: description);

  @override
  Future<bool> record({
    required int hour,
    required int amount,
    required String description,
  }) async {
    if (balance + amount < 0) return false;
    await addTransaction(hour: hour, amount: amount, description: description);
    return true;
  }
}
