import 'package:flutter/material.dart';

import '../../../models.dart';
import '../../../state/app_state.dart';

class RequestFormPage extends StatefulWidget {
  const RequestFormPage({super.key});

  @override
  State<RequestFormPage> createState() => _RequestFormPageState();
}

class _RequestFormPageState extends State<RequestFormPage> {
  final _formKey = GlobalKey<FormState>();

  // Satu halaman bisa punya banyak item request
  final List<_RequestItem> _items = [_RequestItem()];

  // Unit default per jenis permintaan
  static const Map<RequestType, String> _units = {
    RequestType.pakan: 'kg',
    RequestType.vitamin: 'botol',
    RequestType.obat: 'box',
    RequestType.peralatan: 'unit',
  };

  // Daftar pilihan peralatan
  static const List<String> equipmentOptions = [
    'Lampu Brooder',
    'Tempat Pakan',
    'Tempat Minum',
    'Kandang Portable',
    'Kipas Ventilasi',
    'Termometer Digital',
    'Timbangan',
    'Sprayer Disinfektan',
  ];

  void _addItem() {
    setState(() {
      _items.add(_RequestItem());
    });
  }

  void _removeItem(int index) {
    if (_items.length == 1) return; // minimal 1 form
    setState(() {
      final it = _items.removeAt(index);
      it.dispose();
    });
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    int created = 0;
    for (final it in _items) {
      final qty = double.parse(it.qtyCtrl.text.replaceAll(',', '.'));
      final unit = _units[it.type]!;
      final r = SupplyRequest(
        id: 'REQ-${DateTime.now().millisecondsSinceEpoch}-${created + 1}',
        date: DateTime.now(),
        type: it.type,
        quantity: qty,
        unit: unit,
        note: it.noteCtrl.text,
        equipmentName: it.type == RequestType.peralatan ? it.equipmentName : null,
        status: RequestStatus.menunggu,
      );
      appState.addRequest(r);
      created++;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Berhasil mengirim $created request kebutuhan. Status: Menunggu.'),
      ),
    );

    Navigator.pop(context);
  }

  @override
  void dispose() {
    for (final it in _items) {
      it.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Request Kebutuhan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // Daftar baris form dinamis
                  for (int i = 0; i < _items.length; i++) ...[
                    _RequestItemForm(
                      index: i,
                      item: _items[i],
                      units: _units,
                      equipmentOptions: equipmentOptions,
                      onRemove: _items.length > 1 ? () => _removeItem(i) : null,
                      onTypeChanged: (t) => setState(() => _items[i].type = t),
                      onEquipmentChanged: (value) =>
                          setState(() => _items[i].equipmentName = value),
                    ),
                    if (i != _items.length - 1) const Divider(height: 28),
                  ],

                  const SizedBox(height: 12),

                  // BAGIAN AKSI BAWAH adaptif
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final addRow = Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton.filledTonal(
                            tooltip: 'Tambah Form Request',
                            onPressed: _addItem,
                            icon: const Icon(Icons.add),
                          ),
                          const SizedBox(width: 8),
                          const Text('Tambah form request lagi'),
                        ],
                      );

                      final submitBtn = FilledButton.icon(
                        onPressed: _submit,
                        icon: const Icon(Icons.send),
                        label: const Text('Submit'),
                      );

                      if (constraints.maxWidth < 400) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            addRow,
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: submitBtn,
                            ),
                          ],
                        );
                      }

                      return Row(
                        children: [
                          addRow,
                          const Spacer(),
                          submitBtn,
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RequestItem {
  RequestType type = RequestType.pakan;
  final TextEditingController qtyCtrl = TextEditingController();
  final TextEditingController noteCtrl = TextEditingController();
  String? equipmentName; // NEW

  void dispose() {
    qtyCtrl.dispose();
    noteCtrl.dispose();
  }
}

class _RequestItemForm extends StatelessWidget {
  final int index;
  final _RequestItem item;
  final Map<RequestType, String> units;
  final List<String> equipmentOptions;
  final VoidCallback? onRemove;
  final ValueChanged<RequestType>? onTypeChanged;
  final ValueChanged<String?>? onEquipmentChanged;

  const _RequestItemForm({
    super.key,
    required this.index,
    required this.item,
    required this.units,
    required this.equipmentOptions,
    this.onRemove,
    this.onTypeChanged,
    this.onEquipmentChanged,
  });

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
    final unit = units[item.type]!;
    final isPeralatan = item.type == RequestType.peralatan;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Request ${index + 1}',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            if (onRemove != null)
              IconButton(
                tooltip: 'Hapus form ini',
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline),
              ),
          ],
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<RequestType>(
          value: item.type,
          items: RequestType.values
              .map(
                (t) => DropdownMenuItem(
                  value: t,
                  child: Text(_typeText(t)),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v != null) {
              onTypeChanged?.call(v);
              // Reset equipmentName ketika bukan peralatan
              if (v != RequestType.peralatan) onEquipmentChanged?.call(null);
            }
          },
          decoration: const InputDecoration(labelText: 'Jenis Permintaan'),
        ),
        if (isPeralatan) ...[
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: item.equipmentName,
            items: equipmentOptions
                .map(
                  (e) => DropdownMenuItem(
                    value: e,
                    child: Text(e),
                  ),
                )
                .toList(),
            onChanged: onEquipmentChanged,
            decoration:
                const InputDecoration(labelText: 'Nama Peralatan (wajib)'),
            validator: (v) {
              if (item.type == RequestType.peralatan && (v == null || v.isEmpty)) {
                return 'Pilih peralatan';
              }
              return null;
            },
          ),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: item.qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Jumlah',
                  suffixText: unit,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Harus diisi';
                  final d = double.tryParse(v.replaceAll(',', '.'));
                  if (d == null || d <= 0) return 'Masukkan angka > 0';
                  return null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: item.noteCtrl,
                decoration: const InputDecoration(
                  labelText: 'Catatan',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}