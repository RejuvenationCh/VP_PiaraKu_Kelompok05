import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vp_afl3_group5/data/repositories/game_clock_repository.dart';
import 'package:vp_afl3_group5/data/repositories/achievement_repository.dart';
import 'package:vp_afl3_group5/data/services/storage_service.dart';
import 'package:vp_afl3_group5/domain/models/achievement.dart';
import 'package:vp_afl3_group5/domain/repositories/wallet_repository.dart';
import 'package:vp_afl3_group5/domain/rules/game_rules.dart';
import 'package:vp_afl3_group5/domain/use_cases/achievement_tracker.dart';
import 'package:vp_afl3_group5/ui/achievements/achievement_screen.dart';
import 'package:vp_afl3_group5/ui/achievements/achievement_view_model.dart';

class _FakeClock extends ChangeNotifier implements GameClockRepository {
  @override
  int get hour => 0;

  @override
  int get currentHour => hour;

  @override
  int get day => GameRules.dayOf(hour);

  @override
  Future<int> advanceOneHour() async => 1;
}

class _FakeWallet extends ChangeNotifier implements WalletRepository {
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

void main() {
  testWidgets(
    'Shows six locked achievements and displays an unlock at Hour 0',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final storage = await StorageService.create();
      final repo = AchievementRepositoryImpl(storage);
      final tracker = AchievementTracker(
        achievementRepository: repo,
        walletRepository: _FakeWallet(),
        clockRepository: _FakeClock(),
      );
      final viewModel = AchievementViewModel(
        achievementRepository: repo,
        achievementTracker: tracker,
      );

      addTearDown(() {
        viewModel.dispose();
        tracker.dispose();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AchievementScreen(viewModel: viewModel)),
        ),
      );

      for (final achievement in AchievementCatalog.defaults) {
        expect(find.text(achievement.name), findsOneWidget);
      }
      expect(find.textContaining('Terkunci'), findsNWidgets(6));

      await repo.unlock(AchievementId.sahabatPertama, 0);
      await tester.pump();

      expect(find.textContaining('Terbuka pada Jam 0'), findsOneWidget);
      expect(find.textContaining('Terkunci'), findsNWidgets(5));
    },
  );
}