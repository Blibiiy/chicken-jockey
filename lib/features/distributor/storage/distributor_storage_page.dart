import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../state/distributor_state.dart';
import '../../../models.dart';
import 'storage_form_dialog.dart';

class DistributorStoragePage extends StatelessWidget {
  const DistributorStoragePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: distributorState,
      builder: (context, _) {
        final items = distributorState.storageItems;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Kelola Storage'),
          ),
          floatingActionButton: FloatingActionButton. extended(
            onPressed: () => _showAddDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Tambah Stok'),
          ),
          body: items.isEmpty
              ? _emptyState(context)
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                  itemBuilder: (_, i) => _StorageItemCard(item: items[i]),
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemCount: items.length,
                ),
        );
      },
    );
  }

  Widget _emptyState(BuildContext context) {
    final scheme = Theme.of(context). colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inventory_2_outlined, size: 64, color: scheme. outline),
          const SizedBox(height: 16),
          Text('Belum ada item di storage',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Tekan tombol "Tambah Stok" untuk menambah item',
              style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const StorageFormDialog(),
    );
  }
}

class _StorageItemCard extends StatelessWidget {
  final StorageItem item;
  const _StorageItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme. of(context).colorScheme;
    final typeColor = _getTypeColor(item.type);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: typeColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Icon(_getTypeIcon(item.type), color: typeColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment. start,
                    children: [
                      Text(
                        item.nama,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight. w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _typeText(item.type),
                        style: TextStyle(
                          fontSize: 12,
                          color: typeColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton(
                  icon: const Icon(Icons.more_vert),
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 18),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, size: 18),
                          SizedBox(width: 8),
                          Text('Hapus'),
                        ],
                      ),
                    ),
                  ],
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showEditDialog(context, item);
                    } else if (value == 'delete') {
                      _confirmDelete(context, item);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 0),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _InfoColumn(
                    label: 'Jumlah Stok',
                    value: '${item.jumlah. toStringAsFixed(0)} ${item.unit}',
                  ),
                ),
                Expanded(
                  child: _InfoColumn(
                    label: 'Terakhir Update',
                    value: DateFormat('dd MMM yyyy'). format(item.lastUpdate),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getTypeColor(StorageItemType type) {
    return switch (type) {
      StorageItemType.pakan => Colors. brown,
      StorageItemType. bibit => Colors.amber,
      StorageItemType. vitamin => Colors.purple,
      StorageItemType. obat => Colors.red,
      StorageItemType. peralatan => Colors.blue,
    };
  }

  IconData _getTypeIcon(StorageItemType type) {
    return switch (type) {
      StorageItemType.pakan => Icons.local_dining,
      StorageItemType.bibit => Icons.egg,
      StorageItemType. vitamin => Icons.medication_liquid,
      StorageItemType. obat => Icons.medical_services,
      StorageItemType.peralatan => Icons. construction,
    };
  }

  String _typeText(StorageItemType t) {
    return switch (t) {
      StorageItemType.pakan => 'Pakan',
      StorageItemType.bibit => 'Bibit',
      StorageItemType.vitamin => 'Vitamin',
      StorageItemType.obat => 'Obat',
      StorageItemType.peralatan => 'Peralatan',
    };
  }

  void _showEditDialog(BuildContext context, StorageItem item) {
    showDialog(
      context: context,
      builder: (_) => StorageFormDialog(item: item),
    );
  }

  void _confirmDelete(BuildContext context, StorageItem item) async {
    final confirm = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Hapus Item? '),
            content: Text('Item "${item.nama}" akan dihapus dari storage.  Lanjutkan?'),
            actions: [
              TextButton(
                onPressed: () => Navigator. pop(context, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Hapus'),
              ),
            ],
          ),
        ) ??
        false;

    if (confirm) {
      distributorState.deleteStorageItem(item);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Item dihapus dari storage')),
        );
      }
    }
  }
}

class _InfoColumn extends StatelessWidget {
  final String label;
  final String value;

  const _InfoColumn({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.black54,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}