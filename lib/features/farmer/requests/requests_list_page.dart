import 'package:flutter/material.dart';

import '../../../data/mock_data.dart';
import '../../../models.dart';
import '../../../router.dart';

class RequestsListPage extends StatelessWidget {
  const RequestsListPage({super.key});

  Color _statusColor(BuildContext context, RequestStatus s) {
    final c = Theme.of(context).colorScheme;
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

  @override
  Widget build(BuildContext context) {
    final rows = mockRequests;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Request Kebutuhan'),
        actions: [
          FilledButton.icon(
            onPressed: () => Navigator.pushNamed(context, AppRouter.requestForm),
            icon: const Icon(Icons.add),
            label: const Text('Buat Request Baru'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Tanggal')),
                DataColumn(label: Text('Jenis Permintaan')),
                DataColumn(label: Text('Jumlah')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Aksi')),
              ],
              rows: rows.map((r) {
                return DataRow(cells: [
                  DataCell(Text(formatDate(r.date))),
                  DataCell(Text(_typeText(r.type))),
                  DataCell(Text('${r.quantity} ${r.unit}')),
                  DataCell(Chip(
                    label: Text(_statusText(r.status)),
                    backgroundColor: _statusColor(context, r.status).withOpacity(0.12),
                    labelStyle: TextStyle(color: _statusColor(context, r.status)),
                  )),
                  DataCell(Row(
                    children: [
                      IconButton(
                        tooltip: 'Edit',
                        icon: const Icon(Icons.edit),
                        onPressed: () => Navigator.pushNamed(context, AppRouter.requestForm),
                      ),
                      IconButton(
                        tooltip: 'Cancel',
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Request dibatalkan (desain)')),
                          );
                        },
                      ),
                    ],
                  )),
                ]);
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}