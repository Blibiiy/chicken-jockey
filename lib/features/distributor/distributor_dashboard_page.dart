import 'package:flutter/material.dart';

import '../../state/distributor_state.dart';
import '../../widgets/header_greeting.dart';

class DistributorDashboardPage extends StatelessWidget {
  const DistributorDashboardPage({super. key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context). textTheme;
    final scheme = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: distributorState,
      builder: (context, _) => Scaffold(
        body: Column(
          children: [
            // Header Greeting (reuse dari peternak dengan nama penyetor)
            HeaderGreeting(
              onBellTap: () => _openNotifications(context),
              farmerName: 'Admin Penyetor', // Ganti dengan nama penyetor
              farmerInitials: 'AP',
              customSubtitle: _buildSubtitle(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Statistik Cepat
                    Text('Statistik Cepat',
                        style: t.titleLarge?. copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth >= 900;
                        return GridView(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: isWide ? 3 : 1,
                            mainAxisExtent: 100,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          children: [
                            _StatCard(
                              title: 'Total Peternak Aktif',
                              value: '${distributorState.totalPeternakAktif}',
                              icon: Icons.people,
                              color: Colors.blue,
                            ),
                            _StatCard(
                              title: 'Stok Pakan',
                              value:
                                  '${distributorState.totalStokPakan. toStringAsFixed(0)} kg',
                              icon: Icons. local_dining,
                              color: Colors. orange,
                            ),
                            _StatCard(
                              title: 'Stok Bibit',
                              value:
                                  '${distributorState.totalStokBibit. toStringAsFixed(0)} ekor',
                              icon: Icons.egg,
                              color: Colors. green,
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    // Notifikasi Box
                    Card(
                      color: scheme.tertiaryContainer,
                      child: ListTile(
                        leading: Icon(Icons.notifications,
                            color: scheme.onTertiaryContainer),
                        title: Text(
                          '${distributorState.totalRequestBaru} Request Baru dari Peternak',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: scheme. onTertiaryContainer,
                          ),
                        ),
                        subtitle: Text('Segera proses permintaan kebutuhan',
                            style: TextStyle(color: scheme.onTertiaryContainer)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _buildSubtitle() {
    // Custom subtitle untuk penyetor
    final totalPeternak = distributorState.totalPeternakAktif;
    return '$totalPeternak Peternak Aktif';
  }

  void _openNotifications(BuildContext context) {
    // Notifikasi penyetor (bisa disesuaikan)
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.orange. withOpacity(0.12),
                  child: const Icon(Icons.notifications, color: Colors.orange),
                ),
                title: const Text('Request Kebutuhan',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(
                    '${distributorState.totalRequestBaru} request baru dari peternak'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this. value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: color. withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(12),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(title,
                      style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  const SizedBox(height: 4),
                  Text(value,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}