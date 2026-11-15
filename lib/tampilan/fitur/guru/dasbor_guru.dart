import 'package:flutter/material.dart';
import 'package:jagaujian/domain/entitas/log_keamanan.dart';
import 'package:jagaujian/domain/entitas/pengguna.dart';
import 'package:jagaujian/domain/entitas/ujian.dart';
import 'package:jagaujian/inti/utilitas/format_indonesia.dart';
import 'package:jagaujian/inti/wadah_ketergantungan.dart';
import 'package:jagaujian/tampilan/komponen/kartu_editorial.dart';
import 'package:jagaujian/tampilan/komponen/lencana_status.dart';
import 'package:jagaujian/tampilan/komponen/panel_status_data.dart';

class DasborGuru extends StatefulWidget {
  const DasborGuru({
    super.key,
    required this.pengguna,
    required this.padaBukaTabUjian,
    required this.padaBukaTabPengawasan,
  });

  final Pengguna pengguna;
  final VoidCallback padaBukaTabUjian;
  final VoidCallback padaBukaTabPengawasan;

  @override
  State<DasborGuru> createState() => _DasborGuruState();
}

class _DasborGuruState extends State<DasborGuru> {
  bool _sedangMemuat = true;
  List<Ujian> _daftarUjian = const [];
  List<LogPelanggaran> _logPelanggaran = const [];
  int _jumlahHasil = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _muatData());
  }

  Future<void> _muatData() async {
    setState(() => _sedangMemuat = true);
    final wadah = PenyediaWadah.dari(context);
    final ujian = await wadah.repoUjian.ambilSemuaUjian();
    final log = await wadah.repoKeamanan.ambilSemuaLogPelanggaran();
    final hasil = await wadah.repoHasil.ambilSemuaHasil();

    if (!mounted) return;
    setState(() {
      _daftarUjian = ujian;
      _logPelanggaran = log;
      _jumlahHasil = hasil.length;
      _sedangMemuat = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final skema = tema.colorScheme;

    if (_sedangMemuat) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: PanelStatusData(
          jenis: JenisStatusData.memuat,
          judul: 'Memuat Ruang Guru',
          penjelasan: 'Mengambil jadwal ujian, log pengawasan, dan rekap nilai...',
        ),
      );
    }

    final belumDitinjau = _logPelanggaran.where((l) => !l.sudahDitinjau).toList();
    final ujianAktif = _daftarUjian.where((u) => u.status == StatusUjian.aktif).toList();

    return RefreshIndicator(
      onRefresh: _muatData,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Ruang Kerja Guru', style: tema.textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(
            '${widget.pengguna.namaLengkap} • NIP ${widget.pengguna.nomorInduk}',
            style: tema.textTheme.bodyMedium?.copyWith(color: skema.onSurfaceVariant),
          ),
          const SizedBox(height: 18),

          KartuEditorial(
            warnaLatar: belumDitinjau.isNotEmpty
                ? skema.error.withValues(alpha: 0.08)
                : skema.surfaceContainerHighest,
            warnaBatas: belumDitinjau.isNotEmpty ? skema.error : skema.outlineVariant,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LencanaStatus(
                  label: belumDitinjau.isNotEmpty
                      ? '${belumDitinjau.length} Pelanggaran Perlu Tinjauan'
                      : 'Tidak Ada Insiden Baru',
                  ikon: belumDitinjau.isNotEmpty
                      ? Icons.warning_amber_rounded
                      : Icons.verified_user_outlined,
                  nada: belumDitinjau.isNotEmpty ? NadaLencana.bahaya : NadaLencana.aman,
                ),
                const SizedBox(height: 10),
                Text(
                  belumDitinjau.isNotEmpty
                      ? 'Ada catatan keluar fokus atau pelanggaran perangkat yang belum ditinjau pengampu.'
                      : 'Seluruh sesi ujian berjalan tertib. Anda dapat mengelola bank soal atau merekap nilai.',
                  style: tema.textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: widget.padaBukaTabPengawasan,
                      icon: const Icon(Icons.visibility_outlined, size: 18),
                      label: const Text('Tinjau Pengawasan dan Nilai'),
                    ),
                    OutlinedButton.icon(
                      onPressed: widget.padaBukaTabUjian,
                      icon: const Icon(Icons.note_add_outlined, size: 18),
                      label: const Text('Kelola Ujian dan Bank Soal'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _KartuAngkaGuru(
                judul: 'Ujian Aktif',
                nilai: '${ujianAktif.length} paket',
              ),
              _KartuAngkaGuru(
                judul: 'Total Ujian',
                nilai: '${_daftarUjian.length} paket',
              ),
              _KartuAngkaGuru(
                judul: 'Nilai Masuk',
                nilai: '$_jumlahHasil siswa',
              ),
            ],
          ),
          const SizedBox(height: 22),

          Text('Peringatan Pengawasan Terbaru', style: tema.textTheme.titleLarge),
          const SizedBox(height: 10),
          if (_logPelanggaran.isEmpty)
            const PanelStatusData(
              jenis: JenisStatusData.kosong,
              judul: 'Belum Ada Catatan Pelanggaran',
              penjelasan:
                  'Saat siswa keluar layar, membuka overlay, atau terdeteksi multi-wajah, log akan tampil di sini.',
            )
          else
            ..._logPelanggaran.take(5).map((log) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: KartuEditorial(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: LencanaStatus(
                                label: log.jenisPelanggaran,
                                ikon: Icons.shield_outlined,
                                nada: log.tingkat == 'kritis'
                                    ? NadaLencana.bahaya
                                    : NadaLencana.peringatan,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            FormatIndonesia.formatTanggalWaktuIso(log.waktuIso),
                            style: tema.textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('${log.namaSiswa} • ${log.judulUjian}', style: tema.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(log.deskripsi, style: tema.textTheme.bodySmall),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _KartuAngkaGuru extends StatelessWidget {
  const _KartuAngkaGuru({required this.judul, required this.nilai});

  final String judul;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return SizedBox(
      width: 170,
      child: KartuEditorial(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(judul, style: tema.textTheme.bodySmall),
            const SizedBox(height: 4),
            Text(nilai, style: tema.textTheme.titleLarge),
          ],
        ),
      ),
    );
  }
}
