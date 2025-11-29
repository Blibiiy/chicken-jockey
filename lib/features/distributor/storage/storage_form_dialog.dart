import 'package:flutter/material.dart';

import '../../../models.dart';
import '../../../state/distributor_state.dart';

class StorageFormDialog extends StatefulWidget {
  final StorageItem? item; // null = tambah baru, non-null = edit

  const StorageFormDialog({super.key, this.item});

  @override
  State<StorageFormDialog> createState() => _StorageFormDialogState();
}

class _StorageFormDialogState extends State<StorageFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaCtrl;
  late final TextEditingController _jumlahCtrl;
  late final TextEditingController _unitCtrl;
  late StorageItemType _type;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _type = item?. type ?? StorageItemType.pakan;
    _namaCtrl = TextEditingController(text: item?.nama ?? '');
    _jumlahCtrl = TextEditingController(text: item?.jumlah.toString() ??  '');
    _unitCtrl = TextEditingController(text: item?.unit ?? 'kg');
  }

  @override
  void dispose() {
    _namaCtrl. dispose();
    _jumlahCtrl.dispose();
    _unitCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (! (_formKey.currentState?.validate() ?? false)) return;

    final newItem = StorageItem(
      id: widget.item?.id ??  'S${DateTime.now().millisecondsSinceEpoch}',
      type: _type,
      nama: _namaCtrl. text. trim(),
      jumlah: double.parse(_jumlahCtrl.text.replaceAll(',', '.')),
      unit: _unitCtrl. text.trim(),
      lastUpdate: DateTime.now(),
    );

    if (widget.item == null) {
      distributorState.addStorageItem(newItem);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Item ditambahkan ke storage')),
      );
    } else {
      distributorState.updateStorageItem(widget.item!, newItem);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Item diperbarui')),
      );
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.item != null;

    return AlertDialog(
      title: Text(isEdit ? 'Edit Item Storage' : 'Tambah Item Storage'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<StorageItemType>(
                value: _type,
                items: StorageItemType.values
                    .map((t) => DropdownMenuItem(
                          value: t,
                          child: Text(_typeText(t)),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _type = v);
                },
                decoration: const InputDecoration(labelText: 'Jenis Item'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _namaCtrl,
                decoration: const InputDecoration(labelText: 'Nama Item'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Harus diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _jumlahCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Jumlah Stok'),
                validator: (v) {
                  if (v == null || v. trim().isEmpty) return 'Harus diisi';
                  final d = double.tryParse(v.replaceAll(',', '.'));
                  if (d == null || d < 0) return 'Masukkan angka valid >= 0';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _unitCtrl,
                decoration: const InputDecoration(labelText: 'Satuan'),
                validator: (v) =>
                    (v == null || v. trim().isEmpty) ? 'Harus diisi' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(isEdit ? 'Simpan' : 'Tambah'),
        ),
      ],
    );
  }

  String _typeText(StorageItemType t) {
    return switch (t) {
      StorageItemType.pakan => 'Pakan',
      StorageItemType.bibit => 'Bibit',
      StorageItemType.vitamin => 'Vitamin',
      StorageItemType.obat => 'Obat',
      StorageItemType.peralatan => 'Peralatan',
    };
  }
}