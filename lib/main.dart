import 'package:flutter/material.dart';

import 'dependencies.dart';
import 'ui/achievements/achievement_screen.dart';
import 'ui/expeditions/expedition_screen.dart';
import 'ui/navigation/game_shell.dart';
import 'ui/navigation/game_shell_view_model.dart';
import 'ui/pets/pet_screen.dart';
import 'ui/shop/shop_screen.dart';
import 'ui/wallet/wallet_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dependencies = await AppDependencies.create();
  runApp(PiaraKuApp(dependencies: dependencies));
}

class PiaraKuApp extends StatefulWidget {
  const PiaraKuApp({super.key, this.dependencies, this.shellViewModel});

  final AppDependencies? dependencies;
  final GameShellViewModel? shellViewModel;

  @override
  State<PiaraKuApp> createState() => _PiaraKuAppState();
}

class _PiaraKuAppState extends State<PiaraKuApp> {
  GameShellViewModel? _ownedViewModel;

  GameShellViewModel get _shellViewModel =>
      widget.shellViewModel ??
      widget.dependencies?.shellViewModel ??
      (_ownedViewModel ??= GameShellViewModel());

  @override
  void dispose() {
    _ownedViewModel?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deps = widget.dependencies;
    if (deps == null) {
      return MaterialApp(
        title: 'PiaraKu',
        home: GameShell(viewModel: _shellViewModel),
      );
    }

    return MaterialApp(
      title: 'PiaraKu',
      home: GameShell(
        viewModel: _shellViewModel,
        screens: [
          PetScreen(viewModel: deps.petViewModel),
          ShopScreen(viewModel: deps.shopViewModel),
          ExpeditionScreen(viewModel: deps.expeditionViewModel),
          AchievementScreen(viewModel: deps.achievementViewModel),
        ],
        walletBuilder: (_) => WalletScreen(viewModel: deps.walletViewModel),
      ),
    );
  }
}
