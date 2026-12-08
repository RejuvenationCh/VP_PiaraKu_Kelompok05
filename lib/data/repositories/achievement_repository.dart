import 'package:flutter/foundation.dart';

import '../../domain/models/achievement.dart';
import '../services/storage_service.dart';

abstract class AchievementRepository implements Listenable {
  List<Achievement> get achievements;

  bool isUnlocked(AchievementId id);

  Future<Achievement?> unlock(AchievementId id, int hour);
}

class AchievementRepositoryImpl extends ChangeNotifier
    implements AchievementRepository {
  AchievementRepositoryImpl(this._storage) {
    _restore();
  }

  final StorageService _storage;

  List<Achievement> _achievements = List.of(AchievementCatalog.defaults);

  @override
  List<Achievement> get achievements => List.unmodifiable(_achievements);

  @override
  bool isUnlocked(AchievementId id) =>
      _achievements.any((a) => a.id == id && a.isUnlocked);

  void _restore() {
    final saved = _storage.getJsonList(StorageKeys.achievements);
    if (saved == null) return;

    final unlockedById = <String, int>{};
    for (final entry in saved) {
      final id = entry['id'];
      final hour = entry['unlockedHour'];
      if (id is String && hour is int) {
        unlockedById[id] = hour;
      }
    }

    _achievements = [
      for (final achievement in AchievementCatalog.defaults)
        if (unlockedById.containsKey(achievement.id.name))
          achievement.copyWith(unlockedHour: unlockedById[achievement.id.name])
        else
          achievement,
    ];
  }

  @override
  Future<Achievement?> unlock(AchievementId id, int hour) async {
    final index = _achievements.indexWhere((a) => a.id == id);
    if (index == -1 || _achievements[index].isUnlocked) {
      return null;
    }

    final unlocked = _achievements[index].copyWith(unlockedHour: hour);
    _achievements = [
      for (var i = 0; i < _achievements.length; i++)
        if (i == index) unlocked else _achievements[i],
    ];

    await _storage.setJsonList(
      StorageKeys.achievements,
      _achievements.map((a) => a.toJson()).toList(),
    );
    notifyListeners();
    return unlocked;
  }
}