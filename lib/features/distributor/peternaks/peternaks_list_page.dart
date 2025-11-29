import 'package:flutter/material.dart';

import '../../../state/distributor_state.dart';
import '../../../models.dart';
import '../register_peternak_page.dart';
import 'peternaks_detail_page.dart';

class PeternaksListPage extends StatelessWidget {
  const PeternaksListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: distributorState,
      builder: (context, _) {
        final peternaks = distributorState.peternaks;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Daftar Peternak'),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RegisterPeternakPage()),
              );
            },
            icon: const Icon(Icons.person_add),
            label: const Text('Daftar Peternak Baru'),
          ),
          body: peternaks.isEmpty
              ? _emptyState(context)
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 900;
                    return isWide
                        ? GridView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 2.5,
                            ),
                            itemCount: peternaks.length,
                            itemBuilder: (_, i) =>
                                _PeternakCard(peternak: peternaks[i]),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                            itemBuilder: (_, i) =>
                                _PeternakCard(peternak: peternaks[i]),
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemCount: peternaks.length,
                          );
                  },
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
          Icon(Icons.people_outline, size: 64, color: scheme.outline),
          const SizedBox(height: 16),
          Text('Belum ada peternak terdaftar',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Tekan tombol "Daftar Peternak Baru" untuk menambah',
              style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _PeternakCard extends StatelessWidget {
  final Peternak peternak;
  const _PeternakCard({required this.peternak});

  @override
  Widget build(BuildContext context) {
    final statusColor = peternak.aktif ? Colors.green : Colors. grey;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PeternakDetailPage(peternakId: peternak. id),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: statusColor. withOpacity(0.12),
                    child: Text(
                      peternak. nama. substring(0, 1).toUpperCase(),
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          peternak.nama,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          peternak.lokasi,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets. symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      peternak.statusText,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.phone, size: 14, color: Colors.black54),
                  const SizedBox(width: 6),
                  Text(peternak.noHp,
                      style:
                          const TextStyle(fontSize: 12, color: Colors.black54)),
                  const Spacer(),
                  const Icon(Icons.pets, size: 14, color: Colors.black54),
                  const SizedBox(width: 6),
                  Text('${peternak.jumlahAyamAktif} ekor',
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87)),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton. icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            PeternakDetailPage(peternakId: peternak.id),
                      ),
                    );
                  },
                  icon: const Icon(Icons.arrow_forward, size: 16),
                  label: const Text('Detail'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}