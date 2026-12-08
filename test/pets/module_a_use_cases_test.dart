import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vp_afl3_group5/data/repositories/game_clock_repository.dart';
import 'package:vp_afl3_group5/data/repositories/inter_module_contracts.dart';
import 'package:vp_afl3_group5/data/repositories/pet_repository.dart';
import 'package:vp_afl3_group5/domain/models/game_event.dart';
import 'package:vp_afl3_group5/domain/models/pet.dart';
import 'package:vp_afl3_group5/domain/rules/game_rules.dart';
import 'package:vp_afl3_group5/domain/use_cases/advance_time_use_case.dart';
import 'package:vp_afl3_group5/domain/use_cases/feed_pet_use_case.dart';

class _FakeClock extends ChangeNotifier implements GameClockRepository {
  _FakeClock([this._hour = 0]);
  int _hour;

  @override
  int get hour => _hour;

  @override
  int get currentHour => _hour;

  @override
  int get day => GameRules.dayOf(_hour);

  @override
  Future<int> advanceOneHour() async {
    _hour++;
    notifyListeners();
    return _hour;
  }
}

class _FakePetRepo extends ChangeNotifier implements PetRepository {
  _FakePetRepo(List<Pet> initial) : _pets = List.of(initial);
  List<Pet> _pets;

  @override
  bool get hasStarted => _pets.isNotEmpty;

  @override
  List<Pet> get pets => List.unmodifiable(_pets);

  @override
  Pet? byId(String id) {
    for (final p in _pets) {
      if (p.id == id) return p;
    }
    return null;
  }

  @override
  Pet add(String name) {
    final pet = Pet(
      id: 'p${_pets.length + 1}',
      name: name,
      hunger: GameRules.initialHunger,
      happiness: GameRules.initialHappiness,
      energy: GameRules.initialEnergy,
    );
    _pets = [..._pets, pet];
    notifyListeners();
    return pet;
  }

  @override
  void update(Pet pet) {
    _pets = [for (final p in _pets) p.id == pet.id ? pet : p];
    notifyListeners();
  }

  @override
  void updateAll(List<Pet> pets) {
    final map = {for (final p in pets) p.id: p};
    _pets = [for (final p in _pets) map[p.id] ?? p];
    notifyListeners();
  }

  @override
  void remove(String id) {
    _pets = _pets.where((p) => p.id != id).toList();
    notifyListeners();
  }
}

class _FakeWallet extends ChangeNotifier implements WalletRepository {
  int _balance = GameRules.initialCoins;
  final List<(int hour, int amount, String desc)> records = [];

  @override
  int get balance => _balance;

  @override
  Future<bool> record({
    required int hour,
    required int amount,
    required String description,
  }) async {
    if (_balance + amount < 0) return false;
    _balance += amount;
    records.add((hour, amount, description));
    notifyListeners();
    return true;
  }
}

class _FakeInventory extends ChangeNotifier implements InventoryRepository {
  _FakeInventory(this._items);
  final Map<String, int> _items;

  @override
  Map<String, int> get items => Map.unmodifiable(_items);

  @override
  int countOf(String itemId) => _items[itemId] ?? 0;

  @override
  Future<bool> remove(String itemId, {int quantity = 1}) async {
    if (countOf(itemId) < quantity) return false;
    _items[itemId] = countOf(itemId) - quantity;
    if (_items[itemId] == 0) _items.remove(itemId);
    notifyListeners();
    return true;
  }
}

class _FakeExpeditions extends ChangeNotifier implements ExpeditionRepository {
  @override
  bool isOnExpedition(String petId) => false;

  @override
  int? endHourOf(String petId) => null;

  @override
  Future<void> markFinished(int currentHour) async {}
}

class _FakeTracker implements AchievementTracker {
  final List<GameEvent> events = [];

  @override
  Future<void> onEvent(GameEvent event) async => events.add(event);
}

void main() {
  group('Module A use cases', () {
    test('TC-01 + TW-01: 3 hourly skips apply +12 hunger/hr and age +3', () async {
      final clock = _FakeClock(0);
      final pets = _FakePetRepo([
        Pet(id: 'p1', name: 'Mochi', hunger: 20, happiness: 80, energy: 80),
      ]);
      final useCase = AdvanceTimeUseCase(
        clock: clock,
        pets: pets,
        wallet: _FakeWallet(),
        expeditions: _FakeExpeditions(),
        tracker: _FakeTracker(),
      );

      await useCase(hours: 3);

      final pet = pets.byId('p1')!;
      expect(clock.hour, 3);
      expect(pet.hunger, 56);
      expect(pet.happiness, 65);
      expect(pet.energy, 65);
      expect(pet.age, 3);
      expect(pet.status, PetStatus.hungry);
      expect(pet.stage, PetStage.baby);
    });

    test('TC-08: advancing across Hour 24 awards +20 Uang saku', () async {
      final clock = _FakeClock(22);
      final pets = _FakePetRepo([
        Pet(id: 'p1', name: 'Mochi', hunger: 20, happiness: 80, energy: 40),
      ]);
      final wallet = _FakeWallet();
      final useCase = AdvanceTimeUseCase(
        clock: clock,
        pets: pets,
        wallet: wallet,
        expeditions: _FakeExpeditions(),
        tracker: _FakeTracker(),
      );

      await useCase(hours: 3, sleepingPetId: 'p1');

      expect(clock.hour, 25);
      expect(wallet.balance, 120);
      expect(wallet.records, contains((24, 20, 'Uang saku')));
    });

    test('TC-03: FeedPetUseCase feeds Biskuit then rejects Masih kenyang', () async {
      final clock = _FakeClock(0);
      final pets = _FakePetRepo([
        Pet(id: 'p1', name: 'Mochi', hunger: 20, happiness: 80, energy: 80),
      ]);
      final inventory = _FakeInventory({'biskuit': 2});
      final tracker = _FakeTracker();
      final useCase = FeedPetUseCase(
        pets: pets,
        inventory: inventory,
        clock: clock,
        expeditions: _FakeExpeditions(),
        tracker: tracker,
      );

      final first = await useCase(petId: 'p1', itemId: 'biskuit');
      expect(first.success, isTrue);
      expect(pets.byId('p1')!.hunger, 5);
      expect(pets.byId('p1')!.cp, 1);
      expect(inventory.countOf('biskuit'), 1);
      expect(tracker.events.whereType<PetFed>(), hasLength(1));

      final second = await useCase(petId: 'p1', itemId: 'biskuit');
      expect(second.success, isFalse);
      expect(second.message, 'Masih kenyang');
      expect(inventory.countOf('biskuit'), 1);
    });
  });
}
