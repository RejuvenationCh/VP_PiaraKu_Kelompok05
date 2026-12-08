import 'package:flutter/material.dart';

import 'ui/achievements/achievement_screen.dart';
import 'ui/achievements/achievement_view_model.dart';
import 'ui/expeditions/expedition_screen.dart';
import 'ui/pets/pet_screen.dart';
import 'ui/shop/shop_screen.dart';
import 'ui/wallet/wallet_screen.dart';

void main() {
  runApp(const PiaraKuApp());
}

class PiaraKuApp extends StatelessWidget {
  const PiaraKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(title: 'PiaraKu', home: _GameHome());
  }
}

class _GameHome extends StatefulWidget {
  const _GameHome();

  @override
  State<_GameHome> createState() => _GameHomeState();
}

class _GameHomeState extends State<_GameHome> {
  // Replace these preview values with the shared wallet and clock state.
  static const _coins = 100;
  static const _hour = 0;

  final _achievementViewModel = AchievementViewModel();

  late final _screens = [
    const PetScreen(),
    const ShopScreen(),
    const ExpeditionScreen(),
    AchievementScreen(viewModel: _achievementViewModel),
  ];

  int _selectedTab = 0;

  @override
  void dispose() {
    _achievementViewModel.dispose();
    super.dispose();
  }

  void _openWallet() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => const WalletScreen(coins: _coins, hour: _hour),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PiaraKu'),
        actions: [
          ActionChip(
            avatar: const Icon(Icons.account_balance_wallet_outlined),
            label: const Text('$_coins koin'),
            tooltip: 'Buka Dompet',
            onPressed: _openWallet,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Center(child: Text('Jam $_hour')),
          ),
        ],
      ),
      body: _screens[_selectedTab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) {
          setState(() {
            _selectedTab = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.pets), label: 'Peliharaan'),
          NavigationDestination(icon: Icon(Icons.storefront), label: 'Toko'),
          NavigationDestination(icon: Icon(Icons.explore), label: 'Ekspedisi'),
          NavigationDestination(
            icon: Icon(Icons.emoji_events),
            label: 'Pencapaian',
          ),
        ],
      ),
    );
  }
}
