import 'package:flutter/foundation.dart';

import '../../domain/rules/game_rules.dart';
import '../repositories/GameClockRepository.dart' as module_c;
import '../repositories/game_clock_repository.dart' as module_b;
import '../services/storage_service.dart';

/// Pemilik tunggal waktu simulasi (NFR-ARS-07). Hour 0 = awal permainan.
abstract class GameClockRepository implements Listenable {
  int get hour;
  int get day;

  /// Memajukan jam sebanyak 1 dan mengembalikan jam yang baru.
  Future<int> advanceOneHour();
}

class GameClockRepositoryImpl extends ChangeNotifier
    implements
        GameClockRepository,
        module_b.GameClockRepository,
        module_c.GameClockRepository {
  GameClockRepositoryImpl(this._storage) {
    _hour = _storage.getInt(StorageKeys.clockHour) ?? GameRules.initialHour;
  }

  final StorageService _storage;
  int _hour = 0;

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