import 'package:flutter/material.dart';

import '../../../state/app_state.dart';
import '../../../data/mock_data.dart'; // formatDate
import '../../../router.dart';
import '../../../models.dart';

class DailyReportsListPage extends StatefulWidget {
  const DailyReportsListPage({super.key});

  @override
  State<DailyReportsListPage> createState() => _DailyReportsListPageState();
}

class _DailyReportsListPageState extends State<DailyReportsListPage> {
  bool _newestFirst = true;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        var reports = List.of(appState.dailyReports);
        reports.sort((a, b) => a.date.compareTo(b.date));
        if (_newestFirst) {
          reports = reports.reversed.toList();
        }

        final isWide = MediaQuery.of(context).size.width >= 900;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Laporan'),
            centerTitle: true,
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.pushNamed(context, AppRouter.dailyReportForm),
            icon: const Icon(Icons.add),
            label: const Text('Tambah Laporan'),
          ),
          body: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            child: Column(
              children: [
                Center(
                  child: SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('Terbaru')),
                      ButtonSegment(value: false, label: Text('Terlama')),
                    ],
                    selected: {_newestFirst},
                    onSelectionChanged: (s) => setState(() => _newestFirst = s.first),
                    showSelectedIcon: false,
                    style: const ButtonStyle(
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: reports.isEmpty
                      ? _emptyState(context)
                      : isWide
                          ? GridView.builder(
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 3.0,
                              ),
                              itemCount: reports.length,
                              itemBuilder: (_, i) => _ReportCard(report: reports[i]),
                            )
                          : ListView.separated(
                              itemCount: reports.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 12),
                              itemBuilder: (_, i) => _ReportCard(report: reports[i]),
                            ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _emptyState(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.assignment_outlined, size: 48, color: scheme.outline),
          const SizedBox(height: 12),
          Text(
            'Belum ada laporan',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Tekan “Tambah Laporan” untuk membuat laporan pertama.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ReportCard extends StatefulWidget {
  final DailyReport report;
  const _ReportCard({required this.report});

  @override
  State<_ReportCard> createState() => _ReportCardState();
}

class _ReportCardState extends State<_ReportCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final r = widget.report;
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => _expanded = !_expanded),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Bar atas: Tanggal + status kesehatan + expand icon
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 18, color: scheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      formatDate(r.date),
                      style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  _HealthChip(kesehatan: r.kesehatan),
                  const SizedBox(width: 8),
                  Icon(_expanded ? Icons.expand_less : Icons.expand_more,
                      color: scheme.onSurfaceVariant),
                ],
              ),
              const SizedBox(height: 12),
              // Ringkasan metrik
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  _MetricPill(
                      icon: Icons.local_dining,
                      label: 'Pakan',
                      value: '${r.pakanKg.toStringAsFixed(1)} kg',
                      color: Colors.brown),
                  _MetricPill(
                      icon: Icons.water_drop,
                      label: 'Air',
                      value: '${r.airLiter.toStringAsFixed(1)} L',
                      color: Colors.blue),
                  _MetricPill(
                      icon: Icons.medication_liquid,
                      label: 'Vitamin',
                      value: '${r.vitaminBotol} botol',
                      color: Colors.purple),
                  _MetricPill(
                      icon: Icons.warning_amber_rounded,
                      label: 'Mati',
                      value: '${r.matiEkor} ekor',
                      color: Colors.red),
                ],
              ),
              const SizedBox(height: 12),
              // Catatan SELALU tampil (tanpa expand)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.notes, size: 18, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      r.catatan.isNotEmpty ? r.catatan : 'Tanpa catatan',
                      style: t.bodyMedium,
                    ),
                  ),
                ],
              ),
              // Saat expand -> tampil aksi edit/hapus
              if (_expanded) ...[
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          AppRouter.dailyReportForm,
                          arguments: {
                            'report': r,
                          },
                        );
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit'),
                    ),
                    const SizedBox(width: 8),
                    TextButton.icon(
                      onPressed: () async {
                        final ok = await showDialog<bool>(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('Hapus Laporan?'),
                                content: const Text(
                                    'Tindakan ini akan menghapus laporan dan menghitung ulang stok serta jumlah ayam. Lanjutkan?'),
                                actions: [
                                  TextButton(
                                      onPressed: () => Navigator.pop(context, false),
                                      child: const Text('Batal')),
                                  FilledButton(
                                      onPressed: () => Navigator.pop(context, true),
                                      child: const Text('Hapus')),
                                ],
                              ),
                            ) ??
                            false;
                        if (ok) {
                          appState.deleteDailyReport(r);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Laporan dihapus')),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Hapus'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _MetricPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final pillColor = color.withOpacity(0.12);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: pillColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Text('$label: ', style: Theme.of(context).textTheme.labelMedium),
          Text(
            value,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _HealthChip extends StatelessWidget {
  final String kesehatan;
  const _HealthChip({required this.kesehatan});

  @override
  Widget build(BuildContext context) {
    final Color color;
    switch (kesehatan) {
      case 'Baik':
        color = Colors.green;
        break;
      case 'Cukup':
        color = Colors.orange;
        break;
      default:
        color = Colors.red;
    }
    return Chip(
      label: Text(kesehatan),
      backgroundColor: color.withOpacity(0.12),
      labelStyle: TextStyle(color: color),
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}