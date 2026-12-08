import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vp_afl3_group5/ui/navigation/game_shell_view_model.dart';

class _FakeWallet extends ChangeNotifier {
  int balance = 100;

  void add(int amount) {
    balance += amount;
    notifyListeners();
  }
}

class _FakeClock extends ChangeNotifier {
  int hour = 0;

  void tick() {
    hour++;
    notifyListeners();
  }
}

class _FakeAchievements extends ChangeNotifier {
  String? latestBanner;

  void unlock(String title) {
    latestBanner = title;
    notifyListeners();
  }

  void clear() {
    latestBanner = null;
    notifyListeners();
  }
}

void main() {
  group('GameShellViewModel', () {
    test('updates coins and hour reactively when fake sources notify', () {
      final wallet = _FakeWallet();
      final clock = _FakeClock();
      final vm = GameShellViewModel(
        walletListenable: wallet,
        readCoins: () => wallet.balance,
        clockListenable: clock,
        readHour: () => clock.hour,
      );

      var notifications = 0;
      vm.addListener(() => notifications++);

      expect(vm.coins, 100);
      expect(vm.hour, 0);

      wallet.add(25);
      clock.tick();

      expect(vm.coins, 125);
      expect(vm.hour, 1);
      expect(notifications, 2);

      vm.dispose();
    });

    test('shows and dismisses global achievement banner across tabs', () {
      final achievements = _FakeAchievements();
      final vm = GameShellViewModel(
        achievementListenable: achievements,
        readBanner: () => achievements.latestBanner,
        onDismissBanner: achievements.clear,
      );

      vm.selectTab(2);
      expect(vm.selectedTab, 2);
      expect(vm.achievementBanner, isNull);

      achievements.unlock('Sahabat Pertama (+10 koin)');
      expect(vm.achievementBanner, 'Sahabat Pertama (+10 koin)');

      vm.dismissAchievementBanner();
      expect(vm.achievementBanner, isNull);

      vm.dispose();
    });

    test('detaches listeners on dispose', () {
      final wallet = _FakeWallet();
      final vm = GameShellViewModel(
        walletListenable: wallet,
        readCoins: () => wallet.balance,
      );

      var notified = false;
      vm.addListener(() => notified = true);
      vm.dispose();

      wallet.add(50);
      expect(notified, isFalse);
    });
  });
}
