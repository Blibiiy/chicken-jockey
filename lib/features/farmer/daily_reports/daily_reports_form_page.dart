import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../state/app_state.dart';
import '../../../models.dart';

class DailyReportFormPage extends StatefulWidget {
  const DailyReportFormPage({super.key});

  @override
  State<DailyReportFormPage> createState() => _DailyReportFormPageState();
}

class _DailyReportFormPageState extends State<DailyReportFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _pakanCtrl = TextEditingController();
  final _matiCtrl = TextEditingController();
  final _airCtrl = TextEditingController();
  final _vitaminCtrl = TextEditingController();
  final _catatanCtrl = TextEditingController();

  // NEW: kontrol tanggal
  final _dateCtrl = TextEditingController();
  DateTime _date = DateTime.now();

  String _kesehatan = 'Baik';
  DailyReport? _editing;

  @override
  void initState() {
    super.initState();
    // set default date text
    _dateCtrl.text = DateFormat('dd MMM yyyy').format(_date);

    // Arg untuk edit
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map && args['report'] is DailyReport) {
        _editing = args['report'] as DailyReport;
        _fillFrom(_editing!);
        setState(() {});
      }
    });
  }

  void _fillFrom(DailyReport r) {
    _date = r.date;
    _dateCtrl.text = DateFormat('dd MMM yyyy').format(_date);
    _pakanCtrl.text = r.pakanKg.toString();
    _matiCtrl.text = r.matiEkor.toString();
    _airCtrl.text = r.airLiter.toString();
    _vitaminCtrl.text = r.vitaminBotol.toString();
    _catatanCtrl.text = r.catatan;
    _kesehatan = r.kesehatan;
  }

  @override
  void dispose() {
    _pakanCtrl.dispose();
    _matiCtrl.dispose();
    _airCtrl.dispose();
    _vitaminCtrl.dispose();
    _catatanCtrl.dispose();
    _dateCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final first = DateTime(
      appState.batch.bibitMasuk.year,
      appState.batch.bibitMasuk.month,
      appState.batch.bibitMasuk.day,
    );
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: first,
      lastDate: DateTime(today.year, today.month, today.day),
      helpText: 'Pilih Tanggal Laporan',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (selected != null) {
      setState(() {
        _date = selected;
        _dateCtrl.text = DateFormat('dd MMM yyyy').format(_date);
      });
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final updated = DailyReport(
      date: _date,
      pakanKg: double.parse(_pakanCtrl.text.replaceAll(',', '.')),
      matiEkor: int.parse(_matiCtrl.text),
      kesehatan: _kesehatan,
      airLiter: double.parse(_airCtrl.text.replaceAll(',', '.')),
      vitaminBotol: int.parse(_vitaminCtrl.text),
      catatan: _catatanCtrl.text,
    );

    if (_editing == null) {
      appState.addDailyReport(
        date: updated.date, // NEW: gunakan tanggal pilihan
        pakanKg: updated.pakanKg,
        matiEkor: updated.matiEkor,
        airLiter: updated.airLiter,
        vitaminBotol: updated.vitaminBotol,
        kesehatan: updated.kesehatan,
        catatan: updated.catatan,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Laporan dibuat')),
      );
    } else {
      appState.updateDailyReport(original: _editing!, updated: updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Laporan diperbarui')),
      );
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = _editing != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Laporan' : 'Form Laporan Harian'),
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
                  // NEW: Field tanggal
                  TextFormField(
                    controller: _dateCtrl,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Tanggal Laporan',
                      prefixIcon: Icon(Icons.event),
                    ),
                    onTap: _pickDate,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _pakanCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Pakan Terpakai (kg)',
                          ),
                          validator: _numberRequired,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _airCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Konsumsi Air (L)',
                          ),
                          validator: _numberRequired,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _matiCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Jumlah Ayam Mati',
                          ),
                          validator: _intRequired,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _vitaminCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Vitamin Terpakai (botol)',
                          ),
                          validator: _intRequired,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _kesehatan,
                    items: const [
                      DropdownMenuItem(value: 'Baik', child: Text('Baik')),
                      DropdownMenuItem(value: 'Cukup', child: Text('Cukup')),
                      DropdownMenuItem(value: 'Kurang', child: Text('Kurang')),
                    ],
                    onChanged: (v) => setState(() => _kesehatan = v ?? 'Baik'),
                    decoration: const InputDecoration(labelText: 'Kesehatan Ayam'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _catatanCtrl,
                    minLines: 3,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      labelText: 'Catatan Kondisi',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.save),
                      label: Text(isEdit ? 'Simpan Perubahan' : 'Simpan'),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _numberRequired(String? v) {
    if (v == null || v.trim().isEmpty) return 'Harus diisi';
    final d = double.tryParse(v.replaceAll(',', '.'));
    if (d == null) return 'Masukkan angka yang valid';
    if (d < 0) return 'Tidak boleh negatif';
    return null;
  }

  String? _intRequired(String? v) {
    if (v == null || v.trim().isEmpty) return 'Harus diisi';
    final i = int.tryParse(v);
    if (i == null) return 'Masukkan bilangan bulat';
    if (i < 0) return 'Tidak boleh negatif';
    return null;
  }
}