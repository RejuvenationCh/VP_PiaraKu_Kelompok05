import 'package:flutter/foundation.dart';

import '../../domain/models/coin_transaction.dart';

/// Kontrak antar modul: dipakai A, B, dan C.
abstract class WalletRepository implements Listenable {
  /// 100 + jumlah semua transaksi (FR-TKO-06).
  int get balance;

  /// Urut dari yang paling lama.
  List<CoinTransaction> get transactions;

  /// Satu-satunya cara mengubah koin. Melempar GameFailure.notEnoughCoins
  /// bila saldo akan negatif (FR-TKO-07).
  Future<void> addTransaction({
    required int hour,
    required int amount,
    required String description,
  });
}
