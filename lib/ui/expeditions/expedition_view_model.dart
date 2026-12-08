import 'package:flutter/foundation.dart';

import '../../data/repositories/expedition_repository.dart';
import '../../data/repositories/game_clock_repository.dart';
import '../../data/repositories/pet_repository.dart';
import '../../domain/models/expedition.dart';
import '../../domain/models/item.dart';
import '../../domain/models/pet.dart';
import '../../domain/use_cases/claim_reward_use_case.dart';
import '../../domain/use_cases/start_expedition_use_case.dart';

class ExpeditionViewModel extends ChangeNotifier {
  ExpeditionViewModel({
    required ExpeditionRepository expeditionRepository,
    required PetRepository petRepository,
    required GameClockRepository clockRepository,
    required StartExpeditionUseCase startExpedition,
    required ClaimRewardUseCase claimReward,
  })  : _expeditionRepository = expeditionRepository,
        _petRepository = petRepository,
        _clockRepository = clockRepository,
        _startExpedition = startExpedition,
        _claimReward = claimReward {
    _expeditionRepository.addListener(_onDependencyChanged);
    _petRepository.addListener(_onDependencyChanged);
    _clockRepository.addListener(_onDependencyChanged);
    _syncSelectedPet();
  }

  final ExpeditionRepository _expeditionRepository;
  final PetRepository _petRepository;
  final GameClockRepository _clockRepository;
  final StartExpeditionUseCase _startExpedition;
  final ClaimRewardUseCase _claimReward;

  String? _selectedPetId;
  bool _isLoadingDestinations = false;
  bool _hasRequestedDestinations = false;
  String? _loadError;
  String? _claimingRewardId;
  String? _actionMessage;
  bool _disposed = false;

  List<ExpeditionDestination> get destinations =>
      _expeditionRepository.destinations;

  List<Pet> get pets => _petRepository.pets;

  List<ActiveExpedition> get activeExpeditions =>
      _expeditionRepository.activeExpeditions;

  List<PendingReward> get pendingRewards =>
      _expeditionRepository.pendingRewards;

  int get currentHour => _clockRepository.hour;

  String? get selectedPetId => _selectedPetId;
  bool get isLoadingDestinations => _isLoadingDestinations;
  String? get loadError => _loadError;
  String? get claimingRewardId => _claimingRewardId;
  String? get actionMessage => _actionMessage;

  bool isClaiming(String rewardId) => _claimingRewardId == rewardId;

  bool isPetOnExpedition(String petId) =>
      _expeditionRepository.isPetOnExpedition(petId);

  int remainingHours(ActiveExpedition expedition) =>
      expedition.remainingHours(_clockRepository.hour);

  String petNameOf(String petId) {
    final pet = _petRepository.byId(petId);
    return pet?.name ?? petId;
  }

  void selectPet(String petId) {
    if (_selectedPetId == petId) return;
    _selectedPetId = petId;
    _notify();
  }

  void clearActionMessage() {
    _actionMessage = null;
  }

  Future<void> loadDestinationsIfNeeded() async {
    if (!_hasRequestedDestinations) {
      await loadDestinations();
    }
  }

  Future<void> loadDestinations() async {
    if (_isLoadingDestinations) return;
    _hasRequestedDestinations = true;
    _isLoadingDestinations = true;
    _loadError = null;
    _notify();

    try {
      await _expeditionRepository.fetchDestinations();
    } on Exception {
      _loadError = 'Gagal memuat destinasi ekspedisi, coba lagi.';
    } finally {
      _isLoadingDestinations = false;
      _notify();
    }
  }

  Future<void> depart(ExpeditionDestination destination) async {
    final petId = _selectedPetId;
    if (petId == null) {
      _actionMessage = 'Pilih peliharaan terlebih dahulu';
      _notify();
      return;
    }

    final error = await _startExpedition(
      petId: petId,
      destination: destination,
    );
    _actionMessage = error ?? 'Berangkat ke ${destination.name}';
    _notify();
  }

  Future<void> claim(PendingReward reward) async {
    if (_claimingRewardId != null) return;

    _claimingRewardId = reward.id;
    _notify();

    try {
      final outcome = await _claimReward(reward);
      if (outcome == null) return;

      if (!outcome.isSuccess) {
        _actionMessage = outcome.errorMessage;
      } else {
        final result = outcome.reward!;
        final itemId = result.itemId;
        if (itemId == null) {
          _actionMessage = 'Mendapat ${result.coins} koin!';
        } else if (outcome.convertedFullBag) {
          _actionMessage =
              'Mendapat ${result.coins} koin! Tas penuh, item ditukar koin.';
        } else {
          final itemName = ItemCatalog.byId(itemId).name;
          _actionMessage = 'Mendapat ${result.coins} koin dan $itemName!';
        }
      }
    } finally {
      _claimingRewardId = null;
      _notify();
    }
  }

  void _onDependencyChanged() {
    _syncSelectedPet();
    _notify();
  }

  void _syncSelectedPet() {
    final currentPets = _petRepository.pets;
    if (currentPets.isEmpty) {
      _selectedPetId = null;
      return;
    }
    final stillExists = currentPets.any((p) => p.id == _selectedPetId);
    if (!stillExists) {
      _selectedPetId = currentPets.first.id;
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _expeditionRepository.removeListener(_onDependencyChanged);
    _petRepository.removeListener(_onDependencyChanged);
    _clockRepository.removeListener(_onDependencyChanged);
    super.dispose();
  }
}