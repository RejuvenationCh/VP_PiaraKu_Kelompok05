import '../../data/repositories/inter_module_contracts.dart';
import '../../data/repositories/pet_repository.dart';
import '../rules/pet_rules.dart';
import 'action_result.dart';
import 'advance_time_use_case.dart';

/// FR-PET-04: pet terpilih tidur 3 jam; jam global maju 3 dan FR-WKT-02
/// dijalankan untuk setiap jam (pet lain mengikuti kondisinya sendiri).
class SleepPetUseCase {
  SleepPetUseCase({
    required PetRepository pets,
    required ExpeditionRepository expeditions,
    required AdvanceTimeUseCase advanceTime,
  })  : _pets = pets,
        _expeditions = expeditions,
        _advanceTime = advanceTime;

  final PetRepository _pets;
  final ExpeditionRepository _expeditions;
  final AdvanceTimeUseCase _advanceTime;

  Future<ActionResult> call(String petId) async {
    final pet = _pets.byId(petId);
    if (pet == null) return const ActionResult.rejected(Msg.petNotFound);

    if (_expeditions.isOnExpedition(petId)) {
      return const ActionResult.rejected(Msg.onExpedition);
    }
    if (pet.energy >= PetRules.sleepRejectEnergy) {
      return const ActionResult.rejected(Msg.notSleepy);
    }

    final messages = await _advanceTime(
      hours: PetRules.sleepHours,
      sleepingPetId: petId,
    );
    return ActionResult.ok(messages.isEmpty ? null : messages.join('\n'));
  }
}