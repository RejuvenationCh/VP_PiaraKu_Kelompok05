import 'package:flutter/foundation.dart';

import '../../domain/rules/game_rules.dart';
import '../services/storage_service.dart';

/// Single owner of simulated game time (NFR-ARS-07). Hour 0 = game start.
abstract class GameClockRepository implements Listenable {
  int get hour;
  int get currentHour;
  int get day;

  /// Advances the clock by 1 hour and returns the new hour.
  Future<int> advanceOneHour();
}

class GameClockRepositoryImpl extends ChangeNotifier
    implements GameClockRepository {
  GameClockRepositoryImpl(this._storage) {
    _hour = _storage.getInt(StorageKeys.clockHour) ?? GameRules.initialHour;
  }

  final StorageService _storage;
  int _hour = GameRules.initialHour;

  @override
  int get hour => _hour;

  @override
  int get currentHour => _hour;

  @override
  int get day => GameRules.dayOf(_hour);

  @override
  Future<int> advanceOneHour() async {
    _hour++;
    await _storage.setInt(StorageKeys.clockHour, _hour);
    notifyListeners();
    return _hour;
  }
}
