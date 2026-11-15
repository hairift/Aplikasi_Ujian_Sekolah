import 'dart:async';

import 'package:flutter/material.dart';
import 'package:jagaujian/domain/entitas/pengguna.dart';
import 'package:jagaujian/inti/konstanta/konstanta_aplikasi.dart';
import 'package:jagaujian/inti/wadah_ketergantungan.dart';
import 'package:jagaujian/tampilan/fitur/pengaturan/layar_pengaturan.dart';
import 'package:jagaujian/tampilan/komponen/kartu_editorial.dart';
import 'package:jagaujian/tampilan/komponen/lencana_status.dart';
import 'package:jagaujian/tampilan/komponen/logo_jagaujian.dart';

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
  List<Pengguna> _daftarAkunDemo = const [];
  bool _sedangMuatDemo = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _muatAkunDemo());
  }

  Future<void> _muatAkunDemo() async {
    final wadah = PenyediaWadah.dari(context);
    final daftar = await wadah.repoOtentikasi.ambilDaftarAkunDemo();
    if (!mounted) return;
    setState(() {
      _daftarAkunDemo = daftar;
      _sedangMuatDemo = false;
    });
  }

  @override
  void dispose() {
    _identitasPengendali.dispose();
    _sandiPengendali.dispose();
    _kodeSekolahPengendali.dispose();
    super.dispose();
  }

  Future<void> _prosesMasuk() async {
    if (!(_formKunci.currentState?.validate() ?? false)) return;
    final wadah = PenyediaWadah.dari(context);

    setState(() {
      _sedangMasuk = true;
      _pesanGalat = null;
    });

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
    wadah.aturPenggunaAktif(pengguna);
  }

  Future<void> _masukDenganAkunDemo(Pengguna akun) async {
    final wadah = PenyediaWadah.dari(context);
    unawaited(wadah.layananAudio.bunyikanKlikHalus());

    final sandiDemo = switch (akun.peran) {
      PeranPengguna.admin => 'Admin123!',
      PeranPengguna.guru => 'Guru123!',
      PeranPengguna.siswa => 'Siswa123!',
    };
    _identitasPengendali.text = akun.email;
    _sandiPengendali.text = sandiDemo;
    _kodeSekolahPengendali.text = akun.kodeSekolah;

    await _prosesMasuk();
  }

  @override
  Widget build(BuildContext context) {
    final wadah = PenyediaWadah.dari(context);
    final tema = Theme.of(context);
    final skema = tema.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, batasan) {
            final lebar = batasan.maxWidth;
            final tataDuaKolom = lebar >= 860;

            final headerAksi = Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: LogoJagaUjian(
                    ukuranIkon: 38,
                    tampilkanSubjudul: lebar >= 420,
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: wadah.isModeGelap ? 'Gunakan mode terang' : 'Gunakan mode gelap',
                      onPressed: () {
                        wadah.layananAudio.bunyikanKlikHalus();
                        wadah.gantiModeTema(!wadah.isModeGelap);
                      },
                      icon: Icon(
                        wadah.isModeGelap ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const LayarPengaturan(sebagaiHalamanTerpisah: true),
                          ),
                        );
                      },
                      icon: const Icon(Icons.bug_report_outlined, size: 18),
                      label: Text(lebar >= 400 ? 'Lapor Bug' : 'Bug'),
                    ),
                  ],
                ),
              ],
            );

            final bagianIdentitasDanDemo = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Portal Ujian Terpadu Sekolah',
                  style: tema.textTheme.displaySmall,
                ),
                const SizedBox(height: 10),
                Text(
                  'Satu aplikasi untuk Admin, Guru, dan Siswa jenjang SD, SMP, dan SMA. '
                  'Berjalan secara lokal tanpa biaya langganan dengan pengawasan perangkat aktif.',
                  style: tema.textTheme.bodyLarge?.copyWith(color: skema.onSurfaceVariant),
                ),
                const SizedBox(height: 22),
                KartuEditorial(
                  warnaLatar: skema.surfaceContainerHighest,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const LencanaStatus(
                        label: 'AKUN DEMO UJI COBA',
                        ikon: Icons.science_outlined,
                        nada: NadaLencana.aksen,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Pilih akun di bawah untuk menguji alur tiap peran secara langsung:',
                        style: tema.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      if (_sedangMuatDemo)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
                        )
                      else
                        Column(
                          children: _daftarAkunDemo.map((akun) {
                            final labelPeran = akun.peran == PeranPengguna.siswa
                                ? '${akun.peran.label} ${akun.jenjang.label} (${akun.kelas})'
                                : akun.peran.label;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: KartuEditorial(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                onTap: _sedangMasuk ? null : () => _masukDenganAkunDemo(akun),
                                child: Row(
                                  children: [
                                    Icon(
                                      _ikonPeran(akun.peran),
                                      size: 20,
                                      color: skema.primary,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            akun.namaLengkap,
                                            style: tema.textTheme.labelLarge,
                                          ),
                                          Text(
                                            '$labelPeran • ${akun.email}',
                                            style: tema.textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Uji Akun',
                                      style: tema.textTheme.labelLarge?.copyWith(
                                        color: skema.secondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                    ],
                  ),
                ),
              ],
            );

            final bagianFormulirMasuk = KartuEditorial(
              padding: const EdgeInsets.all(22),
              child: Form(
                key: _formKunci,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Masuk Akun Sekolah', style: tema.textTheme.headlineMedium),
                    const SizedBox(height: 6),
                    Text(
                      'Gunakan NIS, NIP, atau alamat email yang didaftarkan oleh Admin sekolah.',
                      style: tema.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 20),
                    if (_pesanGalat != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: skema.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: skema.error),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.error_outline_rounded, size: 20, color: skema.error),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _pesanGalat!,
                                style: tema.textTheme.bodySmall?.copyWith(color: skema.error),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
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
                      textInputAction: TextInputAction.next,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email atau NIS / NIP',
                        hintText: 'Contoh: sma01@jagaujian.sch.id',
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
                      obscureText: _sembunyikanSandi,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _prosesMasuk(),
                      decoration: InputDecoration(
                        labelText: 'Kata Sandi',
                        hintText: 'Masukkan kata sandi akun Anda',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          tooltip: _sembunyikanSandi ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
                          onPressed: () {
                            setState(() => _sembunyikanSandi = !_sembunyikanSandi);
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
                        _sedangMasuk ? 'Memeriksa Akun...' : 'Masuk ke Ruang Aplikasi',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Kendala masuk atau lupa kata sandi? Hubungi Admin sekolah atau kirim laporan ke ${KonstantaAplikasi.emailUmpanBalik}.',
                      style: tema.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            );

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: lebar < 520 ? 16 : 32,
                vertical: 20,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      headerAksi,
                      const SizedBox(height: 24),
                      if (tataDuaKolom)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 6, child: bagianIdentitasDanDemo),
                            const SizedBox(width: 28),
                            Expanded(flex: 5, child: bagianFormulirMasuk),
                          ],
                        )
                      else ...[
                        bagianFormulirMasuk,
                        const SizedBox(height: 24),
                        bagianIdentitasDanDemo,
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  IconData _ikonPeran(PeranPengguna peran) {
    switch (peran) {
      case PeranPengguna.admin:
        return Icons.admin_panel_settings_outlined;
      case PeranPengguna.guru:
        return Icons.school_outlined;
      case PeranPengguna.siswa:
        return Icons.assignment_ind_outlined;
    }
  }
}
