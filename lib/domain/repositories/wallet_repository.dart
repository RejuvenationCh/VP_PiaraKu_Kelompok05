import 'package:flutter/foundation.dart';

abstract class WalletRepository implements Listenable {
  int get balance;

  /// Adds a positive coin amount and records one transaction with the given
  /// in-game hour and description.
  Future<void> addCoins({
    required int amount,
    required int hour,
    required String description,
  });
}
