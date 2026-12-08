import '../../data/repositories/game_clock_repository.dart';
import '../../data/repositories/inter_module_contracts.dart';
import '../../data/repositories/pet_repository.dart';
import '../models/game_event.dart';
import '../models/pet.dart';
import '../rules/pet_rules.dart';
import 'action_result.dart';

/// FR-PET-03. Menyentuh pet, inventori (Bola) dan dompet -> use-case.
class PlayPetUseCase {
  PlayPetUseCase({
    required PetRepository pets,
    required InventoryRepository inventory,
    required WalletRepository wallet,
    required GameClockRepository clock,
    required ExpeditionRepository expeditions,
    required AchievementTracker tracker,
  })  : _pets = pets,
        _inventory = inventory,
        _wallet = wallet,
        _clock = clock,
        _expeditions = expeditions,
        _tracker = tracker;

  final PetRepository _pets;
  final InventoryRepository _inventory;
  final WalletRepository _wallet;
  final GameClockRepository _clock;
  final ExpeditionRepository _expeditions;
  final AchievementTracker _tracker;

  Future<ActionResult> call(String petId) async {
    final pet = _pets.byId(petId);
    if (pet == null) return const ActionResult.rejected(Msg.petNotFound);

    if (_expeditions.isOnExpedition(petId)) {
      return const ActionResult.rejected(Msg.onExpedition);
    }
    if (pet.status == PetStatus.sick) {
      return const ActionResult.rejected(Msg.sick);
    }
    if (pet.energy < PetRules.playMinEnergy) {
      return const ActionResult.rejected(Msg.tooTired);
    }

    final hasBola = _inventory.countOf(ItemIds.bola) > 0;
    final coins = switch (pet.stage) {
      PetStage.baby => PetRules.playCoinsBaby,
      PetStage.teen => PetRules.playCoinsTeen,
      PetStage.adult => PetRules.playCoinsAdult,
    }; // tahap SEBELUM Play
    _pets.update(pet.copyWith(
      happiness: pet.happiness +
          (hasBola ? PetRules.playHappinessWithBola : PetRules.playHappiness),
      energy: pet.energy - PetRules.playEnergyCost,
      hunger: pet.hunger + PetRules.playHunger,
      cp: pet.cp + 1,
    ));
    await _wallet.record(
      hour: _clock.hour,
      amount: coins,
      description: PetRules.playDescription,
    );

    await _tracker.onEvent(CarePointsIncreased(pet.id));
    return const ActionResult.ok();
  }
}