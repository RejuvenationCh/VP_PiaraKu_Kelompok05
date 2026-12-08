import 'package:flutter/foundation.dart';

import '../../data/repositories/game_clock_repository.dart';
import '../../data/repositories/wallet_repository.dart';
import '../../domain/models/coin_transaction.dart';

class WalletViewModel extends ChangeNotifier {
  WalletViewModel({
    required WalletRepository wallet,
    required GameClockRepository clock,
  })  : _wallet = wallet,
        _clock = clock {
    _wallet.addListener(notifyListeners);
    _clock.addListener(notifyListeners);
  }

  final WalletRepository _wallet;
  final GameClockRepository _clock;

  int get balance => _wallet.balance;
  int get hour => _clock.currentHour;

  /// Maksimal 20 transaksi, terbaru di atas (FR-TKO-05).
  List<CoinTransaction> get recent => _wallet.transactions.reversed
      .take(20)
      .toList(growable: false);

  @override
  void dispose() {
    _wallet.removeListener(notifyListeners);
    _clock.removeListener(notifyListeners);
    super.dispose();
  }
}
