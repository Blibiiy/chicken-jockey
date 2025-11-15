import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models.dart';
import '../data/mock_data.dart';

AppState appState = AppState._();

class AppState extends ChangeNotifier {
  String farmerName = 'Budi Santoso';
  String farmerInitials = 'BS';

  late Batch batch;

  final List<DailyReport> dailyReports = [];
  final List<SupplyRequest> requests = [];

  late Storage currentStorage;
  final List<StorageSnapshot> storageHistory = [];

  late final Storage _baselineStorage;
  late final int _baselineAyamAwal;

  bool _notificationsRead = false;

  AppState._() {
    batch = Batch(
      id: 'BATCH-001',
      bibitMasuk: DateTime.now().subtract(const Duration(days: 12)),
      estimasiPanen: DateTime.now().add(const Duration(days: 20)),
      tanggalPenjemputan: DateTime.now().add(const Duration(days: 23)),
      jumlahAwal: 1000,
      jumlahSaatIni: 980,
    );

    dailyReports.addAll(mockDailyReports);
    requests.addAll(mockRequests);

    currentStorage = Storage(
      ayamEkor: batch.jumlahSaatIni,
      pakanKg: 350,
      airL: 900,
      vitaminBotol: 24,
    );

    final initTotalMati = totalAyamMati;
    final initTotalPakan = totalPakanUsedKg;
    final initTotalAir = totalAirUsedL;
    final initTotalVit = totalVitaminUsedBotol;

    _baselineAyamAwal = batch.jumlahSaatIni + initTotalMati;
    _baselineStorage = Storage(
      ayamEkor: _baselineAyamAwal,
      pakanKg: currentStorage.pakanKg + initTotalPakan,
      airL: currentStorage.airL + initTotalAir,
      vitaminBotol: currentStorage.vitaminBotol + initTotalVit,
    );

    storageHistory.add(StorageSnapshot(
      timestamp: DateTime.now(),
      ayamEkor: currentStorage.ayamEkor,
      pakanKg: currentStorage.pakanKg,
      airL: currentStorage.airL,
      vitaminBotol: currentStorage.vitaminBotol,
      note: 'Inisialisasi',
    ));
  }

  int get totalAyamMati => dailyReports.fold(0, (sum, r) => sum + r.matiEkor);
  double get totalPakanUsedKg => dailyReports.fold(0.0, (sum, r) => sum + r.pakanKg);
  double get totalAirUsedL => dailyReports.fold(0.0, (sum, r) => sum + r.airLiter);
  int get totalVitaminUsedBotol => dailyReports.fold(0, (sum, r) => sum + r.vitaminBotol);

  bool hasReportFor(DateTime date) {
    final d0 = DateTime(date.year, date.month, date.day);
    return dailyReports.any((r) {
      final d1 = DateTime(r.date.year, r.date.month, r.date.day);
      return d0 == d1;
    });
  }

  void _recalcFromReports({String note = 'Rekalkulasi'}) {
    final mati = totalAyamMati;
    final usedPakan = totalPakanUsedKg;
    final usedAir = totalAirUsedL;
    final usedVit = totalVitaminUsedBotol;

    batch.jumlahSaatIni = (_baselineAyamAwal - mati).clamp(0, 1 << 31);
    currentStorage
      ..ayamEkor = batch.jumlahSaatIni
      ..pakanKg = (_baselineStorage.pakanKg - usedPakan).clamp(0, double.infinity)
      ..airL = (_baselineStorage.airL - usedAir).clamp(0, double.infinity)
      ..vitaminBotol = (_baselineStorage.vitaminBotol - usedVit).clamp(0, 1 << 31);

    storageHistory.insert(
      0,
      StorageSnapshot(
        timestamp: DateTime.now(),
        ayamEkor: currentStorage.ayamEkor,
        pakanKg: currentStorage.pakanKg,
        airL: currentStorage.airL,
        vitaminBotol: currentStorage.vitaminBotol,
        note: note,
      ),
    );
  }

  void addDailyReport({
    required DateTime date,
    required double pakanKg,
    required int matiEkor,
    required double airLiter,
    required int vitaminBotol,
    required String kesehatan,
    String catatan = '',
  }) {
    final report = DailyReport(
      date: date,
      pakanKg: pakanKg,
      matiEkor: matiEkor,
      kesehatan: kesehatan,
      airLiter: airLiter,
      vitaminBotol: vitaminBotol,
      catatan: catatan,
    );
    dailyReports.insert(0, report);
    _recalcFromReports(note: 'Tambah laporan harian');
    _notificationsRead = false;
    notifyListeners();
  }

  void deleteDailyReport(DailyReport report) {
    final removed = dailyReports.remove(report);
    if (removed) {
      _recalcFromReports(note: 'Hapus laporan harian');
      _notificationsRead = false;
      notifyListeners();
    }
  }

  void updateDailyReport({required DailyReport original, required DailyReport updated}) {
    final idx = dailyReports.indexOf(original);
    if (idx == -1) return;
    dailyReports[idx] = updated;
    _recalcFromReports(note: 'Edit laporan harian');
    _notificationsRead = false;
    notifyListeners();
  }

  void addRequest(SupplyRequest r) {
    requests.insert(0, r);
    _notificationsRead = false;
    notifyListeners();
  }

  // NEW: batalkan request (status menunggu -> dibatalkan)
  void cancelRequest(SupplyRequest r) {
    final idx = requests.indexOf(r);
    if (idx == -1) return;
    if (requests[idx].status == RequestStatus.menunggu) {
      requests[idx].status = RequestStatus.dibatalkan;
      _notificationsRead = false;
      notifyListeners();
    }
  }

  List<SupplyRequest> get activeRequests =>
      requests.where((r) => r.status != RequestStatus.selesai && r.status != RequestStatus.dibatalkan).toList();

  List<SupplyRequest> get archivedRequests =>
      requests.where((r) => r.status == RequestStatus.selesai || r.status == RequestStatus.dibatalkan).toList();

  UpcomingEvent? nearestUpcomingEvent() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    UpcomingEvent? build(String title, DateTime d) {
      final day = DateTime(d.year, d.month, d.day);
      final diff = day.difference(today).inDays;
      if (diff < 0) return null;
      return UpcomingEvent(title: title, date: day, daysRemaining: diff);
    }

    final candidates = <UpcomingEvent?>[
      build('Bibit Masuk', batch.bibitMasuk),
      build('Estimasi Panen', batch.estimasiPanen),
      if (batch.tanggalPenjemputan != null) build('Penjemputan', batch.tanggalPenjemputan!),
    ].whereType<UpcomingEvent>().toList();

    if (candidates.isEmpty) return null;
    candidates.sort((a, b) => a.date.compareTo(b.date));
    return candidates.first;
  }

  List<AppNotification> computeNotifications() {
    final now = DateTime.now();
    final List<AppNotification> list = [];

    if (!hasReportFor(now)) {
      list.add(AppNotification(
        title: 'Pengingat Laporan Harian',
        message: 'Belum ada laporan untuk hari ini.',
        type: NotificationType.reminder,
      ));
    }

    void addIfNear(DateTime? d, String label) {
      if (d == null) return;
      final diff = d.difference(DateTime(now.year, now.month, now.day)).inDays;
      if (diff >= 0 && diff <= 3) {
        list.add(AppNotification(
          title: 'Jadwal $label',
          message: '$label dalam $diff hari (${DateFormat('dd MMM').format(d)}).',
          type: NotificationType.schedule,
        ));
      }
    }

    addIfNear(batch.estimasiPanen, 'Estimasi Panen');
    addIfNear(batch.tanggalPenjemputan, 'Penjemputan');
    if (batch.bibitMasuk.isAfter(now)) addIfNear(batch.bibitMasuk, 'Bibit Masuk');

    for (final r in requests.take(5)) {
      if (r.status != RequestStatus.menunggu) {
        list.add(AppNotification(
          title: 'Update Request',
          message:
              'Request ${_typeText(r.type)} ${r.quantity} ${r.unit}: ${_statusText(r.status)}',
          type: NotificationType.request,
        ));
      }
    }
    return list;
  }

  List<AppNotification> getNotifications({bool markAsRead = false}) {
    final list = computeNotifications();
    if (markAsRead) {
      _notificationsRead = true;
      notifyListeners();
    }
    return list;
  }

  int get unreadNotificationCount {
    if (_notificationsRead == true) return 0;
    return computeNotifications().length;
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
}

class Storage {
  int ayamEkor;
  double pakanKg;
  double airL;
  int vitaminBotol;

  Storage({
    required this.ayamEkor,
    required this.pakanKg,
    required this.airL,
    required this.vitaminBotol,
  });
}

class StorageSnapshot {
  final DateTime timestamp;
  final int ayamEkor;
  final double pakanKg;
  final double airL;
  final int vitaminBotol;
  final String note;

  StorageSnapshot({
    required this.timestamp,
    required this.ayamEkor,
    required this.pakanKg,
    required this.airL,
    required this.vitaminBotol,
    this.note = '',
  });
}

enum NotificationType { schedule, request, reminder }

class AppNotification {
  final String title;
  final String message;
  final NotificationType type;

  AppNotification({
    required this.title,
    required this.message,
    required this.type,
  });
}

class UpcomingEvent {
  final String title;
  final DateTime date;
  final int daysRemaining;
  bool get isToday => daysRemaining == 0;

  UpcomingEvent({
    required this.title,
    required this.date,
    required this.daysRemaining,
  });
}