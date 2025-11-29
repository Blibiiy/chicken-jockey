import 'package:flutter/material.dart';

import '../models.dart';

// State global untuk Penyetor
DistributorState distributorState = DistributorState._();

class DistributorState extends ChangeNotifier {
  // Daftar peternak
  final List<Peternak> peternaks = [];

  // Storage penyetor
  final List<StorageItem> storageItems = [];

  DistributorState._() {
    _initMockData();
  }

  void _initMockData() {
    // Mock peternak
    peternaks. addAll([
      Peternak(
        id: 'P001',
        nama: 'Budi Santoso',
        noHp: '081234567890',
        username: 'budi',
        lokasi: 'Desa Suka Maju, Kec. Rancabali',
        aktif: true,
        batchAktif: Batch(
          id: 'BATCH-001',
          bibitMasuk: DateTime.now(). subtract(const Duration(days: 20)),
          estimasiPanen: DateTime.now().add(const Duration(days: 10)),
          tanggalPenjemputan: DateTime.now().add(const Duration(days: 12)),
          jumlahAwal: 1000,
          jumlahSaatIni: 980,
        ),
      ),
      Peternak(
        id: 'P002',
        nama: 'Siti Aminah',
        noHp: '082345678901',
        username: 'siti',
        lokasi: 'Desa Makmur, Kec. Ciwidey',
        aktif: true,
        batchAktif: Batch(
          id: 'BATCH-002',
          bibitMasuk: DateTime.now().subtract(const Duration(days: 5)),
          estimasiPanen: DateTime.now().add(const Duration(days: 25)),
          tanggalPenjemputan: DateTime.now().add(const Duration(days: 27)),
          jumlahAwal: 800,
          jumlahSaatIni: 798,
        ),
      ),
      Peternak(
        id: 'P003',
        nama: 'Ahmad Hidayat',
        noHp: '083456789012',
        username: 'ahmad',
        lokasi: 'Desa Sejahtera, Kec.  Rancabali',
        aktif: true,
      ),
    ]);

    // Mock storage items
    storageItems.addAll([
      StorageItem(
        id: 'S001',
        type: StorageItemType.pakan,
        nama: 'Pakan Broiler Starter',
        jumlah: 5000,
        unit: 'kg',
        lastUpdate: DateTime. now(),
      ),
      StorageItem(
        id: 'S002',
        type: StorageItemType.pakan,
        nama: 'Pakan Broiler Finisher',
        jumlah: 3500,
        unit: 'kg',
        lastUpdate: DateTime. now(),
      ),
      StorageItem(
        id: 'S003',
        type: StorageItemType.bibit,
        nama: 'DOC (Day Old Chick)',
        jumlah: 2000,
        unit: 'ekor',
        lastUpdate: DateTime.now(),
      ),
      StorageItem(
        id: 'S004',
        type: StorageItemType.vitamin,
        nama: 'Vitamin Unggas',
        jumlah: 150,
        unit: 'botol',
        lastUpdate: DateTime.now(),
      ),
      StorageItem(
        id: 'S005',
        type: StorageItemType.obat,
        nama: 'Antibiotik Unggas',
        jumlah: 80,
        unit: 'box',
        lastUpdate: DateTime. now(),
      ),
    ]);
  }

  // Total peternak aktif
  int get totalPeternakAktif => peternaks. where((p) => p.aktif).length;

  // Total stok pakan
  double get totalStokPakan =>
      storageItems.where((i) => i.type == StorageItemType.pakan).fold(0.0, (sum, i) => sum + i.jumlah);

  // Total stok bibit
  double get totalStokBibit =>
      storageItems.where((i) => i.type == StorageItemType.bibit).fold(0.0, (sum, i) => sum + i.jumlah);

  // Total request baru (status menunggu dari semua peternak)
  int get totalRequestBaru {
    // Ambil dari appState requests yang status menunggu
    // Dalam implementasi real, setiap peternak punya request sendiri
    // Untuk demo, kita ambil dari appState (anggap semua request dari berbagai peternak)
    return peternaks.fold(0, (sum, p) => sum + p.requests. where((r) => r.status == RequestStatus.menunggu).length);
  }

  // CRUD Storage
  void addStorageItem(StorageItem item) {
    storageItems.insert(0, item);
    notifyListeners();
  }

  void updateStorageItem(StorageItem oldItem, StorageItem newItem) {
    final idx = storageItems.indexOf(oldItem);
    if (idx != -1) {
      storageItems[idx] = newItem;
      notifyListeners();
    }
  }

  void deleteStorageItem(StorageItem item) {
    storageItems.remove(item);
    notifyListeners();
  }

  // CRUD Peternak
  void addPeternak(Peternak p) {
    peternaks. insert(0, p);
    notifyListeners();
  }

  Peternak?  getPeternakById(String id) {
    try {
      return peternaks. firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }
}