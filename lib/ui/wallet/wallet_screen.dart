import 'package:flutter/material.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key, required this.coins, required this.hour});

  final int coins;
  final int hour;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dompet'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(child: Text('Jam $hour')),
          ),
        ],
      ),
      body: Center(child: Text('Saldo: $coins koin')),
    );
  }
}
