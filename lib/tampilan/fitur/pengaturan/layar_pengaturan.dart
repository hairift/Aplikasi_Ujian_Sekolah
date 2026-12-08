import 'package:flutter/material.dart';
import 'package:jagaujian/domain/entitas/log_keamanan.dart';
import 'package:jagaujian/domain/entitas/pengguna.dart';
import 'package:jagaujian/domain/entitas/status_perangkat.dart';
import 'package:jagaujian/inti/konstanta/konstanta_aplikasi.dart';
import 'package:jagaujian/inti/layanan/layanan_umpan_balik.dart';
import 'package:jagaujian/inti/wadah_ketergantungan.dart';
import 'package:jagaujian/tampilan/komponen/kartu_editorial.dart';
import 'package:jagaujian/tampilan/komponen/lencana_status.dart';
import 'package:jagaujian/tampilan/komponen/logo_jagaujian.dart';

class LayarPengaturan extends StatefulWidget {
  const LayarPengaturan({super.key, this.sebagaiHalamanTerpisah = false});

  final bool sebagaiHalamanTerpisah;

  @override
  State<LayarPengaturan> createState() => _LayarPengaturanState();
}

class _LayarPengaturanState extends State<LayarPengaturan> {
  final _formKunci = GlobalKey<FormState>();
  final _deskripsiPengendali = TextEditingController();
  String _kategoriBug = 'Antarmuka atau Tata Letak';
  String _tingkatBug = 'Sedang';
  bool _sedangMengirim = false;
  StatusKeamananPerangkat? _statusPerangkat;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _muatStatusPerangkat());
  }

  Future<void> _muatStatusPerangkat() async {
    final wadah = PenyediaWadah.dari(context);
    final status = await wadah.layananKeamanan.periksaKeamananPerangkat();
    if (!mounted) return;
    setState(() => _statusPerangkat = status);
  }

  @override
  void dispose() {
    _deskripsiPengendali.dispose();
    super.dispose();
  }

  Future<void> _kirimLaporanBug() async {
    if (!(_formKunci.currentState?.validate() ?? false)) return;
    final wadah = PenyediaWadah.dari(context);
    final pengguna = wadah.penggunaAktif;

    setState(() => _sedangMengirim = true);
    final diagnostik = wadah.layananUmpanBalik.susunRingkasanDiagnostik(
      namaPengguna: pengguna?.namaLengkap ?? 'Pengguna Tamu',
      peranPengguna: pengguna?.peran.label ?? 'Belum Masuk',
      statusPerangkat: _statusPerangkat,
    );

    final laporan = LaporanUmpanBalik(
      id: 'bug-${DateTime.now().millisecondsSinceEpoch}',
      pengirimEmail: pengguna?.email ?? 'tamu@perangkat.lokal',
      kategori: _kategoriBug,
      tingkat: _tingkatBug,
      deskripsi: _deskripsiPengendali.text.trim(),
      diagnostik: diagnostik,
      waktuIso: DateTime.now().toIso8601String(),
    );

    await wadah.repoKeamanan.simpanLaporanUmpanBalik(laporan);
    final terbuka = await wadah.layananUmpanBalik.bukaKirimEmailBug(
      kategori: _kategoriBug,
      tingkat: _tingkatBug,
      deskripsi: _deskripsiPengendali.text.trim(),
      diagnostik: diagnostik,
    );

    if (!mounted) return;
    setState(() => _sedangMengirim = false);

    if (terbuka) {
      _deskripsiPengendali.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Aplikasi email dibuka ke ${KonstantaAplikasi.emailUmpanBalik} dengan lampiran diagnostik.',
          ),
        ),
      );
    } else {
      final teksSalin = 'Tujuan: ${KonstantaAplikasi.emailUmpanBalik}\n'
          'Kategori: $_kategoriBug ($_tingkatBug)\n'
          'Deskripsi: ${_deskripsiPengendali.text.trim()}\n\n$diagnostik';
      await wadah.layananUmpanBalik.salinKePapanKlip(teksSalin);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tidak ada aplikasi email terpasang. Laporan disimpan lokal dan disalin ke clipboard.',
          ),
        ),
      );
    }
  }

  Future<void> _ujiSimulasiPelanggaran() async {
    final wadah = PenyediaWadah.dari(context);
    await wadah.layananAudio.ujiSuaraAlarmSingkat();
    final pengguna = wadah.penggunaAktif;
    if (pengguna != null) {
      await wadah.repoKeamanan.catatPelanggaran(
        LogPelanggaran(
          id: 'log-uji-${DateTime.now().millisecondsSinceEpoch}',
          idUjian: 'uji-diagnostik',
          judulUjian: 'Uji Diagnostik Audio dan Sensor',
          idSiswa: pengguna.id,
          namaSiswa: pengguna.namaLengkap,
          jenisPelanggaran: 'uji_alarm_pengawas',
          deskripsi: 'Pengujian manual respon alarm anti-mute melalui layar pengaturan.',
          waktuIso: DateTime.now().toIso8601String(),
          tingkat: 'info',
          sudahDitinjau: true,
        ),
      );
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Uji alarm darurat dan suara peringatan dijalankan.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wadah = PenyediaWadah.dari(context);
    final tema = Theme.of(context);
    final skema = tema.colorScheme;
    final pengguna = wadah.penggunaAktif;

    final konten = ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Pengaturan dan Dukungan', style: tema.textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(
          'Atur tampilan, respon audio interaktif, atau kirim laporan kendala langsung ke pengembang.',
          style: tema.textTheme.bodyMedium?.copyWith(color: skema.onSurfaceVariant),
        ),
        const SizedBox(height: 20),

        KartuEditorial(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Preferensi Tampilan dan Audio', style: tema.textTheme.titleMedium),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Mode Gelap'),
                subtitle: const Text('Mengubah latar kertas menjadi mode malam kontras tinggi.'),
                value: wadah.isModeGelap,
                onChanged: (nilai) {
                  wadah.layananAudio.bunyikanKlikHalus();
                  wadah.gantiModeTema(nilai);
                },
              ),
              const Divider(height: 20),
              ListenableBuilder(
                listenable: wadah.layananAudio,
                builder: (context, _) {
                  return SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Suara Umpan Balik Antarmuka'),
                    subtitle: const Text(
                      'Efek suara ketukan dan selesai ujian. Alarm keamanan tetap berbunyi meski dimatikan.',
                    ),
                    value: wadah.layananAudio.suaraInteraktifAktif,
                    onChanged: (nilai) {
                      wadah.layananAudio.aturSuaraInteraktif(nilai);
                      if (nilai) wadah.layananAudio.bunyikanKlikHalus();
                    },
                  );
                },
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                children: [
                  OutlinedButton.icon(
                    onPressed: _ujiSimulasiPelanggaran,
                    icon: const Icon(Icons.volume_up_rounded, size: 18),
                    label: const Text('Uji Suara Alarm Pengawas'),
                  ),
                  if (pengguna?.peran == PeranPengguna.admin)
                    OutlinedButton.icon(
                      onPressed: () async {
                        final lanjut = await showDialog<bool>(
                          context: context,
                          builder: (dialog) => AlertDialog(
                            title: const Text('Pulihkan data demo?'),
                            content: const Text('Seluruh akun, soal, nilai, dan catatan pengawasan di perangkat ini akan diganti dengan data contoh.'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('Batal')),
                              FilledButton(onPressed: () => Navigator.pop(dialog, true), child: const Text('Ganti data lokal')),
                            ],
                          ),
                        );
                        if (lanjut != true || !context.mounted) return;
                        await wadah.basisData.resetKeDataDemo();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Basis data lokal dipulihkan ke data demo.')),
                        );
                        wadah.keluarSesi();
                      },
                      icon: const Icon(Icons.restore_rounded, size: 18),
                      label: const Text('Pulihkan Data Demo Awal'),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        KartuEditorial(
          child: Form(
            key: _formKunci,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.bug_report_outlined, color: skema.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Laporkan Bug ke ${KonstantaAplikasi.emailUmpanBalik}',
                        style: tema.textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Laporan otomatis menyertakan detail perangkat dan status sensor keamanan agar cepat ditangani.',
                  style: tema.textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _kategoriBug,
                  decoration: const InputDecoration(labelText: 'Kategori Kendala'),
                  items: const [
                    DropdownMenuItem(value: 'Antarmuka atau Tata Letak', child: Text('Antarmuka atau Tata Letak')),
                    DropdownMenuItem(value: 'Sensor Anti-Curang atau Alarm', child: Text('Sensor Anti-Curang atau Alarm')),
                    DropdownMenuItem(value: 'Kamera Proctoring', child: Text('Kamera Proctoring')),
                    DropdownMenuItem(value: 'Penilaian atau Bank Soal', child: Text('Penilaian atau Bank Soal')),
                    DropdownMenuItem(value: 'Lainnya', child: Text('Lainnya')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _kategoriBug = v);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _tingkatBug,
                  decoration: const InputDecoration(labelText: 'Tingkat Dampak'),
                  items: const [
                    DropdownMenuItem(value: 'Ringan', child: Text('Ringan (Gangguan kecil)')),
                    DropdownMenuItem(value: 'Sedang', child: Text('Sedang (Menghambat sebagian alur)')),
                    DropdownMenuItem(value: 'Kritis', child: Text('Kritis (Ujian tidak dapat dijalankan)')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _tingkatBug = v);
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _deskripsiPengendali,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Jelaskan Kronologi Kendala',
                    hintText: 'Tuliskan langkah kejadian dan layar tempat kendala muncul...',
                  ),
                  validator: (nilai) {
                    if (nilai == null || nilai.trim().length < 10) {
                      return 'Mohon tuliskan deskripsi kendala minimal 10 karakter.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: _sedangMengirim ? null : _kirimLaporanBug,
                  icon: const Icon(Icons.mail_outline_rounded, size: 18),
                  label: Text(
                    _sedangMengirim ? 'Menyiapkan Laporan...' : 'Kirim Laporan ke ${KonstantaAplikasi.emailUmpanBalik}',
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),

        KartuEditorial(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LogoJagaUjian(ukuranIkon: 38),
              const SizedBox(height: 12),
              const Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  LencanaStatus(
                    label: 'Gratis Pakai untuk Sekolah',
                    ikon: Icons.verified_user_outlined,
                    nada: NadaLencana.aman,
                  ),
                  LencanaStatus(
                    label: 'Lisensi Milik ${KonstantaAplikasi.pemilikLisensi}',
                    ikon: Icons.gavel_outlined,
                    nada: NadaLencana.netral,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'JagaUjian ${KonstantaAplikasi.versiAplikasi} menyimpan soal, nilai, dan catatan pengawasan '
                'di perangkat ini. Setiap sistem memiliki kemampuan pengawasan yang berbeda.',
                style: tema.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );

    if (!widget.sebagaiHalamanTerpisah) return konten;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan dan Lapor Bug')),
      body: SafeArea(child: konten),
    );
  }
}
