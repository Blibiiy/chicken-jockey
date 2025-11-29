enum RequestType { pakan, vitamin, obat, peralatan }
enum RequestStatus { menunggu, diproses, dikirim, selesai, dibatalkan }

// Role user
enum UserRole { peternak, penyetor }

class DailyReport {
  final DateTime date;
  final double pakanKg;
  final int matiEkor;
  final String kesehatan;
  final double airLiter;
  final int vitaminBotol;
  final String catatan;

  DailyReport({
    required this.date,
    required this.pakanKg,
    required this.matiEkor,
    required this.kesehatan,
    required this.airLiter,
    required this. vitaminBotol,
    required this.catatan,
  });
}

class SupplyRequest {
  final String id;
  final DateTime date;
  final RequestType type;
  final double quantity;
  final String unit;
  final String note;
  RequestStatus status;
  final String?  equipmentName;
  final String? peternakId; // NEW: ID peternak yang request

  SupplyRequest({
    required this.id,
    required this.date,
    required this.type,
    required this. quantity,
    required this.unit,
    required this.note,
    this.status = RequestStatus.menunggu,
    this.equipmentName,
    this.peternakId,
  });
}

class Batch {
  final String id;
  final DateTime bibitMasuk;
  final DateTime estimasiPanen;
  final DateTime? tanggalPenjemputan;
  int jumlahAwal;
  int jumlahSaatIni;

  Batch({
    required this.id,
    required this. bibitMasuk,
    required this.estimasiPanen,
    this.tanggalPenjemputan,
    required this.jumlahAwal,
    required this.jumlahSaatIni,
  });
}

// NEW: Model Peternak
class Peternak {
  final String id;
  final String nama;
  final String noHp;
  final String username;
  final String lokasi;
  final bool aktif;
  final Batch? batchAktif; // batch saat ini
  final List<DailyReport> dailyReports;
  final List<SupplyRequest> requests;

  Peternak({
    required this.id,
    required this.nama,
    required this.noHp,
    required this.username,
    required this.lokasi,
    this.aktif = true,
    this.batchAktif,
    this.dailyReports = const [],
    this.requests = const [],
  });

  int get jumlahAyamAktif => batchAktif?.jumlahSaatIni ?? 0;

  String get statusText {
    if (! aktif) return 'Tidak Aktif';
    if (batchAktif == null) return 'Belum Ada Batch';
    final now = DateTime.now();
    final daysToPanen = batchAktif!.estimasiPanen.difference(now). inDays;
    if (daysToPanen <= 0) return 'Siap Panen';
    if (daysToPanen <= 7) return 'Menunggu Panen ($daysToPanen hari)';
    return 'Aktif';
  }
}

// NEW: Model Storage Item Penyetor
enum StorageItemType { pakan, bibit, vitamin, obat, peralatan }

class StorageItem {
  final String id;
  final StorageItemType type;
  final String nama;
  double jumlah;
  final String unit;
  DateTime lastUpdate;

  StorageItem({
    required this.id,
    required this.type,
    required this. nama,
    required this.jumlah,
    required this. unit,
    required this.lastUpdate,
  });
}