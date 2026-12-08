import 'package:flutter/material.dart';

import 'wallet_view_model.dart';

/// UI-04: Displays coin balance and up to 20 most recent transactions
/// (newest first). Knows only WalletViewModel (NFR-ARS-02).
class WalletScreen extends StatelessWidget {
  const WalletScreen({
    super.key,
    this.viewModel,
    this.coins = 100,
    this.hour = 0,
  });

  final WalletViewModel? viewModel;
  final int coins;
  final int hour;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm == null) {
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

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final recent = vm.recent;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Dompet'),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Center(child: Text('Jam ${vm.hour}')),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Saldo: ${vm.balance} koin',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Riwayat Transaksi (maks 20 terbaru)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (recent.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('Belum ada transaksi.'),
                )
              else
                for (final tx in recent)
                  Card(
                    child: ListTile(
                      title: Text(tx.description),
                      subtitle: Text('Jam ${tx.hour}'),
                      trailing: Text(
                        tx.amount >= 0 ? '+${tx.amount}' : '${tx.amount}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: tx.amount >= 0 ? Colors.green : Colors.red,
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}
