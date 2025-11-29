import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../state/distributor_state.dart';
import '../../../data/mock_data.dart';

class DistributorCalendarPage extends StatefulWidget {
  const DistributorCalendarPage({super.key});

  @override
  State<DistributorCalendarPage> createState() =>
      _DistributorCalendarPageState();
}

class _DistributorCalendarPageState extends State<DistributorCalendarPage> {
  late DateTime _focusedDay;
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _focusedDay = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final legend = Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        children: const [
          _LegendItem(color: Colors.green, label: 'Bibit Masuk'),
          _LegendItem(color: Colors.amber, label: 'Estimasi Panen'),
          _LegendItem(color: Colors.red, label: 'Penjemputan'),
          _LegendItem(color: Colors.blue, label: 'Request Peternak'),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalender Operasional'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Column(
            children: [
              legend,
              const Divider(height: 0),
              Expanded(
                child: Padding(
                  padding:
                      const EdgeInsets. symmetric(horizontal: 8, vertical: 4),
                  child: TableCalendar(
                    firstDay: DateTime.utc(2020, 1, 1),
                    lastDay: DateTime.utc(2030, 12, 31),
                    focusedDay: _focusedDay,
                    selectedDayPredicate: (d) => isSameDay(_selectedDay, d),
                    onDaySelected: (selectedDay, focusedDay) {
                      setState(() {
                        _selectedDay = selectedDay;
                        _focusedDay = focusedDay;
                      });
                      _showInfo(context, selectedDay);
                    },
                    calendarStyle: const CalendarStyle(
                      todayDecoration: BoxDecoration(
                        color: Color(0x332196F3),
                        shape: BoxShape.circle,
                      ),
                      selectedDecoration: BoxDecoration(
                        color: Color(0xFF2196F3),
                        shape: BoxShape.circle,
                      ),
                      markersAlignment: Alignment.bottomCenter,
                      markerSize: 7,
                    ),
                    headerStyle: const HeaderStyle(
                      formatButtonVisible: false,
                      titleCentered: true,
                      titleTextStyle: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    calendarBuilders: CalendarBuilders(
                      markerBuilder: (context, date, events) {
                        final markers = _markersFor(date);
                        if (markers.isEmpty) return null;
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: markers
                              .map(
                                (c) => Container(
                                  width: 8,
                                  height: 8,
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 1, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: c,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              )
                              .toList(),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Color> _markersFor(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final colors = <Color>[];

    // Loop semua peternak dan batch mereka
    for (final peternak in distributorState.peternaks) {
      final batch = peternak.batchAktif;
      if (batch == null) continue;

      final masuk = DateTime(
        batch.bibitMasuk.year,
        batch.bibitMasuk.month,
        batch.bibitMasuk.day,
      );
      final panen = DateTime(
        batch. estimasiPanen.year,
        batch.estimasiPanen.month,
        batch.estimasiPanen.day,
      );
      final jemput = batch.tanggalPenjemputan == null
          ? null
          : DateTime(
              batch.tanggalPenjemputan! .year,
              batch.tanggalPenjemputan!. month,
              batch.tanggalPenjemputan!.day,
            );

      if (d == masuk && ! colors.contains(Colors.green)) {
        colors. add(Colors.green);
      }
      if (d == panen && !colors.contains(Colors. amber)) {
        colors.add(Colors.amber);
      }
      if (jemput != null && d == jemput && !colors. contains(Colors.red)) {
        colors.add(Colors.red);
      }
    }

    // Tambahan: marker untuk request (contoh dummy, sesuaikan dengan data real)
    // if (ada request pada tanggal d) colors.add(Colors.blue);

    return colors;
  }

  void _showInfo(BuildContext context, DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final events = <String>[];

    // Kumpulkan event dari semua peternak
    for (final peternak in distributorState.peternaks) {
      final batch = peternak. batchAktif;
      if (batch == null) continue;

      final masuk = DateTime(
        batch.bibitMasuk.year,
        batch. bibitMasuk.month,
        batch.bibitMasuk.day,
      );
      final panen = DateTime(
        batch.estimasiPanen.year,
        batch.estimasiPanen.month,
        batch.estimasiPanen.day,
      );
      final jemput = batch.tanggalPenjemputan == null
          ? null
          : DateTime(
              batch.tanggalPenjemputan!.year,
              batch.tanggalPenjemputan!.month,
              batch.tanggalPenjemputan!.day,
            );

      if (d == masuk) {
        events.add('🟢 Bibit Masuk: ${peternak.nama} (Batch ${batch.id})');
      }
      if (d == panen) {
        events.add('🟡 Estimasi Panen: ${peternak.nama} (Batch ${batch.id})');
      }
      if (jemput != null && d == jemput) {
        events.add('🔴 Penjemputan: ${peternak.nama} (Batch ${batch.id})');
      }
    }

    if (events.isEmpty) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Event - ${formatDate(date)}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: events
                .map((e) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(e),
                    ))
                .toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this. label});

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.bodySmall?. copyWith(
          fontWeight: FontWeight.w600,
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape. circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: textStyle, softWrap: true),
      ],
    );
  }
}