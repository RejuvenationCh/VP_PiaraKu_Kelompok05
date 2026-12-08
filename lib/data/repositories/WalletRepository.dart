import 'package:flutter/foundation.dart';
import 'package:vp_afl3_group5/domain/models/coin_transaction.dart';

/// Kontrak repository. `implements Listenable` supaya Provider
/// bisa rebuild UI walaupun tipe static-nya adalah interface ini.
abstract class WalletRepository implements Listenable {
  List<CoinTransaction> get transactions;
  int get balance;

  /// Throw [GameFailure.notEnoughCoins] kalau saldo nda cukup.
  Future<void> addTransaction({
    required int hour,
    required int amount,
    required String description,
  });
}