import 'package:flutter/foundation.dart';

import '../../domain/models/achievement.dart';

class AchievementViewModel extends ChangeNotifier {
  Map<Achievement, int> _unlockHours = const {};

  List<Achievement> get achievements => Achievement.values;

  int? unlockedAt(Achievement achievement) => _unlockHours[achievement];

  /// Displays the latest unlock history. Missing achievements are locked.
  void updateUnlockHours(Map<Achievement, int> unlockHours) {
    _unlockHours = Map.unmodifiable(unlockHours);
    notifyListeners();
  }
}
