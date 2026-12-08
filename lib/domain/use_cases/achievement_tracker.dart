import 'package:flutter/foundation.dart';

import '../../data/repositories/achievement_repository.dart';
import '../../data/repositories/game_clock_repository.dart';
import '../models/achievement.dart';
import '../models/pet.dart';
import '../repositories/wallet_repository.dart';

class AchievementTracker extends ChangeNotifier {
  AchievementTracker({
    required AchievementRepository achievementRepository,
    required WalletRepository walletRepository,
    required GameClockRepository clockRepository,
  })  : _achievementRepository = achievementRepository,
        _walletRepository = walletRepository,
        _clockRepository = clockRepository {
    _walletRepository.addListener(_onWalletChanged);
  }

  final AchievementRepository _achievementRepository;
  final WalletRepository _walletRepository;
  final GameClockRepository _clockRepository;

  final List<Achievement> _bannerQueue = [];
  final Set<AchievementId> _inFlightUnlocks = {};

  Achievement? get currentBanner =>
      _bannerQueue.isEmpty ? null : _bannerQueue.first;

  void dismissBanner() {
    if (_bannerQueue.isEmpty) return;
    _bannerQueue.removeAt(0);
    notifyListeners();
  }

  void _onWalletChanged() {
    evaluateBalance();
  }

  Future<void> evaluateBalance() async {
    if (_walletRepository.balance >= AchievementRules.juraganBalance) {
      await _unlock(AchievementId.juragan);
    }
  }

  Future<void> onFeedSuccess({
    required bool wasSick,
    required bool isNowSick,
    List<Pet>? pets,
  }) async {
    await _unlock(AchievementId.sahabatPertama);
    if (wasSick && !isNowSick) {
      await _unlock(AchievementId.dokterHewan);
    }
    if (pets != null) {
      await onPetsUpdated(pets);
    }
  }

  Future<void> onPetsUpdated(List<Pet> pets) async {
    if (pets.length >= AchievementRules.keluargaBesarPets) {
      await _unlock(AchievementId.keluargaBesar);
    }
    if (pets.any((pet) => pet.stage == PetStage.adult)) {
      await _unlock(AchievementId.tumbuhDewasa);
    }
  }

  Future<void> onExpeditionRewardClaimed(int totalClaimedCount) async {
    if (totalClaimedCount >= AchievementRules.penjelajahClaims) {
      await _unlock(AchievementId.penjelajah);
    }
  }

  Future<void> _unlock(AchievementId id) async {
    if (_achievementRepository.isUnlocked(id) ||
        _inFlightUnlocks.contains(id)) {
      return;
    }
    _inFlightUnlocks.add(id);
    try {
      final unlocked =
          await _achievementRepository.unlock(id, _clockRepository.hour);
      if (unlocked == null) return;
      _bannerQueue.add(unlocked);
      notifyListeners();
      await _walletRepository.addCoins(
        amount: unlocked.rewardCoins,
        hour: _clockRepository.hour,
        description: 'Pencapaian: ${unlocked.name}',
      );
    } finally {
      _inFlightUnlocks.remove(id);
    }
  }

  @override
  void dispose() {
    _walletRepository.removeListener(_onWalletChanged);
    super.dispose();
  }
}