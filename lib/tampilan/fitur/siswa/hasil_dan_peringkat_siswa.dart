import 'package:flutter/material.dart';
import 'package:jagaujian/domain/entitas/hasil_ujian.dart';
import 'package:jagaujian/domain/entitas/pengguna.dart';
import 'package:jagaujian/inti/utilitas/format_indonesia.dart';
import 'package:jagaujian/inti/wadah_ketergantungan.dart';
import 'package:jagaujian/tampilan/komponen/kartu_editorial.dart';
import 'package:jagaujian/tampilan/komponen/lencana_status.dart';
import 'package:jagaujian/tampilan/komponen/panel_status_data.dart';

class HasilDanPeringkatSiswa extends StatefulWidget {
  const HasilDanPeringkatSiswa({super.key, required this.pengguna});

  final Pengguna pengguna;

  @override
  State<HasilDanPeringkatSiswa> createState() => _HasilDanPeringkatSiswaState();
}

class _HasilDanPeringkatSiswaState extends State<HasilDanPeringkatSiswa> {
  bool _sedangMemuat = true;
  List<HasilUjian> _daftarHasil = const [];
  List<PeringkatSiswa> _daftarPeringkat = const [];
  double _rataRata = 0;
  JenjangSekolah? _filterJenjang;

  @override
  void initState() {
    super.initState();
    _filterJenjang = widget.pengguna.jenjang;
    WidgetsBinding.instance.addPostFrameCallback((_) => _muatData());
  }

  Future<void> _muatData() async {
    setState(() => _sedangMemuat = true);
    final wadah = PenyediaWadah.dari(context);
    final hasil = await wadah.repoHasil.ambilHasilSiswa(widget.pengguna.id);
    final peringkat = await wadah.repoHasil.ambilPeringkat(filterJenjang: _filterJenjang);
    final rata = await wadah.repoHasil.hitungRataRataSiswa(widget.pengguna.id);

    if (!mounted) return;
    setState(() {
      _daftarHasil = hasil;
      _daftarPeringkat = peringkat;
      _rataRata = rata;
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
          judul: 'Memuat Rapor dan Peringkat',
          penjelasan: 'Menghitung rata-rata nilai dan menyusun peringkat kelas...',
        ),
      );
    }

    final peringkatSaya = _daftarPeringkat
        .where((p) => p.idSiswa == widget.pengguna.id)
        .firstOrNull;
    final urutanKronologis = _daftarHasil.reversed.toList();

    return RefreshIndicator(
      onRefresh: _muatData,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Rapor Akademik dan Peringkat', style: tema.textTheme.headlineMedium),
          const SizedBox(height: 6),
          Text(
            'Rekap otomatis nilai ujian, catatan remedial guru, dan peringkat antar siswa.',
            style: tema.textTheme.bodyMedium?.copyWith(color: skema.onSurfaceVariant),
          ),
          const SizedBox(height: 18),

          KartuEditorial(
            warnaLatar: skema.surfaceContainerHighest,
            padding: const EdgeInsets.all(18),
            child: Wrap(
              spacing: 24,
              runSpacing: 12,
              children: [
                _AngkaRingkas(
                  label: 'Rata-Rata Nilai',
                  nilai: _daftarHasil.isEmpty ? '-' : FormatIndonesia.formatNilai(_rataRata),
                ),
                _AngkaRingkas(
                  label: 'Ujian Selesai',
                  nilai: '${_daftarHasil.length}',
                ),
                _AngkaRingkas(
                  label: 'Peringkat Jenjang',
                  nilai: peringkatSaya == null ? '-' : '#${peringkatSaya.peringkat}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          if (urutanKronologis.isNotEmpty) ...[
            KartuEditorial(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bagaimana perkembangan nilai ujian Anda dari waktu ke waktu?',
                    style: tema.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Menampilkan nilai akhir tiap ujian yang telah Anda selesaikan.',
                    style: tema.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 148,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _PelukisGrafikNilai(
                        daftarNilai: urutanKronologis.map((e) => e.nilaiAkhir).toList(),
                        warnaGaris: skema.primary,
                        warnaTitik: skema.secondary,
                        warnaGrid: skema.outlineVariant,
                        warnaLabel: skema.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
          ],

          Text('Riwayat Nilai Ujian', style: tema.textTheme.titleLarge),
          const SizedBox(height: 10),
          if (_daftarHasil.isEmpty)
            const PanelStatusData(
              jenis: JenisStatusData.kosong,
              judul: 'Belum Ada Nilai Ujian',
              penjelasan: 'Selesaikan ujian pertama Anda untuk melihat hasil dan rata-rata di sini.',
            )
          else
            ..._daftarHasil.map((h) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: KartuEditorial(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(h.judulUjian, style: tema.textTheme.titleMedium),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            FormatIndonesia.formatNilai(h.nilaiAkhir),
                            style: tema.textTheme.headlineMedium?.copyWith(color: skema.primary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${h.mataPelajaran} • Benar ${h.jumlahBenar}/${h.totalSoal} • '
                        'Selesai ${FormatIndonesia.formatTanggalWaktuIso(h.selesaiPadaIso)}',
                        style: tema.textTheme.bodySmall,
                      ),
                      if (h.nilaiSudahDiedit || h.isRemedial || h.catatanGuru.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            if (h.isRemedial)
                              const LencanaStatus(
                                label: 'Nilai Remedial',
                                ikon: Icons.edit_note_rounded,
                                nada: NadaLencana.aksen,
                              ),
                            if (h.nilaiSudahDiedit && !h.isRemedial)
                              const LencanaStatus(
                                label: 'Diperbarui Guru',
                                ikon: Icons.verified_outlined,
                                nada: NadaLencana.aman,
                              ),
                          ],
                        ),
                        if (h.catatanGuru.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Catatan Guru: ${h.catatanGuru}',
                            style: tema.textTheme.bodySmall?.copyWith(color: skema.secondary),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              );
            }),

          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(child: Text('Papan Peringkat', style: tema.textTheme.titleLarge)),
              DropdownButton<JenjangSekolah?>(
                value: _filterJenjang,
                items: [
                  const DropdownMenuItem(value: null, child: Text('Semua Jenjang')),
                  ...JenjangSekolah.values.map(
                    (j) => DropdownMenuItem(value: j, child: Text('Jenjang ${j.label}')),
                  ),
                ],
                onChanged: (nilai) {
                  setState(() => _filterJenjang = nilai);
                  _muatData();
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_daftarPeringkat.isEmpty)
            const PanelStatusData(
              jenis: JenisStatusData.kosong,
              judul: 'Belum Ada Data Peringkat',
              penjelasan: 'Peringkat akan terbentuk otomatis setelah ada siswa yang menyelesaikan ujian.',
            )
          else
            ..._daftarPeringkat.map((p) {
              final adalahSaya = p.idSiswa == widget.pengguna.id;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: KartuEditorial(
                  warnaLatar: adalahSaya ? skema.primary.withValues(alpha: 0.08) : skema.surface,
                  warnaBatas: adalahSaya ? skema.primary : skema.outlineVariant,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: p.peringkat == 1 ? skema.tertiary : skema.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '#${p.peringkat}',
                          style: tema.textTheme.labelLarge?.copyWith(
                            color: p.peringkat == 1 ? skema.onTertiary : skema.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              adalahSaya ? '${p.namaSiswa} (Anda)' : p.namaSiswa,
                              style: tema.textTheme.titleMedium,
                            ),
                            Text(
                              '${p.jenjang.label} • ${p.kelas} • ${p.jumlahUjianSelesai} ujian',
                              style: tema.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        FormatIndonesia.formatNilai(p.rataRataNilai),
                        style: tema.textTheme.titleLarge?.copyWith(color: skema.primary),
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

class _AngkaRingkas extends StatelessWidget {
  const _AngkaRingkas({required this.label, required this.nilai});

  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: tema.textTheme.bodySmall),
        const SizedBox(height: 2),
        Text(nilai, style: tema.textTheme.displaySmall),
      ],
    );
  }
}

class _PelukisGrafikNilai extends CustomPainter {
  _PelukisGrafikNilai({
    required this.daftarNilai,
    required this.warnaGaris,
    required this.warnaTitik,
    required this.warnaGrid,
    required this.warnaLabel,
  });

  final List<double> daftarNilai;
  final Color warnaGaris;
  final Color warnaTitik;
  final Color warnaGrid;
  final Color warnaLabel;

  @override
  void paint(Canvas canvas, Size size) {
    const paddingKiri = 30.0;
    const paddingAtas = 12.0;
    const paddingBawah = 24.0;
    final tinggiGrafik = size.height - paddingAtas - paddingBawah;
    final lebarGrafik = size.width - paddingKiri - 16;

    final catGrid = Paint()
      ..color = warnaGrid
      ..strokeWidth = 1;

    for (final batas in [0, 50, 100]) {
      final y = paddingAtas + tinggiGrafik * (1 - batas / 100.0);
      canvas.drawLine(Offset(paddingKiri, y), Offset(size.width - 12, y), catGrid);
      final tp = TextPainter(
        text: TextSpan(
          text: '$batas',
          style: TextStyle(fontSize: 11, color: warnaLabel, fontFamily: 'JetBrainsMono'),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - 7));
    }

    if (daftarNilai.isEmpty) return;

    final titik = <Offset>[];
    for (var i = 0; i < daftarNilai.length; i++) {
      final x = daftarNilai.length == 1
          ? paddingKiri + lebarGrafik / 2
          : paddingKiri + (lebarGrafik * i / (daftarNilai.length - 1));
      final y = paddingAtas + tinggiGrafik * (1 - (daftarNilai[i].clamp(0, 100) / 100.0));
      titik.add(Offset(x, y));
    }

    final catGaris = Paint()
      ..color = warnaGaris
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    if (titik.length > 1) {
      final jalur = Path()..moveTo(titik.first.dx, titik.first.dy);
      for (var i = 1; i < titik.length; i++) {
        jalur.lineTo(titik[i].dx, titik[i].dy);
      }
      canvas.drawPath(jalur, catGaris);
    }

    final catTitik = Paint()..color = warnaTitik;
    for (var i = 0; i < titik.length; i++) {
      canvas.drawCircle(titik[i], 5, catTitik);
      final tp = TextPainter(
        text: TextSpan(
          text: FormatIndonesia.formatNilai(daftarNilai[i]),
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: warnaLabel),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(titik[i].dx - tp.width / 2, size.height - 16));
    }
  }

  @override
  bool shouldRepaint(covariant _PelukisGrafikNilai oldDelegate) =>
      oldDelegate.daftarNilai != daftarNilai;
}
