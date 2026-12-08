import 'package:flutter/foundation.dart';

import '../../domain/rules/game_rules.dart';

/// Single ViewModel for the app shell (NFR-ARS-02).
/// Listens to shared clock, wallet, and achievement sources so coins, hour,
/// and the global achievement banner (UI-07) stay in sync on every tab.
class GameShellViewModel extends ChangeNotifier {
  GameShellViewModel({
    this._walletListenable,
    this._readCoins,
    this._clockListenable,
    this._readHour,
    this._achievementListenable,
    this._readBanner,
    this._onDismissBanner,
  }) {
    _walletListenable?.addListener(_onSourceChanged);
    _clockListenable?.addListener(_onSourceChanged);
    _achievementListenable?.addListener(_onSourceChanged);
  }

  final Listenable? _walletListenable;
  final int Function()? _readCoins;
  final Listenable? _clockListenable;
  final int Function()? _readHour;
  final Listenable? _achievementListenable;
  final String? Function()? _readBanner;
  final VoidCallback? _onDismissBanner;

  int _selectedTab = 0;
  String? _manualBanner;

  int get selectedTab => _selectedTab;

  int get coins => _readCoins?.call() ?? GameRules.initialCoins;

  int get hour => _readHour?.call() ?? GameRules.initialHour;

  String? get achievementBanner => _readBanner?.call() ?? _manualBanner;

  void selectTab(int index) {
    if (_selectedTab == index) return;
    _selectedTab = index;
    notifyListeners();
  }

  void showAchievementBanner(String message) {
    _manualBanner = message;
    notifyListeners();
  }

  void dismissAchievementBanner() {
    _manualBanner = null;
    _onDismissBanner?.call();
    notifyListeners();
  }

  void _onSourceChanged() {
    notifyListeners();
  }

  @override
  void dispose() {
    _walletListenable?.removeListener(_onSourceChanged);
    _clockListenable?.removeListener(_onSourceChanged);
    _achievementListenable?.removeListener(_onSourceChanged);
    super.dispose();
  }
}
