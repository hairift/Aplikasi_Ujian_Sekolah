import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jagaujian/domain/entitas/hasil_ujian.dart';
import 'package:jagaujian/domain/entitas/log_keamanan.dart';
import 'package:jagaujian/inti/utilitas/format_indonesia.dart';
import 'package:jagaujian/inti/wadah_ketergantungan.dart';
import 'package:jagaujian/tampilan/komponen/kartu_editorial.dart';
import 'package:jagaujian/tampilan/komponen/lencana_status.dart';
import 'package:jagaujian/tampilan/komponen/panel_status_data.dart';

class PengawasanDanNilaiGuru extends StatefulWidget {
  const PengawasanDanNilaiGuru({super.key});

  @override
  State<PengawasanDanNilaiGuru> createState() => _PengawasanDanNilaiGuruState();
}

class _PengawasanDanNilaiGuruState extends State<PengawasanDanNilaiGuru> {
  int _indeksSegmen = 0;
  bool _sedangMemuat = true;
  List<HasilUjian> _daftarHasil = const [];
  List<LogPelanggaran> _daftarLog = const [];
  List<BuktiFotoProctoring> _daftarFoto = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _muatData());
  }

  Future<void> _muatData() async {
    setState(() => _sedangMemuat = true);
    final wadah = PenyediaWadah.dari(context);
    final hasil = await wadah.repoHasil.ambilSemuaHasil();
    final log = await wadah.repoKeamanan.ambilSemuaLogPelanggaran();
    final foto = await wadah.repoKeamanan.ambilSemuaBuktiFoto();

    if (!mounted) return;
    setState(() {
      _daftarHasil = hasil;
      _daftarLog = log;
      _daftarFoto = foto;
      _sedangMemuat = false;
    });
  }

  Future<void> _editNilaiSiswa(HasilUjian hasil) async {
    final nilaiCtrl = TextEditingController(text: FormatIndonesia.formatNilai(hasil.nilaiAkhir));
    final catatanCtrl = TextEditingController(text: hasil.catatanGuru);
    var isRemedial = hasil.isRemedial;

    final simpan = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) {
          return AlertDialog(
            title: Text('Ubah Nilai: ${hasil.namaSiswa}'),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${hasil.judulUjian} • Nilai Otomatis Awal: ${FormatIndonesia.formatNilai(hasil.nilaiOtomatis)}'),
                  const SizedBox(height: 14),
                  TextField(
                    controller: nilaiCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Nilai Akhir Baru (0 - 100)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Tandai sebagai Nilai Remedial'),
                    value: isRemedial,
                    onChanged: (v) => setStateDialog(() => isRemedial = v ?? false),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: catatanCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Catatan Guru (tampil di rapor siswa)',
                      hintText: 'Contoh: Penyesuaian setelah perbaikan tugas remedial.',
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Simpan Nilai'),
              ),
            ],
          );
        },
      ),
    );

    if (simpan != true || !mounted) return;
    final parsed = double.tryParse(nilaiCtrl.text.trim().replaceAll(',', '.')) ?? hasil.nilaiAkhir;
    final nilaiBaru = parsed.clamp(0.0, 100.0);

    await PenyediaWadah.dari(context).repoHasil.perbaruiNilaiGuru(
          idHasil: hasil.id,
          nilaiBaru: nilaiBaru,
          isRemedial: isRemedial,
          catatanGuru: catatanCtrl.text.trim(),
        );
    await _muatData();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Nilai siswa dan peringkat telah diperbarui.')),
    );
  }

  Future<void> _salinCsvRekap() async {
    final wadah = PenyediaWadah.dari(context);
    final csv = wadah.repoHasil.buatCsvRekapNilai(_daftarHasil);
    await Clipboard.setData(ClipboardData(text: csv));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Rekap nilai CSV disalin ke papan klip (siap ditempel ke Excel).')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final wadah = PenyediaWadah.dari(context);

    return RefreshIndicator(
      onRefresh: _muatData,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Pengawasan dan Penilaian', style: tema.textTheme.headlineMedium),
          const SizedBox(height: 6),
          Text(
            'Tinjau log keamanan, foto kamera proctoring, dan perbarui nilai remedial siswa.',
            style: tema.textTheme.bodySmall,
          ),
          const SizedBox(height: 16),

          SegmentedButton<int>(
            segments: [
              ButtonSegment(
                value: 0,
                icon: const Icon(Icons.grading_outlined, size: 18),
                label: Text('Nilai & Remedial (${_daftarHasil.length})'),
              ),
              ButtonSegment(
                value: 1,
                icon: const Icon(Icons.shield_outlined, size: 18),
                label: Text('Log & Foto (${_daftarLog.length + _daftarFoto.length})'),
              ),
            ],
            selected: {_indeksSegmen},
            onSelectionChanged: (pilihan) => setState(() => _indeksSegmen = pilihan.first),
          ),
          const SizedBox(height: 18),

          if (_sedangMemuat)
            const PanelStatusData(
              jenis: JenisStatusData.memuat,
              judul: 'Memuat Data Pengawasan',
              penjelasan: 'Mengambil rekap nilai dan catatan sensor keamanan...',
            )
          else if (_indeksSegmen == 0) ...[
            if (_daftarHasil.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: _salinCsvRekap,
                    icon: const Icon(Icons.table_view_outlined, size: 18),
                    label: const Text('Salin Rekap Nilai (CSV)'),
                  ),
                ),
              ),
            if (_daftarHasil.isEmpty)
              const PanelStatusData(
                jenis: JenisStatusData.kosong,
                judul: 'Belum Ada Nilai Masuk',
                penjelasan: 'Hasil ujian akan otomatis tersimpan setelah siswa mengumpulkan jawaban.',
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
                              child: Text(
                                '${h.namaSiswa} (${h.kelasSiswa})',
                                style: tema.textTheme.titleMedium,
                              ),
                            ),
                            Text(
                              FormatIndonesia.formatNilai(h.nilaiAkhir),
                              style: tema.textTheme.headlineMedium?.copyWith(
                                color: tema.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${h.judulUjian} • Pelanggaran: ${h.jumlahPelanggaran}x',
                          style: tema.textTheme.bodySmall,
                        ),
                        if (h.jawabanEsaiRingkas.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Jawaban Esai: ${h.jawabanEsaiRingkas}',
                            style: tema.textTheme.bodySmall,
                          ),
                        ],
                        if (h.catatanGuru.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text('Catatan: ${h.catatanGuru}', style: tema.textTheme.bodySmall),
                        ],
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () => _editNilaiSiswa(h),
                              icon: const Icon(Icons.edit_outlined, size: 17),
                              label: const Text('Edit Nilai / Remedial'),
                            ),
                            if (h.isRemedial)
                              const LencanaStatus(
                                label: 'Remedial',
                                ikon: Icons.edit_note_rounded,
                                nada: NadaLencana.aksen,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ] else ...[
            Text('Log Pelanggaran Keamanan', style: tema.textTheme.titleLarge),
            const SizedBox(height: 10),
            if (_daftarLog.isEmpty)
              const PanelStatusData(
                jenis: JenisStatusData.kosong,
                judul: 'Tidak Ada Log Pelanggaran',
                penjelasan: 'Belum ada aktivitas mencurigakan yang tercatat dari perangkat siswa.',
              )
            else
              ..._daftarLog.map((log) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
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
                                  label: log.jenisPelanggaran,
                                  ikon: Icons.warning_amber_rounded,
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
                        const SizedBox(height: 10),
                        if (log.sudahDitinjau)
                          const LencanaStatus(
                            label: 'Sudah Ditinjau Guru',
                            ikon: Icons.check_circle_outline,
                            nada: NadaLencana.aman,
                          )
                        else
                          OutlinedButton(
                            onPressed: () async {
                              await wadah.repoKeamanan.tandaiLogDitinjau(log.id);
                              await _muatData();
                            },
                            child: const Text('Tandai Sudah Ditinjau'),
                          ),
                      ],
                    ),
                  ),
                );
              }),
            const SizedBox(height: 20),
            Text('Galeri Foto Proctoring Berkala', style: tema.textTheme.titleLarge),
            const SizedBox(height: 10),
            if (_daftarFoto.isEmpty)
              const PanelStatusData(
                jenis: JenisStatusData.kosong,
                judul: 'Belum Ada Foto Pengawasan',
                penjelasan: 'Foto berkala dari kamera depan akan muncul di sini saat ujian mobile berlangsung.',
              )
            else
              ..._daftarFoto.map((foto) {
                final berkasAda = foto.jalurBerkas.isNotEmpty && File(foto.jalurBerkas).existsSync();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: KartuEditorial(
                    child: Row(
                      children: [
                        if (berkasAda)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(foto.jalurBerkas),
                              width: 68,
                              height: 68,
                              fit: BoxFit.cover,
                            ),
                          )
                        else
                          Container(
                            width: 68,
                            height: 68,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: tema.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.camera_alt_outlined),
                          ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(foto.namaSiswa, style: tema.textTheme.titleMedium),
                              Text(
                                'Wajah terdeteksi: ${foto.jumlahWajahTerdeteksi} • ${foto.statusKeterangan}',
                                style: tema.textTheme.bodySmall,
                              ),
                              Text(
                                FormatIndonesia.formatTanggalWaktuIso(foto.waktuIso),
                                style: tema.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ],
      ),
    );
  }
}
