import 'package:flutter/material.dart';

import '../../../state/app_state.dart';
import '../../../models.dart';
import '../../../widgets/summary_card.dart';
import '../../../data/mock_data.dart';
import '../../../router.dart';

class StoragePage extends StatelessWidget {
  const StoragePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        final s = appState.currentStorage;
        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Info Penyimpanan'),
              bottom: TabBar(
                indicatorColor: Colors.white,
                indicatorWeight: 3,
                labelColor: Colors.white, // Warna teks tab yang dipilih
                unselectedLabelColor: Colors.white. withOpacity(0.7), // Warna teks tab yang tidak dipilih
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
                tabs: const [
                  Tab(text: 'Ringkasan'),
                  Tab(text: 'Stok Riwayat'),
                  Tab(text: 'Riwayat Request'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _buildSummary(context, s),
                _buildHistory(context),
                _buildRequestHistory(context),
              ],
            ),
            floatingActionButton: FloatingActionButton. extended(
              onPressed: () => Navigator.pushNamed(context, AppRouter.requestForm),
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Buat Request Kebutuhan'),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSummary(BuildContext context, Storage s) {
    final isWide = MediaQuery.of(context). size.width >= 900;
    final count = isWide ? 2 : 1;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: GridView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: count,
          mainAxisExtent: 92,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        children: [
          SummaryCard(
            title: 'Ayam Tersisa',
            value: '${s.ayamEkor} ekor',
            icon: Icons.pets,
            color: Colors.teal,
          ),
          SummaryCard(
            title: 'Pakan',
            value: '${s. pakanKg. toStringAsFixed(1)} kg',
            icon: Icons.local_dining,
            color: Colors.brown,
          ),
          SummaryCard(
            title: 'Air',
            value: '${s.airL. toStringAsFixed(1)} L',
            icon: Icons.water_drop,
            color: Colors.blue,
          ),
          SummaryCard(
            title: 'Vitamin',
            value: '${s.vitaminBotol} botol',
            icon: Icons.medication_liquid,
            color: Colors.purple,
          ),
        ],
      ),
    );
  }

  Widget _buildHistory(BuildContext context) {
    final items = appState.storageHistory;
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemBuilder: (_, i) {
        final h = items[i];
        return ListTile(
          leading: CircleAvatar(
            child: Text('${i + 1}'),
          ),
          title: Text(formatDate(h.timestamp)),
          subtitle: Text(
              'Ayam: ${h.ayamEkor} ekor • Pakan: ${h.pakanKg.toStringAsFixed(1)} kg • Air: ${h.airL.toStringAsFixed(1)} L • Vitamin: ${h.vitaminBotol} botol'),
          trailing: h.note. isNotEmpty ?  Text(h.note) : null,
        );
      },
      separatorBuilder: (_, __) => const Divider(height: 0),
      itemCount: items. length,
    );
  }

  Widget _buildRequestHistory(BuildContext context) {
    final archived = appState.archivedRequests;
    if (archived.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.history, size: 48, color: Colors.grey),
            SizedBox(height: 12),
            Text('Belum ada request yang selesai / dibatalkan'),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemBuilder: (_, i) {
        final r = archived[i];
        final statusColor = _statusColor(r.status);
        final equipmentText =
            r.equipmentName != null ? ' • ${r.equipmentName}' : '';
        return ListTile(
          leading: Icon(Icons.receipt_long, color: statusColor),
          title: Text(
              '${_typeText(r.type)}$equipmentText • ${r.quantity} ${r.unit}',
              style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(
              'Tanggal: ${formatDate(r.date)} • Catatan: ${r.note. isEmpty ? "-" : r.note}'),
          trailing: Chip(
            label: Text(_statusText(r.status)),
            backgroundColor: statusColor. withOpacity(0.12),
            labelStyle: TextStyle(color: statusColor),
          ),
        );
      },
      separatorBuilder: (_, __) => const Divider(height: 0),
      itemCount: archived. length,
    );
  }

  Color _statusColor(RequestStatus s) {
    return switch (s) {
      RequestStatus.menunggu => Colors.orange,
      RequestStatus.diproses => Colors.amber,
      RequestStatus. dikirim => Colors.blue,
      RequestStatus.selesai => Colors.green,
      RequestStatus.dibatalkan => Colors.red,
    };
  }

  String _statusText(RequestStatus s) {
    return switch (s) {
      RequestStatus.menunggu => 'Menunggu',
      RequestStatus.diproses => 'Diproses',
      RequestStatus. dikirim => 'Dikirim',
      RequestStatus. selesai => 'Selesai',
      RequestStatus. dibatalkan => 'Dibatalkan',
    };
  }

  String _typeText(RequestType t) {
    return switch (t) {
      RequestType.pakan => 'Pakan',
      RequestType.vitamin => 'Vitamin',
      RequestType.obat => 'Obat',
      RequestType.peralatan => 'Peralatan',
    };
  }
}