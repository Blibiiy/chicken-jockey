import 'package:intl/intl.dart';
import '../models.dart';

final mockDailyReports = <DailyReport>[
  DailyReport(
    date: DateTime.now(),
    pakanKg: 5.2,
    matiEkor: 2,
    kesehatan: 'Baik',
    airLiter: 18,
    vitaminBotol: 1,
    catatan: 'Normal',
  ),
  DailyReport(
    date: DateTime.now().subtract(const Duration(days: 1)),
    pakanKg: 5.0,
    matiEkor: 1,
    kesehatan: 'Baik',
    airLiter: 17.5,
    vitaminBotol: 1,
    catatan: 'Suhu stabil',
  ),
  DailyReport(
    date: DateTime.now().subtract(const Duration(days: 2)),
    pakanKg: 4.8,
    matiEkor: 0,
    kesehatan: 'Baik',
    airLiter: 16.9,
    vitaminBotol: 0,
    catatan: 'Perlu cek ventilasi',
  ),
];

final mockRequests = <SupplyRequest>[
  SupplyRequest(
    id: 'REQ-001',
    date: DateTime.now().subtract(const Duration(days: 3)),
    type: RequestType.pakan,
    quantity: 100,
    unit: 'kg',
    note: 'Stok tinggal 2 hari',
    status: RequestStatus.diproses,
  ),
  SupplyRequest(
    id: 'REQ-002',
    date: DateTime.now().subtract(const Duration(days: 10)),
    type: RequestType.vitamin,
    quantity: 10,
    unit: 'botol',
    note: 'Untuk 1 minggu',
    status: RequestStatus.selesai,
  ),
];

String formatDate(DateTime d) => DateFormat('dd MMM yyyy').format(d);