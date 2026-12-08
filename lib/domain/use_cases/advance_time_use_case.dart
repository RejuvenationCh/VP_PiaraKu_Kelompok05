import '../../data/repositories/game_clock_repository.dart';
import '../../data/repositories/inter_module_contracts.dart';
import '../../data/repositories/pet_repository.dart';
import '../models/game_event.dart';
import '../models/pet.dart';
import '../rules/game_rules.dart';
import '../rules/pet_rules.dart';

/// Memajukan waktu. Untuk SETIAP jam, urutan mengikuti FR-WKT-02:
/// (1) stat, (2) penghitung sakit, (3) pet kabur, (4) uang saku,
/// (5) ekspedisi selesai, (6) evaluasi pencapaian.
class AdvanceTimeUseCase {
  AdvanceTimeUseCase({
    required GameClockRepository clock,
    required PetRepository pets,
    required WalletRepository wallet,
    required ExpeditionRepository expeditions,
    required AchievementTracker tracker,
  })  : _clock = clock,
        _pets = pets,
        _wallet = wallet,
        _expeditions = expeditions,
        _tracker = tracker;

  final GameClockRepository _clock;
  final PetRepository _pets;
  final WalletRepository _wallet;
  final ExpeditionRepository _expeditions;
  final AchievementTracker _tracker;

  /// Mengembalikan pesan yang perlu ditampilkan (mis. pet kabur).
  /// [sleepingPetId]: pet yang tidur selama jam-jam ini (FR-PET-04).
  Future<List<String>> call({int hours = 1, String? sleepingPetId}) async {
    final messages = <String>[];
    for (var i = 0; i < hours; i++) {
      final hour = await _clock.advanceOneHour();

      messages.addAll(_updatePets(sleepingPetId)); // langkah 1–3

      if (hour % GameRules.hoursPerDay == 0) {
        // langkah 4
        await _wallet.record(
          hour: hour,
          amount: PetRules.allowance,
          description: PetRules.allowanceDescription,
        );
      }

      await _expeditions.markFinished(hour); // langkah 5
      await _tracker.onEvent(ClockAdvanced(hour)); // langkah 6
    }
    return messages;
  }

  List<String> _updatePets(String? sleepingPetId) {
    final survivors = <Pet>[];
    final runaways = <Pet>[];

    for (final pet in _pets.pets) {
      final onExpedition = _expeditions.isOnExpedition(pet.id);

      // (1) stat + umur
      var next = pet.afterHour(
        sleeping: pet.id == sleepingPetId,
        onExpedition: onExpedition,
      );

      // (2) penghitung Sakit; pet yang sedang ekspedisi tidak dihitung
      if (!onExpedition) {
        next = next.copyWith(
          sickHours: next.status == PetStatus.sick ? next.sickHours + 1 : 0,
        );
      }

      // (3) kabur bila sudah 24 jam Sakit berturut-turut
      if (next.sickHours >= PetRules.sickHoursToRunAway) {
        runaways.add(next);
      } else {
        survivors.add(next);
      }
    }

    _pets.updateAll(survivors);
    for (final pet in runaways) {
      _pets.remove(pet.id);
    }
    return [for (final pet in runaways) Msg.ranAway(pet.name)];
  }
}