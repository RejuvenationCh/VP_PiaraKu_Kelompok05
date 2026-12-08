import 'package:flutter/material.dart';

import 'dependencies.dart';
import 'ui/navigation/game_shell.dart';
import 'ui/navigation/game_shell_view_model.dart';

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
      widget.shellViewModel ?? (_ownedViewModel ??= GameShellViewModel());

  @override
  void dispose() {
    _ownedViewModel?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PiaraKu',
      home: GameShell(viewModel: _shellViewModel),
    );
  }
}
