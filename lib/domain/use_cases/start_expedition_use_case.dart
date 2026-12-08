import '../../data/repositories/expedition_repository.dart';
import '../../data/repositories/game_clock_repository.dart';
import '../../data/repositories/pet_repository.dart';
import '../models/expedition.dart';
import '../models/pet.dart';

class StartExpeditionUseCase {
  StartExpeditionUseCase({
    required ExpeditionRepository expeditionRepository,
    required PetRepository petRepository,
    required GameClockRepository clockRepository,
  })  : _expeditionRepository = expeditionRepository,
        _petRepository = petRepository,
        _clockRepository = clockRepository;

  final ExpeditionRepository _expeditionRepository;
  final PetRepository _petRepository;
  final GameClockRepository _clockRepository;

  Future<String?> call({
    required String petId,
    required ExpeditionDestination destination,
  }) async {
    final pet = _petRepository.byId(petId);
    if (pet == null) {
      return 'Peliharaan tidak ditemukan';
    }

    if (_expeditionRepository.isPetOnExpedition(pet.id)) {
      return 'Sedang berekspedisi';
    }

    if (pet.stage.index < destination.minStage.index) {
      return destination.minStage == PetStage.adult
          ? 'Butuh tahap Dewasa'
          : 'Butuh tahap Remaja';
    }

    if (pet.status == PetStatus.sick || pet.status == PetStatus.hungry) {
      return 'Peliharaan harus sehat dulu';
    }

    if (pet.energy < destination.minEnergy) {
      return 'Energi kurang';
    }

    _petRepository.update(
      pet.copyWith(energy: pet.energy - destination.energyCost),
    );

    final startHour = _clockRepository.hour;
    await _expeditionRepository.addActiveExpedition(
      ActiveExpedition(
        petId: pet.id,
        destinationId: destination.id,
        destinationName: destination.name,
        startHour: startHour,
        endHour: startHour + destination.hours,
      ),
    );
    return null;
  }
}