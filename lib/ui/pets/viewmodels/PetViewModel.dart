import 'package:flutter/foundation.dart';

import '../../../data/repository/GameClockRepository.dart';
import '../../../data/repository/inter_module_contracts.dart';
import '../../../data/repository/PetRepository.dart';
import '../../../domain/models/pet.dart';
import '../../../domain/rules/pet_rules.dart';
import '../../../domain/use-case/action_result.dart';
import '../../../domain/use-case/AdoptPetUseCase.dart';
import '../../../domain/use-case/AdvanceTimeUseCase.dart';
import '../../../domain/use-case/FeedPetUseCase.dart';
import '../../../domain/use-case/play_pet_use_case.dart';
import '../../../domain/use-case/Sleep_pet_use_case.dart';

/// ViewModel layar Pets (UI-01, UI-02). Semua dependensi lewat konstruktor
/// (NFR-ARS-03). Penolakan/error diubah menjadi pesan di state, bukan
/// exception (NFR-ARS-09).
class PetViewModel extends ChangeNotifier {
  PetViewModel({
    required PetRepository pets,
    required GameClockRepository clock,
    required InventoryRepository inventory,
    required ExpeditionRepository expeditions,
    required FeedPetUseCase feedPet,
    required PlayPetUseCase playPet,
    required SleepPetUseCase sleepPet,
    required AdvanceTimeUseCase advanceTime,
    required AdoptPetUseCase adoptPet,
  })  : _pets = pets,
        _clock = clock,
        _inventory = inventory,
        _expeditions = expeditions,
        _feedPet = feedPet,
        _playPet = playPet,
        _sleepPet = sleepPet,
        _advanceTime = advanceTime,
        _adoptPet = adoptPet {
    // Layar otomatis ikut berubah bila pemilik data berubah (NFR-ARS-07).
    _pets.addListener(notifyListeners);
    _clock.addListener(notifyListeners);
    _inventory.addListener(notifyListeners);
    _expeditions.addListener(notifyListeners);
  }

  final PetRepository _pets;
  final GameClockRepository _clock;
  final InventoryRepository _inventory;
  final ExpeditionRepository _expeditions;
  final FeedPetUseCase _feedPet;
  final PlayPetUseCase _playPet;
  final SleepPetUseCase _sleepPet;
  final AdvanceTimeUseCase _advanceTime;
  final AdoptPetUseCase _adoptPet;

  bool _busy = false;
  String? _message;
  String? _selectedId; // pet aktif (FR-PET-01); sengaja tidak dipersist

  // ---- State untuk View ----
  List<Pet> get pets => _pets.pets;
  Pet? get selectedPet {
    final id = _selectedId;
    final chosen = id == null ? null : _pets.byId(id);
    return chosen ?? (pets.isEmpty ? null : pets.first);
  }

  int get hour => _clock.hour;
  bool get isBusy => _busy;
  bool get isFirstLaunch => !_pets.hasStarted;

  /// Pesan SnackBar yang belum ditampilkan (penolakan / info).
  String? get message => _message;
  void clearMessage() => _message = null;

  /// Barang inventori yang bisa dipilih di Feed (id -> jumlah).
  Map<String, int> get feedableItems => {
        for (final e in _inventory.items.entries)
          if (FeedRules.effects.containsKey(e.key) && e.value > 0)
            e.key: e.value,
      };

  /// "Di rumah" atau "Sedang ekspedisi sampai Jam n".
  String activityOf(Pet pet) {
    final end = _expeditions.endHourOf(pet.id);
    return end == null ? 'Di rumah' : 'Sedang ekspedisi sampai Jam $end';
  }

  // ---- Aksi ----
  void selectPet(String id) {
    _selectedId = id;
    notifyListeners();
  }

  Future<void> feed(String itemId) => _runOnSelected(
        (pet) => _feedPet(petId: pet.id, itemId: itemId),
      );

  Future<void> play() => _runOnSelected((pet) => _playPet(pet.id));

  Future<void> sleep() => _runOnSelected((pet) => _sleepPet(pet.id));

  Future<void> skipHour() => _run(() async {
        final messages = await _advanceTime(hours: 1);
        return ActionResult.ok(messages.isEmpty ? null : messages.join('\n'));
      });

  Future<void> adopt(String name) => _run(() => _adoptPet(name));

  // ---- Helper ----
  Future<void> _runOnSelected(
    Future<ActionResult> Function(Pet pet) action,
  ) {
    final pet = selectedPet;
    if (pet == null) return Future.value();
    return _run(() => action(pet));
  }

  Future<void> _run(Future<ActionResult> Function() action) async {
    if (_busy) return; // cegah aksi ganda saat masih diproses
    _busy = true;
    notifyListeners();
    try {
      _message = (await action()).message;
    } catch (_) {
      _message = 'Terjadi kesalahan, coba lagi';
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _pets.removeListener(notifyListeners);
    _clock.removeListener(notifyListeners);
    _inventory.removeListener(notifyListeners);
    _expeditions.removeListener(notifyListeners);
    super.dispose();
  }
}