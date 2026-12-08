import 'dart:async';

import 'package:flutter/material.dart';
import 'package:jagaujian/inti/konstanta/konstanta_aplikasi.dart';
import 'package:jagaujian/inti/wadah_ketergantungan.dart';

class LayarMasuk extends StatefulWidget {
  const LayarMasuk({super.key});

  @override
  State<LayarMasuk> createState() => _LayarMasukState();
}

class _LayarMasukState extends State<LayarMasuk> {
  final _formKunci = GlobalKey<FormState>();
  final _identitasPengendali = TextEditingController();
  final _sandiPengendali = TextEditingController();
  final _kodeSekolahPengendali = TextEditingController(
    text: KonstantaAplikasi.kodeSekolahBawaan,
  );

  bool _sembunyikanSandi = true;
  bool _sedangMasuk = false;
  String? _pesanGalat;
  @override
  void dispose() {
    _identitasPengendali.dispose();
    _sandiPengendali.dispose();
    _kodeSekolahPengendali.dispose();
    super.dispose();
  }

  Future<void> _prosesMasuk() async {
    if (_sedangMasuk || !(_formKunci.currentState?.validate() ?? false)) return;
    final wadah = PenyediaWadah.dari(context);

    setState(() {
      _sedangMasuk = true;
      _pesanGalat = null;
    });

    try {
      final pengguna = await wadah.repoOtentikasi.masuk(
        identitas: _identitasPengendali.text,
        kataSandi: _sandiPengendali.text,
        kodeSekolah: _kodeSekolahPengendali.text,
      );

      if (!mounted) return;
      setState(() => _sedangMasuk = false);

      if (pengguna == null) {
        setState(() {
          _pesanGalat = 'Identitas, kata sandi, atau kode sekolah tidak cocok. Periksa kembali data masuk Anda.';
        });
        return;
      }

      unawaited(wadah.layananAudio.bunyikanKlikHalus());
      if (ModalRoute.of(context)?.isCurrent == true) {
        Navigator.pop(context, pengguna);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _sedangMasuk = false;
          _pesanGalat = 'Akun gagal diperiksa. Coba masuk kembali.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Portal ujian')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: AutofillGroup(
                child: Form(
                  key: _formKunci,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                        Icons.account_circle_outlined,
                        color: tema.colorScheme.primary,
                        size: 42,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Masuk akun sekolah',
                        style: tema.textTheme.displaySmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Gunakan akun yang diberikan oleh admin sekolah Anda.',
                        style: tema.textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 28),
                      if (_pesanGalat != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              _pesanGalat!,
                              style: TextStyle(color: tema.colorScheme.error),
                            ),
                          ),
                        ),
                      TextFormField(
                        controller: _kodeSekolahPengendali,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Kode Sekolah',
                          hintText: 'Contoh: SMAN1-NUSANTARA',
                          prefixIcon: Icon(Icons.apartment_outlined),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Kode sekolah wajib diisi.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _identitasPengendali,
                        autofillHints: const [AutofillHints.username],
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email atau NIS / NIP',
                          hintText: 'Nomor induk atau alamat email',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Email atau nomor induk wajib diisi.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _sandiPengendali,
                        autofillHints: const [AutofillHints.password],
                        obscureText: _sembunyikanSandi,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _prosesMasuk(),
                        decoration: InputDecoration(
                          labelText: 'Kata Sandi',
                          hintText: 'Masukkan kata sandi akun Anda',
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            tooltip: _sembunyikanSandi
                                ? 'Tampilkan kata sandi'
                                : 'Sembunyikan kata sandi',
                            onPressed: () {
                              setState(
                                () => _sembunyikanSandi = !_sembunyikanSandi,
                              );
                            },
                            icon: Icon(
                              _sembunyikanSandi
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return 'Kata sandi wajib diisi.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: _sedangMasuk ? null : _prosesMasuk,
                        child: Text(
                          _sedangMasuk ? 'Memeriksa Akun...' : 'Masuk',
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Lupa kata sandi? Hubungi admin sekolah Anda.',
                        style: tema.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
