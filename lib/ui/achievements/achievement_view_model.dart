import 'package:flutter/foundation.dart';

import '../../data/repositories/achievement_repository.dart';
import '../../domain/models/achievement.dart';
import '../../domain/use_cases/achievement_tracker.dart';

class AchievementViewModel extends ChangeNotifier {
  AchievementViewModel({
    required AchievementRepository achievementRepository,
    required AchievementTracker achievementTracker,
  })  : _achievementRepository = achievementRepository,
        _achievementTracker = achievementTracker {
    _achievementRepository.addListener(_notify);
    _achievementTracker.addListener(_notify);
  }

  final AchievementRepository _achievementRepository;
  final AchievementTracker _achievementTracker;

  bool _disposed = false;

  List<Achievement> get achievements => _achievementRepository.achievements;

  int get unlockedCount => achievements.where((a) => a.isUnlocked).length;

  int get totalCount => achievements.length;

  Achievement? get currentBanner => _achievementTracker.currentBanner;

  void dismissBanner() => _achievementTracker.dismissBanner();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _achievementRepository.removeListener(_notify);
    _achievementTracker.removeListener(_notify);
    super.dispose();
  }
}