import 'dart:math';

import 'data/repositories/achievement_repository.dart';
import 'data/repositories/expedition_repository.dart';
import 'data/repositories/game_clock_repository.dart';
import 'data/repositories/inventory_repository.dart';
import 'data/repositories/inventory_repository_impl.dart';
import 'data/repositories/module_a_bridges.dart';
import 'data/repositories/pet_repository.dart';
import 'data/repositories/shop_repository.dart';
import 'data/repositories/shop_repository_impl.dart';
import 'data/repositories/wallet_repository_impl.dart';
import 'data/services/expedition_service.dart';
import 'data/services/shop_service.dart';
import 'data/services/storage_service.dart';
import 'domain/use_cases/achievement_tracker.dart';
import 'domain/use_cases/adopt_pet_use_case.dart';
import 'domain/use_cases/advance_time_use_case.dart';
import 'domain/use_cases/buy_item_use_case.dart';
import 'domain/use_cases/claim_reward_use_case.dart';
import 'domain/use_cases/feed_pet_use_case.dart';
import 'domain/use_cases/play_pet_use_case.dart';
import 'domain/use_cases/sell_item_use_case.dart';
import 'domain/use_cases/sleep_pet_use_case.dart';
import 'domain/use_cases/start_expedition_use_case.dart';
import 'ui/achievements/achievement_view_model.dart';
import 'ui/expeditions/expedition_view_model.dart';
import 'ui/navigation/game_shell_view_model.dart';
import 'ui/pets/pet_view_model.dart';
import 'ui/shop/shop_view_model.dart';
import 'ui/wallet/wallet_view_model.dart';

/// Assembles all singleton services, repositories, use-cases, and ViewModels
/// in one place (NFR-ARS-03, NFR-ARS-04).
class AppDependencies {
  AppDependencies._({
    required this.storageService,
    required this.shopService,
    required this.expeditionService,
    required this.petRepository,
    required this.clockRepository,
    required this.shopRepository,
    required this.inventoryRepository,
    required this.walletRepository,
    required this.expeditionRepository,
    required this.achievementRepository,
    required this.achievementTracker,
    required this.petViewModel,
    required this.shopViewModel,
    required this.walletViewModel,
    required this.expeditionViewModel,
    required this.achievementViewModel,
    required this.shellViewModel,
  });

  final StorageService storageService;
  final ShopService shopService;
  final ExpeditionService expeditionService;

  final PetRepository petRepository;
  final GameClockRepository clockRepository;
  final ShopRepository shopRepository;
  final InventoryRepository inventoryRepository;
  final WalletRepositoryImpl walletRepository;
  final ExpeditionRepository expeditionRepository;
  final AchievementRepository achievementRepository;
  final AchievementTracker achievementTracker;

  final PetViewModel petViewModel;
  final ShopViewModel shopViewModel;
  final WalletViewModel walletViewModel;
  final ExpeditionViewModel expeditionViewModel;
  final AchievementViewModel achievementViewModel;
  final GameShellViewModel shellViewModel;

  /// Creates the full dependency graph. Pass [failureRate] and [random]
  /// during tests or defense demos to force deterministic server behavior.
  static Future<AppDependencies> create({
    StorageService? storageService,
    double failureRate = 0.1,
    Random? random,
  }) async {
    final storage = storageService ?? await StorageService.create();
    final shopService = ShopService(failureRate: failureRate, random: random);
    final expeditionService = ExpeditionService(
      failureRate: failureRate,
      random: random,
    );

    // Singleton repositories (one owner per data slice, NFR-ARS-07).
    final petRepo = PetRepositoryImpl(storage);
    final clockRepo = GameClockRepositoryImpl(storage);
    final shopRepo = ShopRepositoryImpl(shopService: shopService);
    final inventoryRepo = InventoryRepositoryImpl(storage);
    final walletRepo = WalletRepositoryImpl(storage);
    final expeditionRepo = ExpeditionRepositoryImpl(
      service: expeditionService,
      storage: storage,
    );
    final achievementRepo = AchievementRepositoryImpl(storage);

    // Module C tracker & Module A bridges to shared singletons.
    final tracker = AchievementTracker(
      achievementRepository: achievementRepo,
      walletRepository: walletRepo,
      clockRepository: clockRepo,
    );
    final inventoryForA = ModuleAInventoryBridge(inventoryRepo);
    final expeditionForA = ModuleAExpeditionBridge(expeditionRepo);
    final trackerForA = ModuleAAchievementBridge(
      tracker: tracker,
      pets: petRepo,
    );

    // Module A use-cases & ViewModel.
    final advanceTime = AdvanceTimeUseCase(
      clock: clockRepo,
      pets: petRepo,
      wallet: walletRepo,
      expeditions: expeditionForA,
      tracker: trackerForA,
    );
    final feedPet = FeedPetUseCase(
      pets: petRepo,
      inventory: inventoryForA,
      clock: clockRepo,
      expeditions: expeditionForA,
      tracker: trackerForA,
    );
    final playPet = PlayPetUseCase(
      pets: petRepo,
      inventory: inventoryForA,
      wallet: walletRepo,
      clock: clockRepo,
      expeditions: expeditionForA,
      tracker: trackerForA,
    );
    final sleepPet = SleepPetUseCase(
      pets: petRepo,
      expeditions: expeditionForA,
      advanceTime: advanceTime,
    );
    final adoptPet = AdoptPetUseCase(
      pets: petRepo,
      wallet: walletRepo,
      clock: clockRepo,
      tracker: trackerForA,
    );
    final petViewModel = PetViewModel(
      pets: petRepo,
      clock: clockRepo,
      inventory: inventoryForA,
      expeditions: expeditionForA,
      feedPet: feedPet,
      playPet: playPet,
      sleepPet: sleepPet,
      advanceTime: advanceTime,
      adoptPet: adoptPet,
    );

    // Module B use-cases & ViewModels.
    final buyItem = BuyItemUseCase(
      shop: shopRepo,
      wallet: walletRepo,
      inventory: inventoryRepo,
      clock: clockRepo,
    );
    final sellItem = SellItemUseCase(
      wallet: walletRepo,
      inventory: inventoryRepo,
      clock: clockRepo,
    );
    final shopViewModel = ShopViewModel(
      shop: shopRepo,
      wallet: walletRepo,
      inventory: inventoryRepo,
      clock: clockRepo,
      buyItem: buyItem,
      sellItem: sellItem,
    );
    final walletViewModel = WalletViewModel(
      wallet: walletRepo,
      clock: clockRepo,
    );

    // Module C use-cases & ViewModels.
    final startExpedition = StartExpeditionUseCase(
      expeditionRepository: expeditionRepo,
      petRepository: petRepo,
      clockRepository: clockRepo,
    );
    final claimReward = ClaimRewardUseCase(
      expeditionRepository: expeditionRepo,
      walletRepository: walletRepo,
      inventoryRepository: inventoryRepo,
      clockRepository: clockRepo,
      achievementTracker: tracker,
    );
    final expeditionViewModel = ExpeditionViewModel(
      expeditionRepository: expeditionRepo,
      petRepository: petRepo,
      clockRepository: clockRepo,
      startExpedition: startExpedition,
      claimReward: claimReward,
    );
    final achievementViewModel = AchievementViewModel(
      achievementRepository: achievementRepo,
      achievementTracker: tracker,
    );

    // Shared navigation shell ViewModel (reactive coin chip, Jam n, UI-07 banner).
    final shellViewModel = GameShellViewModel(
      walletListenable: walletRepo,
      readCoins: () => walletRepo.balance,
      clockListenable: clockRepo,
      readHour: () => clockRepo.hour,
      achievementListenable: tracker,
      readBanner: () {
        final banner = tracker.currentBanner;
        if (banner == null) return null;
        return 'Pencapaian terbuka: ${banner.name} (+${banner.rewardCoins} koin)';
      },
      onDismissBanner: tracker.dismissBanner,
    );

    return AppDependencies._(
      storageService: storage,
      shopService: shopService,
      expeditionService: expeditionService,
      petRepository: petRepo,
      clockRepository: clockRepo,
      shopRepository: shopRepo,
      inventoryRepository: inventoryRepo,
      walletRepository: walletRepo,
      expeditionRepository: expeditionRepo,
      achievementRepository: achievementRepo,
      achievementTracker: tracker,
      petViewModel: petViewModel,
      shopViewModel: shopViewModel,
      walletViewModel: walletViewModel,
      expeditionViewModel: expeditionViewModel,
      achievementViewModel: achievementViewModel,
      shellViewModel: shellViewModel,
    );
  }

  void dispose() {
    shellViewModel.dispose();
    petViewModel.dispose();
    shopViewModel.dispose();
    walletViewModel.dispose();
    expeditionViewModel.dispose();
    achievementViewModel.dispose();
    achievementTracker.dispose();
  }
}
