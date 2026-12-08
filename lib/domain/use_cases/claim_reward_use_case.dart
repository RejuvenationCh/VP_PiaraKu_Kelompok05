import '../../data/repositories/expedition_repository.dart';
import '../../data/repositories/game_clock_repository.dart';
import '../../data/repositories/inventory_repository.dart';
import '../models/expedition.dart';
import '../models/item.dart';
import '../repositories/wallet_repository.dart';
import '../rules/game_rules.dart';
import 'achievement_tracker.dart';

class ClaimRewardOutcome {
  const ClaimRewardOutcome._({
    this.reward,
    this.errorMessage,
    this.convertedFullBag = false,
  });

  const ClaimRewardOutcome.success(
    ExpeditionRewardResult reward, {
    bool convertedFullBag = false,
  }) : this._(reward: reward, convertedFullBag: convertedFullBag);

  const ClaimRewardOutcome.failure(String message)
      : this._(errorMessage: message);

  final ExpeditionRewardResult? reward;
  final String? errorMessage;
  final bool convertedFullBag;

  bool get isSuccess => reward != null;
}

class ClaimRewardUseCase {
  ClaimRewardUseCase({
    required ExpeditionRepository expeditionRepository,
    required WalletRepository walletRepository,
    required InventoryRepository inventoryRepository,
    required GameClockRepository clockRepository,
    required AchievementTracker achievementTracker,
  })  : _expeditionRepository = expeditionRepository,
        _walletRepository = walletRepository,
        _inventoryRepository = inventoryRepository,
        _clockRepository = clockRepository,
        _achievementTracker = achievementTracker;

  final ExpeditionRepository _expeditionRepository;
  final WalletRepository _walletRepository;
  final InventoryRepository _inventoryRepository;
  final GameClockRepository _clockRepository;
  final AchievementTracker _achievementTracker;

  final Set<String> _claimingIds = {};

  bool isClaiming(String rewardId) => _claimingIds.contains(rewardId);

  Future<ClaimRewardOutcome?> call(PendingReward reward) async {
    final stillPending = _expeditionRepository.pendingRewards.any(
      (r) => r.id == reward.id,
    );
    if (!stillPending || _claimingIds.contains(reward.id)) {
      return null;
    }

    _claimingIds.add(reward.id);
    try {
      final ExpeditionRewardResult result;
      try {
        result = await _expeditionRepository
            .requestRewardFromServer(reward.destinationId);
      } on Exception {
        return const ClaimRewardOutcome.failure(
          'Gagal mengambil hadiah, coba lagi',
        );
      }

      final hour = _clockRepository.hour;
      await _walletRepository.addCoins(
        amount: result.coins,
        hour: hour,
        description: 'Hadiah ekspedisi ${reward.destinationName}',
      );

      var convertedFullBag = false;
      final itemId = result.itemId;
      if (itemId != null) {
        if (_inventoryRepository.totalCount < GameRules.maxInventoryCapacity) {
          await _inventoryRepository.add(itemId, 1);
        } else {
          convertedFullBag = true;
          final item = ItemCatalog.byId(itemId);
          await _walletRepository.addCoins(
            amount: GameRules.sellPrice(item.price),
            hour: hour,
            description: 'Hadiah (tas penuh)',
          );
        }
      }

      await _expeditionRepository.markRewardClaimed(reward.id);
      await _achievementTracker.onExpeditionRewardClaimed(
        _expeditionRepository.claimedExpeditionCount,
      );

      return ClaimRewardOutcome.success(
        result,
        convertedFullBag: convertedFullBag,
      );
    } finally {
      _claimingIds.remove(reward.id);
    }
  }
}