import '../../data/repositories/game_clock_repository.dart';
import '../../data/repositories/inter_module_contracts.dart';
import '../../data/repositories/pet_repository.dart';
import '../models/game_event.dart';
import '../models/pet.dart';
import '../rules/pet_rules.dart';
import 'action_result.dart';

/// FR-PET-07 (adopsi berbayar), FR-PET-08 (gratis bila tidak punya pet),
/// dan UI-01 (pet pertama saat game pertama kali dibuka).
class AdoptPetUseCase {
  AdoptPetUseCase({
    required PetRepository pets,
    required WalletRepository wallet,
    required GameClockRepository clock,
    required AchievementTracker tracker,
  }) : _pets = pets,
       _wallet = wallet,
       _clock = clock,
       _tracker = tracker;

  final PetRepository _pets;
  final WalletRepository _wallet;
  final GameClockRepository _clock;
  final AchievementTracker _tracker;

  Future<ActionResult> call(String rawName) async {
    final name = rawName.trim();
    final owned = _pets.pets;
    final isFree = owned.isEmpty;

    if (!isFree) {
      if (owned.length >= PetRules.maxPets) {
        return const ActionResult.rejected(Msg.maxPets);
      }
      if (!owned.any((p) => p.stage != PetStage.baby)) {
        return const ActionResult.rejected(Msg.needTeen);
      }
      if (_wallet.balance < PetRules.adoptCost) {
        return const ActionResult.rejected(Msg.notEnoughCoins);
      }
    }

    // FR-PET-01: nama 1–12 karakter dan unik.
    if (name.isEmpty || name.length > PetRules.maxNameLength) {
      return const ActionResult.rejected(Msg.nameInvalid);
    }
    final taken = owned.any((p) => p.name.toLowerCase() == name.toLowerCase());
    if (taken) return const ActionResult.rejected(Msg.nameTaken);

    if (!isFree) {
      final paid = await _wallet.record(
        hour: _clock.hour,
        amount: -PetRules.adoptCost,
        description: 'Adopsi $name',
      );
      if (!paid) return const ActionResult.rejected(Msg.notEnoughCoins);
    }

    _pets.add(name);
    await _tracker.onEvent(PetAdopted(_pets.pets.length));
    return const ActionResult.ok();
  }
}
