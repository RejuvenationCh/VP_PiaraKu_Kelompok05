import '../../data/repositories/game_clock_repository.dart';
import '../../data/repositories/inter_module_contracts.dart';
import '../../data/repositories/pet_repository.dart';
import '../models/game_event.dart';
import '../models/pet.dart';
import '../rules/pet_rules.dart';
import 'action_result.dart';

/// FR-PET-05 & FR-PET-06. Memakai inventori (Modul B) -> use-case, bukan
/// repository (NFR-ARS-05).
class FeedPetUseCase {
  FeedPetUseCase({
    required PetRepository pets,
    required InventoryRepository inventory,
    required GameClockRepository clock,
    required ExpeditionRepository expeditions,
    required AchievementTracker tracker,
  })  : _pets = pets,
        _inventory = inventory,
        _clock = clock,
        _expeditions = expeditions,
        _tracker = tracker;

  final PetRepository _pets;
  final InventoryRepository _inventory;
  final GameClockRepository _clock;
  final ExpeditionRepository _expeditions;
  final AchievementTracker _tracker;

  Future<ActionResult> call({
    required String petId,
    required String itemId,
  }) async {
    final pet = _pets.byId(petId);
    if (pet == null) return const ActionResult.rejected(Msg.petNotFound);

    // FR-PET-02
    if (_expeditions.isOnExpedition(petId)) {
      return const ActionResult.rejected(Msg.onExpedition);
    }

    // Urutan FR-PET-05; berhenti di penolakan pertama, barang tidak terpakai.
    if (_inventory.countOf(itemId) < 1) {
      return const ActionResult.rejected(Msg.itemOut); // (1)
    }
    final effect = FeedRules.effects[itemId];
    if (effect == null) return const ActionResult.rejected(Msg.notFeedable);

    final wasSick = pet.status == PetStatus.sick;
    if (wasSick && itemId != ItemIds.obat) {
      return const ActionResult.rejected(Msg.sickGiveMedicine); // (2)
    }
    if (!wasSick && itemId == ItemIds.obat) {
      return const ActionResult.rejected(Msg.notSick); // (3)
    }
    if (effect.isFood && pet.hunger < PetRules.fullHunger) {
      return const ActionResult.rejected(Msg.stillFull); // (4)
    }
    final today = _clock.day;
    if (itemId == ItemIds.vitamin && pet.lastVitaminDay == today) {
      return const ActionResult.rejected(Msg.vitaminDone); // (5)
    }

    // Diterima (FR-PET-06): barang -1, efek, CP +1, waktu tidak maju.
    if (!await _inventory.remove(itemId)) {
      return const ActionResult.rejected(Msg.itemOut);
    }
    final fed = pet.copyWith(
      hunger: pet.hunger + effect.hunger,
      happiness: pet.happiness + effect.happiness,
      energy: pet.energy + effect.energy,
      cp: pet.cp + 1,
      lastVitaminDay: itemId == ItemIds.vitamin ? today : pet.lastVitaminDay,
    );
    _pets.update(fed);

    await _tracker.onEvent(PetFed(
      petId: pet.id,
      itemId: itemId,
      wasSick: wasSick,
      isSickAfter: fed.status == PetStatus.sick,
    ));
    await _tracker.onEvent(CarePointsIncreased(pet.id));
    return const ActionResult.ok();
  }
}