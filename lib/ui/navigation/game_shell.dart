import 'package:flutter/material.dart';

import '../shop/shop_screen.dart';
import '../wallet/wallet_screen.dart';
import 'game_shell_view_model.dart';

/// Main 4-tab navigation shell with reactive coin chip, hour display,
/// and global achievement banner (Section 3.1, UI-07, NFR-ARS-02).
class GameShell extends StatelessWidget {
  const GameShell({
    super.key,
    required this.viewModel,
    this.screens = const [
      Center(child: Text('Belum ada layar peliharaan.')),
      ShopScreen(),
      Center(child: Text('Belum ada layar ekspedisi.')),
      Center(child: Text('Belum ada layar pencapaian.')),
    ],
    this.walletBuilder,
  });

  final GameShellViewModel viewModel;
  final List<Widget> screens;
  final WidgetBuilder? walletBuilder;

  void _openWallet(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder:
            walletBuilder ??
            (context) => ListenableBuilder(
              listenable: viewModel,
              builder: (context, _) =>
                  WalletScreen(coins: viewModel.coins, hour: viewModel.hour),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final bannerText = viewModel.achievementBanner;
        return Scaffold(
          appBar: AppBar(
            title: const Text('PiaraKu'),
            actions: [
              ActionChip(
                avatar: const Icon(Icons.account_balance_wallet_outlined),
                label: Text('${viewModel.coins} koin'),
                tooltip: 'Buka Dompet',
                onPressed: () => _openWallet(context),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Center(child: Text('Jam ${viewModel.hour}')),
              ),
            ],
          ),
          body: Column(
            children: [
              if (bannerText != null)
                MaterialBanner(
                  leading: const Icon(Icons.emoji_events_outlined),
                  content: Text(bannerText),
                  actions: [
                    TextButton(
                      onPressed: viewModel.dismissAchievementBanner,
                      child: const Text('Tutup'),
                    ),
                  ],
                ),
              Expanded(child: screens[viewModel.selectedTab]),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: viewModel.selectedTab,
            onDestinationSelected: viewModel.selectTab,
            destinations: const [
              NavigationDestination(icon: Icon(Icons.pets), label: 'Peliharaan'),
              NavigationDestination(icon: Icon(Icons.storefront), label: 'Toko'),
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
