import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vp_afl3_group5/data/repositories/achievement_repository.dart';
import 'package:vp_afl3_group5/data/repositories/expedition_repository.dart';
import 'package:vp_afl3_group5/data/repositories/game_clock_repository.dart';
import 'package:vp_afl3_group5/data/repositories/inventory_repository.dart';
import 'package:vp_afl3_group5/data/repositories/pet_repository.dart';
import 'package:vp_afl3_group5/data/services/expedition_service.dart';
import 'package:vp_afl3_group5/data/services/storage_service.dart';
import 'package:vp_afl3_group5/domain/models/achievement.dart';
import 'package:vp_afl3_group5/domain/models/expedition.dart';
import 'package:vp_afl3_group5/domain/models/pet.dart';
import 'package:vp_afl3_group5/domain/repositories/wallet_repository.dart';
import 'package:vp_afl3_group5/domain/rules/game_rules.dart';
import 'package:vp_afl3_group5/domain/use_cases/achievement_tracker.dart';
import 'package:vp_afl3_group5/domain/use_cases/claim_reward_use_case.dart';
import 'package:vp_afl3_group5/domain/use_cases/start_expedition_use_case.dart';
import 'package:vp_afl3_group5/ui/expeditions/expedition_view_model.dart';

class FakeClockRepository extends ChangeNotifier implements GameClockRepository {
  FakeClockRepository([this._hour = 0]);

  int _hour;

  @override
  int get hour => _hour;

  @override
  int get currentHour => _hour;

  @override
  int get day => GameRules.dayOf(_hour);

  void setHour(int hour) {
    _hour = hour;
    notifyListeners();
  }

  @override
  Future<int> advanceOneHour() async {
    _hour++;
    notifyListeners();
    return _hour;
  }
}

class FakePetRepository extends ChangeNotifier implements PetRepository {
  FakePetRepository(List<Pet> initialPets) : _pets = List.of(initialPets);

  List<Pet> _pets;

  @override
  bool get hasStarted => _pets.isNotEmpty;

  @override
  List<Pet> get pets => List.unmodifiable(_pets);

  @override
  Pet? byId(String id) {
    for (final pet in _pets) {
      if (pet.id == id) return pet;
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

class RecordedTransaction {
  const RecordedTransaction({
    required this.amount,
    required this.hour,
    required this.description,
  });

  final int amount;
  final int hour;
  final String description;
}

class FakeWalletRepository extends ChangeNotifier implements WalletRepository {
  FakeWalletRepository({int initialBalance = GameRules.initialCoins})
      : _balance = initialBalance;

  int _balance;
  final List<RecordedTransaction> transactions = [];

  @override
  int get balance => _balance;

  @override
  Future<void> addCoins({
    required int amount,
    required int hour,
    required String description,
  }) async {
    _balance += amount;
    transactions.add(
      RecordedTransaction(amount: amount, hour: hour, description: description),
    );
    notifyListeners();
  }
}

class FakeInventoryRepository extends ChangeNotifier
    implements InventoryRepository {
  FakeInventoryRepository([Map<String, int>? initial])
      : _items = Map.of(initial ?? {});

  final Map<String, int> _items;

  @override
  Map<String, int> get items => Map.unmodifiable(_items);

  @override
  int get totalCount => _items.values.fold(0, (sum, count) => sum + count);

  @override
  int countOf(String itemId) => _items[itemId] ?? 0;

  @override
  Future<void> add(String itemId, [int quantity = 1]) async {
    _items[itemId] = (_items[itemId] ?? 0) + quantity;
    notifyListeners();
  }

  @override
  Future<void> remove(String itemId) async {
    final current = _items[itemId] ?? 0;
    if (current <= 1) {
      _items.remove(itemId);
    } else {
      _items[itemId] = current - 1;
    }
    notifyListeners();
  }

  @override
  int purchasedOn(int day, String itemId) => 0;

  @override
  Future<void> recordPurchase(int day, String itemId, int quantity) async {}
}

class _FixedItemExpeditionService extends ExpeditionService {
  _FixedItemExpeditionService({
    required this.coins,
    required this.itemId,
  }) : super(failureRate: 0, random: Random(42));

  final int coins;
  final String? itemId;

  @override
  Future<Map<String, dynamic>> claimReward(String destinationId) async {
    return {'coins': coins, 'item': itemId};
  }
}

Future<StorageService> _createCleanStorage() async {
  SharedPreferences.setMockInitialValues({});
  return StorageService.create();
}

const _taman = ExpeditionDestination(
  id: 'taman',
  name: 'Taman Kota',
  hours: 4,
  minEnergy: 40,
  energyCost: 30,
  minStage: PetStage.teen,
  coinMin: 10,
  coinMax: 25,
);

const _hutan = ExpeditionDestination(
  id: 'hutan',
  name: 'Hutan Bambu',
  hours: 8,
  minEnergy: 60,
  energyCost: 50,
  minStage: PetStage.adult,
  coinMin: 30,
  coinMax: 60,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Module C Expeditions', () {
    test('TC-17: teen pet departs to Taman Kota and completes at Hour 34',
        () async {
      final storage = await _createCleanStorage();
      final clock = FakeClockRepository(30);
      final petRepo = FakePetRepository([
        Pet(
          id: 'p1',
          name: 'Mochi',
          hunger: 30,
          happiness: 80,
          energy: 50,
          age: 24,
        ),
      ]);
      final expRepo = ExpeditionRepositoryImpl(
        service: ExpeditionService(failureRate: 0, random: Random(42)),
        storage: storage,
      );
      final startExpedition = StartExpeditionUseCase(
        expeditionRepository: expRepo,
        petRepository: petRepo,
        clockRepository: clock,
      );

      final result = await startExpedition(petId: 'p1', destination: _taman);
      expect(result, isNull);
      expect(petRepo.byId('p1')!.energy, 20);
      expect(expRepo.activeExpeditions.single.endHour, 34);

      final secondDepart =
          await startExpedition(petId: 'p1', destination: _taman);
      expect(secondDepart, 'Sedang berekspedisi');

      for (var i = 0; i < 4; i++) {
        await clock.advanceOneHour();
        final current = petRepo.byId('p1')!;
        petRepo.update(
          current.afterHour(
            sleeping: false,
            onExpedition: expRepo.isPetOnExpedition(current.id),
          ),
        );
        await expRepo.completeExpiredExpeditions(clock.hour);
      }

      expect(clock.hour, 34);
      expect(petRepo.byId('p1')!.hunger, 50);
      expect(petRepo.byId('p1')!.energy, 20);
      expect(expRepo.isPetOnExpedition('p1'), isFalse);
      expect(expRepo.pendingRewards.length, 1);
      expect(expRepo.pendingRewards.single.destinationId, 'taman');
    });

    test('TC-18: depart validation order and Indonesian messages', () async {
      final storage = await _createCleanStorage();
      final clock = FakeClockRepository(0);
      final petRepo = FakePetRepository([
        Pet(
          id: 'baby',
          name: 'Kecil',
          hunger: 20,
          happiness: 80,
          energy: 80,
          age: 10,
        ),
        Pet(
          id: 'teen',
          name: 'Remaja',
          hunger: 20,
          happiness: 80,
          energy: 80,
          age: 24,
        ),
        Pet(
          id: 'adultLow',
          name: 'Dewasa',
          hunger: 20,
          happiness: 80,
          energy: 55,
          age: 72,
          cp: 30,
        ),
        Pet(
          id: 'hungryAdult',
          name: 'Lapar',
          hunger: 55,
          happiness: 80,
          energy: 90,
          age: 72,
          cp: 30,
        ),
      ]);
      final expRepo = ExpeditionRepositoryImpl(
        service: ExpeditionService(failureRate: 0, random: Random(42)),
        storage: storage,
      );
      final startExpedition = StartExpeditionUseCase(
        expeditionRepository: expRepo,
        petRepository: petRepo,
        clockRepository: clock,
      );

      expect(
        await startExpedition(petId: 'baby', destination: _taman),
        'Butuh tahap Remaja',
      );
      expect(
        await startExpedition(petId: 'teen', destination: _hutan),
        'Butuh tahap Dewasa',
      );
      expect(
        await startExpedition(petId: 'adultLow', destination: _hutan),
        'Energi kurang',
      );
      expect(
        await startExpedition(petId: 'hungryAdult', destination: _hutan),
        'Peliharaan harus sehat dulu',
      );
    });

    test('TC-19 & TC-21: claim handles server failure, double-tap, and Penjelajah',
        () async {
      final storage = await _createCleanStorage();
      final clock = FakeClockRepository(10);
      final wallet = FakeWalletRepository(initialBalance: 100);
      final inventory = FakeInventoryRepository({'biskuit': 2});
      final failingExpRepo = ExpeditionRepositoryImpl(
        service: ExpeditionService(failureRate: 1.0, random: Random(42)),
        storage: storage,
      );
      final tracker = AchievementTracker(
        achievementRepository: AchievementRepositoryImpl(storage),
        walletRepository: wallet,
        clockRepository: clock,
      );
      final petRepo = FakePetRepository([
        Pet(
          id: 'p1',
          name: 'Mochi',
          hunger: 20,
          happiness: 80,
          energy: 80,
          age: 24,
        ),
      ]);
      final startUseCase = StartExpeditionUseCase(
        expeditionRepository: failingExpRepo,
        petRepository: petRepo,
        clockRepository: clock,
      );

      await startUseCase(petId: 'p1', destination: _taman);
      await failingExpRepo.completeExpiredExpeditions(14);

      final failClaim = ClaimRewardUseCase(
        expeditionRepository: failingExpRepo,
        walletRepository: wallet,
        inventoryRepository: inventory,
        clockRepository: clock,
        achievementTracker: tracker,
      );
      final pending = failingExpRepo.pendingRewards.single;
      final failOutcome = await failClaim(pending);

      expect(failOutcome!.isSuccess, isFalse);
      expect(failOutcome.errorMessage, 'Gagal mengambil hadiah, coba lagi');
      expect(failingExpRepo.pendingRewards.length, 1);

      final okExpRepo = ExpeditionRepositoryImpl(
        service: ExpeditionService(failureRate: 0.0, random: Random(42)),
        storage: storage,
      );
      final okClaim = ClaimRewardUseCase(
        expeditionRepository: okExpRepo,
        walletRepository: wallet,
        inventoryRepository: inventory,
        clockRepository: clock,
        achievementTracker: tracker,
      );

      final results = await Future.wait([
        okClaim(okExpRepo.pendingRewards.single),
        okClaim(okExpRepo.pendingRewards.single),
      ]);

      expect(results.where((r) => r != null && r.isSuccess).length, 1);
      expect(okExpRepo.pendingRewards, isEmpty);
      expect(okExpRepo.claimedExpeditionCount, 1);
      expect(
        wallet.transactions
            .where((t) => t.description == 'Hadiah ekspedisi Taman Kota')
            .length,
        1,
      );

      for (var i = 0; i < 2; i++) {
        petRepo.update(petRepo.byId('p1')!.copyWith(energy: 80));
        await StartExpeditionUseCase(
          expeditionRepository: okExpRepo,
          petRepository: petRepo,
          clockRepository: clock,
        )(petId: 'p1', destination: _taman);
        await okExpRepo.completeExpiredExpeditions(20 + i * 5);
        await okClaim(okExpRepo.pendingRewards.single);
      }

      expect(okExpRepo.claimedExpeditionCount, 3);
      expect(
        wallet.transactions.any(
          (t) => t.description == 'Pencapaian: Penjelajah' && t.amount == 30,
        ),
        isTrue,
      );
      tracker.dispose();
    });

    test('TC-20: full inventory converts Biskuit reward into +5 coins', () async {
      final storage = await _createCleanStorage();
      final clock = FakeClockRepository(10);
      final wallet = FakeWalletRepository(initialBalance: 100);
      final inventory = FakeInventoryRepository({'biskuit': 10});
      final expRepo = ExpeditionRepositoryImpl(
        service: _FixedItemExpeditionService(coins: 15, itemId: 'biskuit'),
        storage: storage,
      );
      final tracker = AchievementTracker(
        achievementRepository: AchievementRepositoryImpl(storage),
        walletRepository: wallet,
        clockRepository: clock,
      );
      final petRepo = FakePetRepository([
        Pet(
          id: 'p1',
          name: 'Mochi',
          hunger: 20,
          happiness: 80,
          energy: 80,
          age: 24,
        ),
      ]);

      await StartExpeditionUseCase(
        expeditionRepository: expRepo,
        petRepository: petRepo,
        clockRepository: clock,
      )(petId: 'p1', destination: _taman);
      await expRepo.completeExpiredExpeditions(14);

      final outcome = await ClaimRewardUseCase(
        expeditionRepository: expRepo,
        walletRepository: wallet,
        inventoryRepository: inventory,
        clockRepository: clock,
        achievementTracker: tracker,
      )(expRepo.pendingRewards.single);

      expect(outcome!.isSuccess, isTrue);
      expect(outcome.convertedFullBag, isTrue);
      expect(inventory.totalCount, 10);
      expect(wallet.balance, 120);
      expect(wallet.transactions.last.description, 'Hadiah (tas penuh)');
      expect(wallet.transactions.last.amount, 5);
      tracker.dispose();
    });

    test('TC-25: active expeditions, pending rewards, and achievements persist',
        () async {
      final storage = await _createCleanStorage();
      final clock = FakeClockRepository(12);
      final expRepo = ExpeditionRepositoryImpl(
        service: ExpeditionService(failureRate: 0, random: Random(42)),
        storage: storage,
      );
      final achRepo = AchievementRepositoryImpl(storage);
      final petRepo = FakePetRepository([
        Pet(
          id: 'p1',
          name: 'Mochi',
          hunger: 20,
          happiness: 80,
          energy: 80,
          age: 24,
        ),
        Pet(
          id: 'p2',
          name: 'Oyen',
          hunger: 20,
          happiness: 80,
          energy: 80,
          age: 24,
        ),
      ]);
      final start = StartExpeditionUseCase(
        expeditionRepository: expRepo,
        petRepository: petRepo,
        clockRepository: clock,
      );

      await start(petId: 'p1', destination: _taman);
      await expRepo.completeExpiredExpeditions(16);
      clock.setHour(14);
      await start(petId: 'p2', destination: _taman);
      await achRepo.unlock(AchievementId.sahabatPertama, 14);

      final restoredExpRepo = ExpeditionRepositoryImpl(
        service: ExpeditionService(failureRate: 0, random: Random(42)),
        storage: storage,
      );
      final restoredAchRepo = AchievementRepositoryImpl(storage);

      expect(restoredExpRepo.activeExpeditions.length, 1);
      expect(restoredExpRepo.activeExpeditions.single.remainingHours(16), 2);
      expect(restoredExpRepo.pendingRewards.length, 1);
      expect(restoredAchRepo.isUnlocked(AchievementId.sahabatPertama), isTrue);
      expect(
        restoredAchRepo.achievements
            .firstWhere((a) => a.id == AchievementId.sahabatPertama)
            .unlockedHour,
        14,
      );
    });
  });

  group('Module C Achievements & ViewModel', () {
    test('TC-22: Juragan unlocks once when balance reaches >= 300', () async {
      final storage = await _createCleanStorage();
      final clock = FakeClockRepository(5);
      final wallet = FakeWalletRepository(initialBalance: 290);
      final achRepo = AchievementRepositoryImpl(storage);
      final tracker = AchievementTracker(
        achievementRepository: achRepo,
        walletRepository: wallet,
        clockRepository: clock,
      );

      await wallet.addCoins(amount: 10, hour: 5, description: 'Main');
      await Future<void>.delayed(Duration.zero);

      expect(achRepo.isUnlocked(AchievementId.juragan), isTrue);
      expect(wallet.balance, 320);
      expect(tracker.currentBanner?.id, AchievementId.juragan);

      await wallet.addCoins(amount: -50, hour: 6, description: 'Beli');
      await wallet.addCoins(amount: 60, hour: 7, description: 'Hadiah');
      await Future<void>.delayed(Duration.zero);

      expect(
        wallet.transactions
            .where((t) => t.description == 'Pencapaian: Juragan')
            .length,
        1,
      );
      tracker.dispose();
    });

    test('Sahabat Pertama, Dokter Hewan, Keluarga Besar, and Tumbuh Dewasa',
        () async {
      final storage = await _createCleanStorage();
      final clock = FakeClockRepository(72);
      final wallet = FakeWalletRepository(initialBalance: 100);
      final achRepo = AchievementRepositoryImpl(storage);
      final tracker = AchievementTracker(
        achievementRepository: achRepo,
        walletRepository: wallet,
        clockRepository: clock,
      );

      await tracker.onFeedSuccess(wasSick: true, isNowSick: false);
      await tracker.onPetsUpdated([
        Pet(
          id: 'p1',
          name: 'A',
          hunger: 20,
          happiness: 80,
          energy: 80,
          age: 72,
          cp: 30,
        ),
        Pet(id: 'p2', name: 'B', hunger: 20, happiness: 80, energy: 80),
        Pet(id: 'p3', name: 'C', hunger: 20, happiness: 80, energy: 80),
      ]);

      expect(achRepo.isUnlocked(AchievementId.sahabatPertama), isTrue);
      expect(achRepo.isUnlocked(AchievementId.dokterHewan), isTrue);
      expect(achRepo.isUnlocked(AchievementId.keluargaBesar), isTrue);
      expect(achRepo.isUnlocked(AchievementId.tumbuhDewasa), isTrue);
      expect(wallet.balance, 215);
      tracker.dispose();
    });

    test('ExpeditionViewModel handles destination fetch failure', () async {
      final storage = await _createCleanStorage();
      final clock = FakeClockRepository(0);
      final petRepo = FakePetRepository([]);
      final expRepo = ExpeditionRepositoryImpl(
        service: ExpeditionService(failureRate: 1.0, random: Random(42)),
        storage: storage,
      );
      final tracker = AchievementTracker(
        achievementRepository: AchievementRepositoryImpl(storage),
        walletRepository: FakeWalletRepository(),
        clockRepository: clock,
      );
      final vm = ExpeditionViewModel(
        expeditionRepository: expRepo,
        petRepository: petRepo,
        clockRepository: clock,
        startExpedition: StartExpeditionUseCase(
          expeditionRepository: expRepo,
          petRepository: petRepo,
          clockRepository: clock,
        ),
        claimReward: ClaimRewardUseCase(
          expeditionRepository: expRepo,
          walletRepository: FakeWalletRepository(),
          inventoryRepository: FakeInventoryRepository(),
          clockRepository: clock,
          achievementTracker: tracker,
        ),
      );

      await vm.loadDestinations();

      expect(vm.isLoadingDestinations, isFalse);
      expect(vm.loadError, isNotNull);
      expect(vm.destinations, isEmpty);

      vm.dispose();
      tracker.dispose();
    });
  });
}