import 'package:flutter/material.dart';

import '/models.dart';
import '/state/distributor_state.dart';

class RegisterPeternakPage extends StatefulWidget {
  const RegisterPeternakPage({super. key});

  @override
  State<RegisterPeternakPage> createState() => _RegisterPeternakPageState();
}

class _RegisterPeternakPageState extends State<RegisterPeternakPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _noHpCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _lokasiCtrl = TextEditingController();

  @override
  void dispose() {
    _namaCtrl.dispose();
    _noHpCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl. dispose();
    _lokasiCtrl.dispose();
    super.dispose();
  }

  void _register() {
    if (! (_formKey.currentState?.validate() ?? false)) return;

    final newPeternak = Peternak(
      id: 'P${DateTime.now().millisecondsSinceEpoch}',
      nama: _namaCtrl.text. trim(),
      noHp: _noHpCtrl.text.trim(),
      username: _usernameCtrl.text. trim(),
      lokasi: _lokasiCtrl.text.trim(),
      aktif: true,
    );

    distributorState.addPeternak(newPeternak);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Peternak ${newPeternak.nama} berhasil didaftarkan')),
    );

    // Reset form
    _formKey.currentState?.reset();
    _namaCtrl.clear();
    _noHpCtrl.clear();
    _usernameCtrl.clear();
    _passwordCtrl.clear();
    _lokasiCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftarkan Peternak Baru'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets. all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Form Pendaftaran Peternak',
                    style: Theme. of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight. w700),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _namaCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nama Lengkap',
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Harus diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _noHpCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'No. HP',
                      prefixIcon: Icon(Icons.phone),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ?  'Harus diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _usernameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      prefixIcon: Icon(Icons.account_circle),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Harus diisi';
                      if (v.length < 4) return 'Minimal 4 karakter';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Harus diisi';
                      if (v.length < 6) return 'Minimal 6 karakter';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _lokasiCtrl,
                    minLines: 2,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Lokasi Peternakan',
                      prefixIcon: Icon(Icons.location_on),
                      alignLabelWithHint: true,
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Harus diisi' : null,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton. icon(
                      onPressed: _register,
                      icon: const Icon(Icons.save),
                      label: const Text('Simpan & Buat Akun'),
                    ),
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