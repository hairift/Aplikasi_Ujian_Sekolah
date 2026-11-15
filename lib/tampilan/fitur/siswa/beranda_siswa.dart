import 'package:flutter/material.dart';
import 'package:jagaujian/domain/entitas/hasil_ujian.dart';
import 'package:jagaujian/domain/entitas/pengguna.dart';
import 'package:jagaujian/domain/entitas/ujian.dart';
import 'package:jagaujian/inti/utilitas/format_indonesia.dart';
import 'package:jagaujian/inti/wadah_ketergantungan.dart';
import 'package:jagaujian/tampilan/fitur/siswa/prasyarat_keamanan_layar.dart';
import 'package:jagaujian/tampilan/komponen/kartu_editorial.dart';
import 'package:jagaujian/tampilan/komponen/lencana_status.dart';
import 'package:jagaujian/tampilan/komponen/panel_status_data.dart';

class BerandaSiswa extends StatefulWidget {
  const BerandaSiswa({
    super.key,
    required this.pengguna,
    required this.padaBukaTabHasil,
  });

  final Pengguna pengguna;
  final VoidCallback padaBukaTabHasil;

  @override
  State<BerandaSiswa> createState() => _BerandaSiswaState();
}

class _BerandaSiswaState extends State<BerandaSiswa> {
  bool _sedangMemuat = true;
  String? _galat;
  List<Ujian> _daftarUjian = const [];
  Map<String, HasilUjian> _petaHasilSelesai = const {};
  double _rataRataNilai = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _muatData());
  }

  Future<void> _muatData() async {
    setState(() {
      _sedangMemuat = true;
      _galat = null;
    });
    try {
      final wadah = PenyediaWadah.dari(context);
      final ujian = await wadah.repoUjian.ambilSemuaUjian(
        filterJenjang: widget.pengguna.jenjang,
        hanyaAktif: true,
      );
      final hasil = await wadah.repoHasil.ambilHasilSiswa(widget.pengguna.id);
      final rataRata = await wadah.repoHasil.hitungRataRataSiswa(widget.pengguna.id);

      final peta = <String, HasilUjian>{};
      for (final item in hasil) {
        peta[item.idUjian] = item;
      }

      if (!mounted) return;
      setState(() {
        _daftarUjian = ujian;
        _petaHasilSelesai = peta;
        _rataRataNilai = rataRata;
        _sedangMemuat = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _galat = 'Gagal memuat jadwal ujian dari basis data lokal ($err).';
        _sedangMemuat = false;
      });
    }
  }

  Future<void> _bukaPrasyaratUjian(Ujian ujian) async {
    final wadah = PenyediaWadah.dari(context);
    await wadah.layananAudio.bunyikanKlikHalus();
    if (!mounted) return;
    final selesaiBaru = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => PrasyaratKeamananLayar(
          ujian: ujian,
          pengguna: widget.pengguna,
        ),
      ),
    );
    await _muatData();
    if (selesaiBaru == true && mounted) {
      widget.padaBukaTabHasil();
    }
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
          judul: 'Memuat Jadwal Ujian',
          penjelasan: 'Mengambil daftar ujian aktif untuk jenjang dan kelas Anda...',
        ),
      );
    }

    if (_galat != null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: PanelStatusData(
          jenis: JenisStatusData.galat,
          judul: 'Jadwal Ujian Gagal Dimuat',
          penjelasan: _galat!,
          labelAksi: 'Coba Muat Ulang',
          aksi: _muatData,
        ),
      );
    }

    final ujianBelumDikerjakan = _daftarUjian
        .where((u) => !_petaHasilSelesai.containsKey(u.id))
        .toList();
    final ujianPrioritas = ujianBelumDikerjakan.isNotEmpty ? ujianBelumDikerjakan.first : null;

    return RefreshIndicator(
      onRefresh: _muatData,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Halo, ${widget.pengguna.namaLengkap}',
            style: tema.textTheme.headlineMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Jenjang ${widget.pengguna.jenjang.label} • Kelas ${widget.pengguna.kelas} • NIS ${widget.pengguna.nomorInduk}',
            style: tema.textTheme.bodyMedium?.copyWith(color: skema.onSurfaceVariant),
          ),
          const SizedBox(height: 18),

          if (ujianPrioritas != null) ...[
            KartuEditorial(
              warnaLatar: skema.primary,
              warnaBatas: skema.primary,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: skema.tertiary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'UJIAN SIAP DIKERJAKAN',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tema.textTheme.bodySmall?.copyWith(
                              color: skema.onTertiary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${ujianPrioritas.durasiMenit} menit',
                        style: tema.textTheme.labelLarge?.copyWith(color: skema.onPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    ujianPrioritas.judul,
                    style: tema.textTheme.titleLarge?.copyWith(
                      color: skema.onPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${ujianPrioritas.mataPelajaran} • ${ujianPrioritas.jumlahSoal} butir soal • Pengampu: ${ujianPrioritas.namaGuruPembuat}',
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: skema.onPrimary.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: skema.tertiary,
                      foregroundColor: skema.onTertiary,
                    ),
                    onPressed: () => _bukaPrasyaratUjian(ujianPrioritas),
                    icon: const Icon(Icons.shield_outlined, size: 18),
                    label: const Text('Periksa Perangkat dan Mulai Ujian'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
          ],

          KartuEditorial(
            warnaLatar: skema.surfaceContainerHighest,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            onTap: widget.padaBukaTabHasil,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Rata-Rata Nilai Kumulatif Anda', style: tema.textTheme.bodySmall),
                      const SizedBox(height: 2),
                      Text(
                        _petaHasilSelesai.isEmpty
                            ? 'Belum ada ujian selesai'
                            : '${FormatIndonesia.formatNilai(_rataRataNilai)} (${_petaHasilSelesai.length} ujian selesai)',
                        style: tema.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                Text(
                  'Lihat Rapor',
                  style: tema.textTheme.labelLarge?.copyWith(color: skema.secondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          Text('Daftar Jadwal Ujian ${widget.pengguna.jenjang.label}', style: tema.textTheme.titleLarge),
          const SizedBox(height: 12),

          if (_daftarUjian.isEmpty)
            PanelStatusData(
              jenis: JenisStatusData.kosong,
              judul: 'Belum Ada Ujian Aktif',
              penjelasan:
                  'Guru pengampu belum menerbitkan jadwal ujian aktif untuk jenjang ${widget.pengguna.jenjang.label}.',
              labelAksi: 'Periksa Lagi',
              aksi: _muatData,
            )
          else
            ..._daftarUjian.map((ujian) {
              final hasil = _petaHasilSelesai[ujian.id];
              final sudahSelesai = hasil != null;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: KartuEditorial(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: LencanaStatus(
                                label: sudahSelesai
                                    ? 'Selesai • Nilai ${FormatIndonesia.formatNilai(hasil.nilaiAkhir)}'
                                    : 'Belum Dikerjakan',
                                ikon: sudahSelesai
                                    ? Icons.check_circle_outline_rounded
                                    : Icons.pending_actions_outlined,
                                nada: sudahSelesai ? NadaLencana.aman : NadaLencana.peringatan,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('${ujian.durasiMenit} mnt', style: tema.textTheme.bodySmall),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(ujian.judul, style: tema.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        '${ujian.mataPelajaran} • Kelas ${ujian.kelasTarget} • ${ujian.jumlahSoal} soal',
                        style: tema.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      if (sudahSelesai)
                        OutlinedButton(
                          onPressed: widget.padaBukaTabHasil,
                          child: const Text('Lihat Nilai dan Peringkat'),
                        )
                      else
                        FilledButton(
                          onPressed: () => _bukaPrasyaratUjian(ujian),
                          child: const Text('Masuk ke Pemeriksaan Keamanan'),
                        ),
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
