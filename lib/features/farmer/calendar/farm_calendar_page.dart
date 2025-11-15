import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../data/mock_data.dart';
import '../../../state/app_state.dart';

class FarmCalendarPage extends StatefulWidget {
  const FarmCalendarPage({super.key});

  @override
  State<FarmCalendarPage> createState() => _FarmCalendarPageState();
}

class _FarmCalendarPageState extends State<FarmCalendarPage> {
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
        spacing: 24,
        runSpacing: 8,
        children: const [
          _LegendItem(color: Colors.green, label: 'Bibit Masuk'),
          _LegendItem(color: Colors.amber, label: 'Estimasi Panen'),
          _LegendItem(color: Colors.red, label: 'Penjemputan'),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalender Panen & Penjemputan'),
        centerTitle: false,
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
                  // Tambah padding agar header & grid tidak mepet dan tidak tampak terpotong
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                      leftChevronMargin: EdgeInsets.only(left: 0),
                      rightChevronMargin: EdgeInsets.only(right: 0),
                      leftChevronIcon: Icon(Icons.chevron_left),
                      rightChevronIcon: Icon(Icons.chevron_right),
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
                                  margin: const EdgeInsets.symmetric(horizontal: 1, vertical: 4),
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
    final masuk = DateTime(
      appState.batch.bibitMasuk.year,
      appState.batch.bibitMasuk.month,
      appState.batch.bibitMasuk.day,
    );
    final panen = DateTime(
      appState.batch.estimasiPanen.year,
      appState.batch.estimasiPanen.month,
      appState.batch.estimasiPanen.day,
    );
    final jemput = appState.batch.tanggalPenjemputan == null
        ? null
        : DateTime(
            appState.batch.tanggalPenjemputan!.year,
            appState.batch.tanggalPenjemputan!.month,
            appState.batch.tanggalPenjemputan!.day,
          );

    final colors = <Color>[];
    if (d == masuk) colors.add(Colors.green);
    if (d == panen) colors.add(Colors.amber);
    if (jemput != null && d == jemput) colors.add(Colors.red);
    return colors;
  }

  void _showInfo(BuildContext context, DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final masuk = DateTime(
      appState.batch.bibitMasuk.year,
      appState.batch.bibitMasuk.month,
      appState.batch.bibitMasuk.day,
    );
    final panen = DateTime(
      appState.batch.estimasiPanen.year,
      appState.batch.estimasiPanen.month,
      appState.batch.estimasiPanen.day,
    );
    final jemput = appState.batch.tanggalPenjemputan == null
        ? null
        : DateTime(
            appState.batch.tanggalPenjemputan!.year,
            appState.batch.tanggalPenjemputan!.month,
            appState.batch.tanggalPenjemputan!.day,
          );

    String? info;
    Color? color;

    if (d == masuk) {
      info = 'Bibit Masuk: ${formatDate(appState.batch.bibitMasuk)}';
      color = Colors.green;
    } else if (d == panen) {
      info = 'Estimasi Siap Panen: ${formatDate(appState.batch.estimasiPanen)}';
      color = Colors.amber;
    } else if (jemput != null && d == jemput) {
      info = 'Tanggal Penjemputan: ${formatDate(jemput)}';
      color = Colors.red;
    }

    if (info == null) return;

    final String dialogInfo = info;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Info Tanggal'),
        content: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(dialogInfo)),
          ],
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
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w600,
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: textStyle, softWrap: true),
      ],
    );
  }
}


