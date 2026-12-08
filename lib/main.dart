import 'package:flutter/material.dart';

import 'data/repositories/GameClockRepository.dart';
import 'data/repositories/PetRepository.dart';
import 'data/repositories/achievement_repository.dart';
import 'data/repositories/expedition_repository.dart';
import 'data/repositories/inventory_repository.dart';
import 'data/services/expedition_service.dart';
import 'data/services/storage_service.dart';
import 'domain/models/pet.dart';
import 'domain/repositories/wallet_repository.dart';
import 'domain/rules/game_rules.dart';
import 'domain/use_cases/achievement_tracker.dart';
import 'domain/use_cases/claim_reward_use_case.dart';
import 'domain/use_cases/start_expedition_use_case.dart';
import 'ui/achievements/achievement_banner.dart';
import 'ui/achievements/achievement_screen.dart';
import 'ui/achievements/achievement_view_model.dart';
import 'ui/expeditions/expedition_screen.dart';
import 'ui/expeditions/expedition_view_model.dart';
import 'ui/pets/pet_screen.dart';
import 'ui/shop/shop_screen.dart';
import 'ui/wallet/wallet_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await StorageService.create();
  runApp(PiaraKuApp(storage: storage));
}

class PiaraKuApp extends StatelessWidget {
  const PiaraKuApp({super.key, this.storage});

  final StorageService? storage;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PiaraKu',
      home: _GameHome(storage: storage),
    );
  }
}

class _GameHome extends StatefulWidget {
  const _GameHome({this.storage});

  final StorageService? storage;

  @override
  State<_GameHome> createState() => _GameHomeState();
}

class _GameHomeState extends State<_GameHome> {
  late final StorageService _storage;
  late final GameClockRepository _clock;
  late final PetRepository _pets;
  late final WalletRepository _wallet;
  late final InventoryRepository _inventory;
  late final ExpeditionRepository _expeditions;
  late final AchievementRepository _achievements;
  late final AchievementTracker _tracker;
  late final ExpeditionViewModel _expeditionViewModel;
  late final AchievementViewModel _achievementViewModel;

  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _storage = widget.storage ?? _MemoryStorageService();
    _clock = _PreviewClockRepository();
    _pets = _PreviewPetRepository();
    _wallet = _PreviewWalletRepository();
    _inventory = _PreviewInventoryRepository();
    _expeditions = ExpeditionRepositoryImpl(
      service: ExpeditionService(),
      storage: _storage,
    );
    _achievements = AchievementRepositoryImpl(_storage);
    _tracker = AchievementTracker(
      achievementRepository: _achievements,
      walletRepository: _wallet,
      clockRepository: _clock,
    );
    _expeditionViewModel = ExpeditionViewModel(
      expeditionRepository: _expeditions,
      petRepository: _pets,
      clockRepository: _clock,
      startExpedition: StartExpeditionUseCase(
        expeditionRepository: _expeditions,
        petRepository: _pets,
        clockRepository: _clock,
      ),
      claimReward: ClaimRewardUseCase(
        expeditionRepository: _expeditions,
        walletRepository: _wallet,
        inventoryRepository: _inventory,
        clockRepository: _clock,
        achievementTracker: _tracker,
      ),
    );
    _achievementViewModel = AchievementViewModel(
      achievementRepository: _achievements,
      achievementTracker: _tracker,
    );
  }

  @override
  void dispose() {
    _expeditionViewModel.dispose();
    _achievementViewModel.dispose();
    _tracker.dispose();
    super.dispose();
  }

  void _openWallet() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) =>
            WalletScreen(coins: _wallet.balance, hour: _clock.hour),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      const PetScreen(),
      const ShopScreen(),
      ExpeditionScreen(viewModel: _expeditionViewModel),
      AchievementScreen(viewModel: _achievementViewModel),
    ];

    return ListenableBuilder(
      listenable: Listenable.merge([_wallet, _clock]),
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('PiaraKu'),
            actions: [
              ActionChip(
                avatar: const Icon(Icons.account_balance_wallet_outlined),
                label: Text('${_wallet.balance} koin'),
                tooltip: 'Buka Dompet',
                onPressed: _openWallet,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Center(child: Text('Jam ${_clock.hour}')),
              ),
            ],
          ),
          body: AchievementBanner(
            viewModel: _achievementViewModel,
            child: screens[_selectedTab],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedTab,
            onDestinationSelected: (index) {
              setState(() {
                _selectedTab = index;
              });
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.pets),
                label: 'Peliharaan',
              ),
              NavigationDestination(
                icon: Icon(Icons.storefront),
                label: 'Toko',
              ),
              NavigationDestination(
                icon: Icon(Icons.explore),
                label: 'Ekspedisi',
              ),
              NavigationDestination(
                icon: Icon(Icons.emoji_events),
                label: 'Pencapaian',
              ),
            ],
          ),
        );
      },
    );
  }
}

// Temporary preview stubs for Modules A & B until branches are merged.
class _PreviewClockRepository extends ChangeNotifier
    implements GameClockRepository {
  int _hour = GameRules.initialHour;

  @override
  int get hour => _hour;

  @override
  int get day => GameRules.dayOf(_hour);

  @override
  Future<int> advanceOneHour() async {
    _hour++;
    notifyListeners();
    return _hour;
  }
}

class _PreviewPetRepository extends ChangeNotifier implements PetRepository {
  List<Pet> _pets = [
    Pet(
      id: 'p1',
      name: 'Mochi',
      hunger: GameRules.initialHunger,
      happiness: GameRules.initialHappiness,
      energy: GameRules.initialEnergy,
      age: GameRules.teenAge,
    ),
  ];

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

class _PreviewWalletRepository extends ChangeNotifier
    implements WalletRepository {
  int _balance = GameRules.initialCoins;

  @override
  int get balance => _balance;

  @override
  Future<void> addCoins({
    required int amount,
    required int hour,
    required String description,
  }) async {
    _balance += amount;
    notifyListeners();
  }
}

class _PreviewInventoryRepository extends ChangeNotifier
    implements InventoryRepository {
  final Map<String, int> _items = {'biskuit': 2};

  @override
  Map<String, int> get items => Map.unmodifiable(_items);

  @override
  int get totalCount => _items.values.fold(0, (a, b) => a + b);

  @override
  int countOf(String itemId) => _items[itemId] ?? 0;

  @override
  Future<void> add(String itemId, [int quantity = 1]) async {
    _items[itemId] = (_items[itemId] ?? 0) + quantity;
    notifyListeners();
  }

  @override
  Future<bool> remove(String itemId) async {
    final current = _items[itemId] ?? 0;
    if (current <= 0) return false;
    if (current == 1) {
      _items.remove(itemId);
    } else {
      _items[itemId] = current - 1;
    }
    notifyListeners();
    return true;
  }

  @override
  int purchasedOn(int day, String itemId) => 0;

  @override
  Future<void> recordPurchase(int day, String itemId, int quantity) async {}
}

class _MemoryStorageService implements StorageService {
  final Map<String, Object> _data = {};

  @override
  int? getInt(String key) => _data[key] as int?;

  @override
  Future<bool> setInt(String key, int value) async {
    _data[key] = value;
    return true;
  }

  @override
  bool? getBool(String key) => _data[key] as bool?;

  @override
  Future<bool> setBool(String key, bool value) async {
    _data[key] = value;
    return true;
  }

  @override
  Map<String, dynamic>? getJsonMap(String key) =>
      _data[key] as Map<String, dynamic>?;

  @override
  Future<bool> setJsonMap(String key, Map<String, dynamic> value) async {
    _data[key] = value;
    return true;
  }

  @override
  List<Map<String, dynamic>>? getJsonList(String key) =>
      _data[key] as List<Map<String, dynamic>>?;

  @override
  Future<bool> setJsonList(
    String key,
    List<Map<String, dynamic>> value,
  ) async {
    _data[key] = value;
    return true;
  }

  @override
  Future<bool> remove(String key) async {
    _data.remove(key);
    return true;
  }

  @override
  Future<bool> clearAll() async {
    _data.clear();
    return true;
  }
}