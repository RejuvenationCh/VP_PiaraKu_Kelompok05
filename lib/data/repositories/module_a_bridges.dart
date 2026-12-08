import 'package:flutter/foundation.dart';

import '../../domain/models/game_event.dart';
import '../../domain/use_cases/achievement_tracker.dart' as module_c;
import '../Repository/PetRepository.dart';
import '../Repository/inter_module_contracts.dart' as module_a;
import 'expedition_repository.dart' as module_c_exp;
import 'inventory_repository.dart' as module_b_inv;

/// Bridges Module A's InventoryRepository contract to the shared singleton.
class ModuleAInventoryBridge implements module_a.InventoryRepository {
  ModuleAInventoryBridge(this._inner);

  final module_b_inv.InventoryRepository _inner;

  @override
  Map<String, int> get items => _inner.items;

  @override
  int countOf(String itemId) => _inner.countOf(itemId);

  @override
  Future<bool> remove(String itemId, {int quantity = 1}) async {
    if (_inner.countOf(itemId) < quantity) return false;
    for (var i = 0; i < quantity; i++) {
      await _inner.remove(itemId);
    }
    return true;
  }

  @override
  void addListener(VoidCallback listener) => _inner.addListener(listener);

  @override
  void removeListener(VoidCallback listener) => _inner.removeListener(listener);
}

/// Bridges Module A's ExpeditionRepository contract to Module C's singleton.
class ModuleAExpeditionBridge implements module_a.ExpeditionRepository {
  ModuleAExpeditionBridge(this._inner);

  final module_c_exp.ExpeditionRepository _inner;

  @override
  bool isOnExpedition(String petId) => _inner.isPetOnExpedition(petId);

  @override
  int? endHourOf(String petId) => _inner.expeditionForPet(petId)?.endHour;

  @override
  Future<void> markFinished(int currentHour) async {
    await _inner.completeExpiredExpeditions(currentHour);
  }

  @override
  void addListener(VoidCallback listener) => _inner.addListener(listener);

  @override
  void removeListener(VoidCallback listener) => _inner.removeListener(listener);
}

/// Bridges Module A's GameEvent notifications into Module C's AchievementTracker.
class ModuleAAchievementBridge implements module_a.AchievementTracker {
  ModuleAAchievementBridge({
    required module_c.AchievementTracker tracker,
    required PetRepository pets,
  }) : _tracker = tracker,
       _pets = pets;

  final module_c.AchievementTracker _tracker;
  final PetRepository _pets;

  @override
  Future<void> onEvent(GameEvent event) async {
    switch (event) {
      case PetFed():
        await _tracker.onFeedSuccess(
          wasSick: event.wasSick,
          isNowSick: event.isSickAfter,
          pets: _pets.pets,
        );
      case CarePointsIncreased():
      case PetAdopted():
      case ClockAdvanced():
        await _tracker.onPetsUpdated(_pets.pets);
    }
  }
}
