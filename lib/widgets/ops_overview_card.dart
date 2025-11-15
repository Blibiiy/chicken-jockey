import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models.dart';
import '../state/app_state.dart';

class OpsOverviewCard extends StatefulWidget {
  const OpsOverviewCard({super.key});

  @override
  State<OpsOverviewCard> createState() => _OpsOverviewCardState();
}

class _OpsOverviewCardState extends State<OpsOverviewCard> {
  final Set<String> _expandedIds = {};

  Color _statusColor(RequestStatus s) {
    return switch (s) {
      RequestStatus.menunggu => Colors.orange,
      RequestStatus.diproses => Colors.amber,
      RequestStatus.dikirim => Colors.blue,
      RequestStatus.selesai => Colors.green,
      RequestStatus.dibatalkan => Colors.red,
    };
  }

  String _statusText(RequestStatus s) {
    return switch (s) {
      RequestStatus.menunggu => 'Menunggu',
      RequestStatus.diproses => 'Diproses',
      RequestStatus.dikirim => 'Dikirim',
      RequestStatus.selesai => 'Selesai',
      RequestStatus.dibatalkan => 'Dibatalkan',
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

  void _toggleExpand(SupplyRequest r) {
    if (r.status != RequestStatus.menunggu) return;
    setState(() {
      if (_expandedIds.contains(r.id)) {
        _expandedIds.remove(r.id);
      } else {
        _expandedIds.add(r.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;

    Widget sectionTitle(String text, IconData icon, Color color) => Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text,
                  style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            ),
          ],
        );

    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        final requests = appState.activeRequests.take(10).toList();
        _expandedIds.removeWhere((id) {
          final match = requests.where((x) => x.id == id);
          if (match.isEmpty) return true;
          return match.first.status != RequestStatus.menunggu;
        });

        final upcoming = appState.nearestUpcomingEvent();

        Widget requestSection() {
          if (requests.isEmpty) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: const Text('Tidak ada request aktif'),
                subtitle: const Text(
                    'Request selesai/dibatalkan ada di tab Riwayat Request (Storage).'),
                leading: const Icon(Icons.inventory_2_outlined),
              ),
            );
          }

          return Column(
            children: [
              for (int i = 0; i < requests.length; i++) ...[
                _buildRequestTile(requests[i]),
                if (i != requests.length - 1)
                  const Divider(height: 8, thickness: 0.6),
              ]
            ],
          );
        }

        Widget scheduleSection() {
          if (upcoming == null) {
            return ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: const Text('Tidak ada jadwal berikutnya'),
              subtitle: const Text('Menunggu jadwal baru.'),
              leading: const Icon(Icons.event_busy),
            );
          }
          final infoText = upcoming.isToday
              ? 'Hari ini ${upcoming.title}'
              : '${upcoming.daysRemaining} hari lagi ${upcoming.title} (${formatDate(upcoming.date)})';
          return ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(infoText,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            leading: const Icon(Icons.event_available),
          );
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                sectionTitle(
                    'Request Kebutuhan Aktif', Icons.inventory_2, scheme.primary),
                const SizedBox(height: 8),
                requestSection(),
                const SizedBox(height: 12),
                const Divider(thickness: 0.7),
                const SizedBox(height: 12),
                sectionTitle('Jadwal Terdekat', Icons.event, scheme.primary),
                const SizedBox(height: 8),
                scheduleSection(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRequestTile(SupplyRequest r) {
    final color = _statusColor(r.status);
    final isExpanded =
        _expandedIds.contains(r.id) && r.status == RequestStatus.menunggu;

    final equipmentText =
        r.equipmentName != null ? ' • ${r.equipmentName}' : '';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: isExpanded ? 8 : 0),
      child: Column(
        children: [
          InkWell(
            onTap: () => _toggleExpand(r),
            child: Row(
              children: [
                const Icon(Icons.receipt_long, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          '${_typeText(r.type)}$equipmentText • ${r.quantity} ${r.unit}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14)),
                      Text(
                        'Dibuat: ${formatDate(r.date)} • Catatan: ${r.note.isEmpty ? "-" : r.note}',
                        style:
                            const TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: Text(
                    _statusText(r.status),
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (r.status == RequestStatus.menunggu)
                  Icon(isExpanded ? Icons.expand_less : Icons.expand_more,
                      color: Colors.black54),
              ],
            ),
          ),
          if (isExpanded) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Batalkan Request?'),
                          content: Text(
                              'Request ${_typeText(r.type)}${equipmentText.isNotEmpty ? equipmentText : ''} ${r.quantity} ${r.unit} akan dibatalkan. Lanjutkan?'),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Tidak')),
                            FilledButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Batalkan')),
                          ],
                        ),
                      ) ??
                      false;
                  if (confirm) {
                    setState(() {
                      _expandedIds.remove(r.id);
                    });
                    appState.cancelRequest(r);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Request dibatalkan')),
                      );
                    }
                  }
                },
                icon: const Icon(Icons.cancel_outlined),
                label: const Text('Batalkan'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}