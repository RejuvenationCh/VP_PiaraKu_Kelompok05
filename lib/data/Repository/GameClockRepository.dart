import 'package:flutter/foundation.dart';

import '../../domain/rules/game_rules.dart';
import '../services/storage_service.dart';

/// Pemilik tunggal waktu simulasi (NFR-ARS-07). Hour 0 = awal permainan.
abstract class GameClockRepository implements Listenable {
  int get hour;
  int get day;

  /// Memajukan jam sebanyak 1 dan mengembalikan jam yang baru.
  Future<int> advanceOneHour();
}

class GameClockRepositoryImpl extends ChangeNotifier
    implements GameClockRepository {
  GameClockRepositoryImpl(this._storage) {
    _hour = _storage.getInt(_key) ?? 0;
  }

  static const String _key = 'clock.hour'; // NFR-DAT-01

  final StorageService _storage;
  int _hour = 0;

  @override
  int get hour => _hour;

  @override
  int get day => GameRules.dayOf(_hour);

  @override
  Future<int> advanceOneHour() async {
    _hour++;
    await _storage.setInt(_key, _hour);
    notifyListeners();
    return _hour;
  }
}