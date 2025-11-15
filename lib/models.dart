enum RequestType { pakan, vitamin, obat, peralatan }
enum RequestStatus { menunggu, diproses, dikirim, selesai, dibatalkan }

class DailyReport {
  final DateTime date;
  final double pakanKg;
  final int matiEkor;
  final String kesehatan; // Baik/Cukup/Kurang
  final double airLiter;
  final int vitaminBotol;
  final String catatan;

  DailyReport({
    required this.date,
    required this.pakanKg,
    required this.matiEkor,
    required this.kesehatan,
    required this.airLiter,
    required this.vitaminBotol,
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

  // NEW: nama peralatan khusus jika type == peralatan
  final String? equipmentName;

  SupplyRequest({
    required this.id,
    required this.date,
    required this.type,
    required this.quantity,
    required this.unit,
    required this.note,
    this.status = RequestStatus.menunggu,
    this.equipmentName,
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
    required this.bibitMasuk,
    required this.estimasiPanen,
    this.tanggalPenjemputan,
    required this.jumlahAwal,
    required this.jumlahSaatIni,
  });
}