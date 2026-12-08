import 'package:flutter/foundation.dart';

import '../../domain/models/expedition.dart';
import '../services/expedition_service.dart';
import '../services/storage_service.dart';

abstract class ExpeditionRepository implements Listenable {
  List<ExpeditionDestination> get destinations;
  List<ActiveExpedition> get activeExpeditions;
  List<PendingReward> get pendingRewards;
  int get claimedExpeditionCount;

  bool isPetOnExpedition(String petId);
  ActiveExpedition? expeditionForPet(String petId);

  Future<List<ExpeditionDestination>> fetchDestinations();
  Future<void> addActiveExpedition(ActiveExpedition expedition);

  Future<List<ActiveExpedition>> completeExpiredExpeditions(int currentHour);

  Future<ExpeditionRewardResult> requestRewardFromServer(String destinationId);

  Future<void> markRewardClaimed(String rewardId);
}

class ExpeditionRepositoryImpl extends ChangeNotifier
    implements ExpeditionRepository {
  ExpeditionRepositoryImpl({
    required ExpeditionService service,
    required StorageService storage,
  })  : _service = service,
        _storage = storage {
    _restore();
  }

  final ExpeditionService _service;
  final StorageService _storage;

  List<ExpeditionDestination> _destinations = const [];
  List<ActiveExpedition> _activeExpeditions = [];
  List<PendingReward> _pendingRewards = [];
  int _claimedExpeditionCount = 0;
  int _rewardSequence = 0;

  @override
  List<ExpeditionDestination> get destinations =>
      List.unmodifiable(_destinations);

  @override
  List<ActiveExpedition> get activeExpeditions =>
      List.unmodifiable(_activeExpeditions);

  @override
  List<PendingReward> get pendingRewards => List.unmodifiable(_pendingRewards);

  @override
  int get claimedExpeditionCount => _claimedExpeditionCount;

  @override
  bool isPetOnExpedition(String petId) =>
      _activeExpeditions.any((e) => e.petId == petId);

  @override
  ActiveExpedition? expeditionForPet(String petId) {
    for (final e in _activeExpeditions) {
      if (e.petId == petId) return e;
    }
    return null;
  }

  void _restore() {
    final savedActive = _storage.getJsonList(StorageKeys.activeExpeditions);
    if (savedActive != null) {
      _activeExpeditions =
          savedActive.map(ActiveExpedition.fromJson).toList();
    }

    final savedRewards = _storage.getJsonList(StorageKeys.pendingRewards);
    if (savedRewards != null) {
      _pendingRewards = savedRewards.map(PendingReward.fromJson).toList();
    }

    _claimedExpeditionCount =
        _storage.getInt(StorageKeys.claimedExpeditionCount) ?? 0;
  }

  @override
  Future<List<ExpeditionDestination>> fetchDestinations() async {
    final raw = await _service.fetchDestinations();
    _destinations = raw.map(ExpeditionDestination.fromServiceMap).toList();
    notifyListeners();
    return destinations;
  }

  @override
  Future<void> addActiveExpedition(ActiveExpedition expedition) async {
    _activeExpeditions = [..._activeExpeditions, expedition];
    await _storage.setJsonList(
      StorageKeys.activeExpeditions,
      _activeExpeditions.map((e) => e.toJson()).toList(),
    );
    notifyListeners();
  }

  @override
  Future<List<ActiveExpedition>> completeExpiredExpeditions(
    int currentHour,
  ) async {
    final completed = <ActiveExpedition>[];
    final remaining = <ActiveExpedition>[];

    for (final exp in _activeExpeditions) {
      if (exp.endHour <= currentHour) {
        completed.add(exp);
      } else {
        remaining.add(exp);
      }
    }

    if (completed.isEmpty) return const [];

    final newRewards = [
      for (final exp in completed)
        PendingReward(
          id: 'reward_${exp.petId}_${exp.endHour}_${_rewardSequence++}',
          destinationId: exp.destinationId,
          destinationName: exp.destinationName,
          completedHour: currentHour,
        ),
    ];

    _activeExpeditions = remaining;
    _pendingRewards = [..._pendingRewards, ...newRewards];

    await _storage.setJsonList(
      StorageKeys.activeExpeditions,
      _activeExpeditions.map((e) => e.toJson()).toList(),
    );
    await _storage.setJsonList(
      StorageKeys.pendingRewards,
      _pendingRewards.map((r) => r.toJson()).toList(),
    );
    notifyListeners();
    return completed;
  }

  @override
  Future<ExpeditionRewardResult> requestRewardFromServer(
    String destinationId,
  ) async {
    final raw = await _service.claimReward(destinationId);
    return ExpeditionRewardResult.fromServiceMap(raw);
  }

  @override
  Future<void> markRewardClaimed(String rewardId) async {
    final beforeCount = _pendingRewards.length;
    _pendingRewards = _pendingRewards.where((r) => r.id != rewardId).toList();
    if (_pendingRewards.length == beforeCount) return;

    _claimedExpeditionCount++;

    await _storage.setJsonList(
      StorageKeys.pendingRewards,
      _pendingRewards.map((r) => r.toJson()).toList(),
    );
    await _storage.setInt(
      StorageKeys.claimedExpeditionCount,
      _claimedExpeditionCount,
    );
    notifyListeners();
  }
}