import 'package:flutter/material.dart';

import '../../domain/models/item.dart';
import 'shop_view_model.dart';

/// UI-03: Shop catalog (loading, error + Retry, qty 1-5, Buy) and Inventory
/// with capacity "x/10" and Sell button. Knows only ShopViewModel (NFR-ARS-02).
class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key, this.viewModel});

  final ShopViewModel? viewModel;

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  @override
  void initState() {
    super.initState();
    final vm = widget.viewModel;
    if (vm != null) {
      vm.addListener(_handleActionMessage);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        vm.loadCatalogIfNeeded();
      });
    }
  }

  @override
  void dispose() {
    widget.viewModel?.removeListener(_handleActionMessage);
    super.dispose();
  }

  void _handleActionMessage() {
    final vm = widget.viewModel;
    final message = vm?.actionMessage;
    if (vm == null || message == null || !mounted) return;
    vm.clearActionMessage();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _effectLabel(Item item) {
    final parts = <String>[];
    if (item.hungerDelta != 0) parts.add('Lapar ${item.hungerDelta}');
    if (item.happinessDelta != 0) parts.add('Senang +${item.happinessDelta}');
    if (item.energyDelta != 0) parts.add('Energi +${item.energyDelta}');
    if (item.type == ItemType.toy) {
      return 'Main +25 Senang (maks 1)';
    }
    return parts.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    if (vm == null) {
      return const Center(child: Text('Belum ada layar toko.'));
    }

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Katalog Toko', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (vm.isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (vm.loadError != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(vm.loadError!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: vm.loadCatalog,
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),
              )
            else
              for (final item in vm.catalog)
                Card(
                  child: ListTile(
                    title: Text('${item.name} (${item.price} koin)'),
                    subtitle: Text(_effectLabel(item)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DropdownButton<int>(
                          value: vm.quantityOf(item.id),
                          onChanged: vm.isBuying
                              ? null
                              : (value) {
                                  if (value != null) {
                                    vm.setQuantity(item.id, value);
                                  }
                                },
                          items: [
                            for (final qty in vm.quantityOptions)
                              DropdownMenuItem(value: qty, child: Text('$qty')),
                          ],
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: vm.isBuying ? null : () => vm.buy(item),
                          child: vm.buyingId == item.id
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Beli'),
                        ),
                      ],
                    ),
                  ),
                ),
            const SizedBox(height: 20),
            Text(
              'Tas (${vm.bagCount}/${vm.bagCapacity})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (vm.inventory.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Tas kosong.'),
              )
            else
              for (final entry in vm.inventory)
                Card(
                  child: ListTile(
                    title: Text('${entry.item.name} ×${entry.count}'),
                    subtitle: Text(_effectLabel(entry.item)),
                    trailing: OutlinedButton(
                      onPressed: () => vm.sell(entry.item.id),
                      child: Text('Jual (+${entry.sellPrice})'),
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}
