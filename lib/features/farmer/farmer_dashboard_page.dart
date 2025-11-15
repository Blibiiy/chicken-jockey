import 'package:flutter/material.dart';

import '../../widgets/header_greeting.dart';
import '../../state/app_state.dart';
import '../../data/mock_data.dart';
import '../../widgets/summary_stats_card.dart';
import '../../widgets/ops_overview_card.dart';

class FarmerDashboardPage extends StatelessWidget {
  const FarmerDashboardPage({super.key, this.onNavigateToTab});
  final void Function(int index)? onNavigateToTab;

  void _openNotifications(BuildContext context) {
    final notes = appState.getNotifications(markAsRead: true);
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemBuilder: (_, i) {
            final n = notes[i];
            final icon = switch (n.type) {
              NotificationType.schedule => Icons.event,
              NotificationType.request => Icons.mark_email_read_outlined,
              NotificationType.reminder => Icons.alarm,
            };
            final color = switch (n.type) {
              NotificationType.schedule => Colors.blue,
              NotificationType.request => Colors.green,
              NotificationType.reminder => Colors.orange,
            };
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: color.withOpacity(0.12),
                child: Icon(icon, color: color),
              ),
              title: Text(n.title, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(n.message),
            );
          },
          separatorBuilder: (_, __) => const Divider(height: 0),
          itemCount: notes.length,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) => Scaffold(
        body: Column(
          children: [
            HeaderGreeting(onBellTap: () => _openNotifications(context)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    SummaryStatsCard(
                      ayamMati: appState.totalAyamMati,
                      pakanKg: appState.totalPakanUsedKg,
                      airL: appState.totalAirUsedL,
                      vitaminBotol: appState.totalVitaminUsedBotol,
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.agriculture, color: scheme.primary),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Info Gelombang Ternak',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 24,
                                    runSpacing: 8,
                                    children: [
                                      _kv('Tanggal Bibit Masuk', formatDate(appState.batch.bibitMasuk)),
                                      _kv('Estimasi Panen', formatDate(appState.batch.estimasiPanen)),
                                      _kv('Jumlah Ayam Saat Ini', '${appState.batch.jumlahSaatIni} ekor'),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const OpsOverviewCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(k,
            style: const TextStyle(
                fontSize: 12, color: Color(0xFF6B7280), fontWeight: FontWeight.w500)),
        const SizedBox(height: 2),
        Text(v, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ],
    );
  }
}