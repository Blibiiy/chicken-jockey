import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../state/distributor_state.dart';
import '../../../data/mock_data.dart';

class PeternakDetailPage extends StatelessWidget {
  final String peternakId;

  const PeternakDetailPage({super.key, required this.peternakId});

  @override
  Widget build(BuildContext context) {
    final peternak = distributorState.getPeternakById(peternakId);

    if (peternak == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Peternak')),
        body: const Center(child: Text('Peternak tidak ditemukan')),
      );
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(peternak.nama),
          bottom: TabBar(
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            labelColor: Colors.white, // Warna teks tab yang dipilih
            unselectedLabelColor: Colors.white.withOpacity(0.7), // Warna teks tab yang tidak dipilih
            labelStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
            tabs: const [
              Tab(text: 'Info & Jadwal'),
              Tab(text: 'Request'),
              Tab(text: 'Laporan Harian'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildInfoTab(context, peternak),
            _buildRequestTab(context, peternak),
            _buildReportsTab(context, peternak),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTab(BuildContext context, peternak) {
    final t = Theme.of(context). textTheme;
    final scheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Informasi Peternak',
              style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _infoRow('Nama', peternak.nama),
                  const Divider(height: 16),
                  _infoRow('No. HP', peternak.noHp),
                  const Divider(height: 16),
                  _infoRow('Username', peternak.username),
                  const Divider(height: 16),
                  _infoRow('Lokasi', peternak.lokasi),
                  const Divider(height: 16),
                  _infoRow('Status', peternak.statusText),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Jadwal & Batch Aktif',
              style: t. titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          if (peternak.batchAktif != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.agriculture, color: scheme.primary),
                        const SizedBox(width: 8),
                        Text('Batch ${peternak.batchAktif!.id}',
                            style: t.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _infoRow('Bibit Masuk',
                        formatDate(peternak.batchAktif!.bibitMasuk)),
                    const Divider(height: 16),
                    _infoRow('Estimasi Panen',
                        formatDate(peternak.batchAktif!.estimasiPanen)),
                    const Divider(height: 16),
                    if (peternak.batchAktif!.tanggalPenjemputan != null)
                      _infoRow('Tanggal Penjemputan',
                          formatDate(peternak.batchAktif!.tanggalPenjemputan!)),
                    if (peternak.batchAktif!.tanggalPenjemputan != null)
                      const Divider(height: 16),
                    _infoRow('Jumlah Awal',
                        '${peternak.batchAktif!.jumlahAwal} ekor'),
                    const Divider(height: 16),
                    _infoRow('Jumlah Saat Ini',
                        '${peternak.batchAktif!.jumlahSaatIni} ekor'),
                  ],
                ),
              ),
            ),
          ] else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Belum ada batch aktif',
                    style: t.bodyMedium?.copyWith(color: Colors.black54)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRequestTab(BuildContext context, peternak) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inventory_2_outlined,
              size: 48, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          Text('Request dari ${peternak.nama}',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text('Fitur ini akan menampilkan daftar request kebutuhan',
              style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _buildReportsTab(BuildContext context, peternak) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.assignment_outlined,
              size: 48, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          Text('Laporan Harian ${peternak.nama}',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text('Fitur ini akan menampilkan ringkasan laporan harian (read-only)',
              style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 140,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black54,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}