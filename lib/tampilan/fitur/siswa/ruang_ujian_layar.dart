import 'dart:async';

import 'package:flutter/material.dart';
import 'package:jagaujian/domain/entitas/hasil_ujian.dart';
import 'package:jagaujian/domain/entitas/log_keamanan.dart';
import 'package:jagaujian/domain/entitas/pengaturan_keamanan.dart';
import 'package:jagaujian/domain/entitas/pengguna.dart';
import 'package:jagaujian/domain/entitas/soal.dart';
import 'package:jagaujian/domain/entitas/status_perangkat.dart';
import 'package:jagaujian/domain/entitas/ujian.dart';
import 'package:jagaujian/inti/utilitas/format_indonesia.dart';
import 'package:jagaujian/inti/utilitas/pengacak_deterministik.dart';
import 'package:jagaujian/inti/utilitas/penghitung_nilai.dart';
import 'package:jagaujian/inti/wadah_ketergantungan.dart';
import 'package:jagaujian/tampilan/komponen/kartu_editorial.dart';
import 'package:jagaujian/tampilan/komponen/lencana_status.dart';
import 'package:jagaujian/tampilan/komponen/panel_status_data.dart';
import 'package:jagaujian/tampilan/komponen/watermark_dinamis.dart';

class RuangUjianLayar extends StatefulWidget {
  const RuangUjianLayar({
    super.key,
    required this.ujian,
    required this.pengguna,
    required this.kebijakan,
  });

  final Ujian ujian;
  final Pengguna pengguna;
  final KebijakanKeamananGlobal kebijakan;

  @override
  State<RuangUjianLayar> createState() => _RuangUjianLayarState();
}

class _RuangUjianLayarState extends State<RuangUjianLayar> with WidgetsBindingObserver {
  bool _sedangMemuat = true;
  bool _gagalPengawasan = false;
  bool _sudahDikumpulkan = false;
  List<Soal> _daftarSoal = const [];
  int _indeksSoalAktif = 0;

  final Map<String, String> _jawabanSiswa = {};
  final Set<String> _soalRaguRagu = {};
  final Map<String, TextEditingController> _pengendaliEsai = {};

  late int _sisaDetik;
  int _detikTerpakai = 0;
  bool _peringatanLimaMenitSudah = false;

  Timer? _timerHitungMundur;
  Timer? _timerPembersihClipboard;
  Timer? _timerProctoringKamera;
  StreamSubscription<PeristiwaKeamanan>? _subPeristiwa;

  bool _terkunciPelanggaran = false;
  String _alasanTerkunci = '';
  int _jumlahPelanggaran = 0;
  final _pinPengendali = TextEditingController();
  String? _galatPin;
  String _statusProctoringTerakhir = 'Pengawasan aktif';

  WadahKetergantungan? _wadahTersimpan;

  @override
  void initState() {
    super.initState();
    _sisaDetik = widget.ujian.durasiMenit * 60;
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _inisialisasiUjian());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _wadahTersimpan = PenyediaWadah.dari(context);
  }

  Future<void> _inisialisasiUjian() async {
    final wadah = PenyediaWadah.dari(context);
    final soalMentah = await wadah.repoUjian.ambilSoalUjian(widget.ujian.id);
    if (!mounted) return;
    final paket = PengacakDeterministik.siapkanPaketSoalSiswa(
      daftarSoalAsli: soalMentah,
      idSiswa: widget.pengguna.id,
      idUjian: widget.ujian.id,
      acakSoal: widget.ujian.acakSoal,
      acakOpsi: widget.ujian.acakOpsi,
    );

    for (final s in paket) {
      if (s.jenis == JenisSoal.esai) {
        _pengendaliEsai[s.id] = TextEditingController();
      }
    }

    final siap = await wadah.layananKeamanan.mulaiModeUjian(
      aktifkanLockTask: widget.kebijakan.wajibLockTask,
      wajibFokusPenuh: true,
    );
    if (!mounted) return;
    if (!siap) {
      setState(() { _gagalPengawasan = true; _sedangMemuat = false; });
      return;
    }
    await wadah.layananKeamanan.bersihkanClipboard();
    if (!mounted) return;

    _subPeristiwa = wadah.layananKeamanan.pantauPeristiwaKeamanan().listen((peristiwa) {
      if (!mounted || _sudahDikumpulkan) return;
      _tanganiPelanggaran(peristiwa.jenis, peristiwa.pesan);
    }, onError: (Object _) {
      if (mounted && !_sudahDikumpulkan) _tanganiPelanggaran('kanal_terputus', 'Kanal pengawasan perangkat terputus. Hubungi pengawas.');
    });

    _timerHitungMundur = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _sudahDikumpulkan) return;
      setState(() {
        _detikTerpakai++;
        if (_sisaDetik > 0) _sisaDetik--;
      });

      if (_sisaDetik == 300 && !_peringatanLimaMenitSudah) {
        _peringatanLimaMenitSudah = true;
        wadah.layananAudio.bunyikanPeringatanWaktu();
      }
      if (_sisaDetik <= 0) {
        _kumpulkanUjian(otomatis: true);
      }
    });

    _timerPembersihClipboard = Timer.periodic(const Duration(seconds: 15), (_) {
      wadah.layananKeamanan.bersihkanClipboard();
    });

    if (widget.ujian.wajibKameraProctoring && wadah.layananKamera.sedangSiap) {
      final interval = widget.kebijakan.intervalProctoringDetik.clamp(15, 300);
      _timerProctoringKamera = Timer.periodic(Duration(seconds: interval), (_) {
        _jalankanProctoringKamera();
      });
    }

    if (!mounted) return;
    setState(() {
      _daftarSoal = paket;
      _sedangMemuat = false;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_sudahDikumpulkan || _sedangMemuat || _terkunciPelanggaran) return;
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _tanganiPelanggaran(
        'keluar_aplikasi',
        'Siswa terdeteksi keluar atau meminimalkan aplikasi sebelum ujian diselesaikan.',
      );
    }
  }

  Future<void> _jalankanProctoringKamera() async {
    if (_sudahDikumpulkan || !mounted) return;
    final wadah = PenyediaWadah.dari(context);
    final hasil = await wadah.layananKamera.ambilDanAnalisisWajah(
      idUjian: widget.ujian.id,
      idSiswa: widget.pengguna.id,
    );
    if (!hasil.berhasil || !mounted) return;

    await wadah.repoKeamanan.simpanBuktiFoto(
      BuktiFotoProctoring(
        id: 'foto-${DateTime.now().microsecondsSinceEpoch}-$_jumlahPelanggaran',
        idUjian: widget.ujian.id,
        idSiswa: widget.pengguna.id,
        namaSiswa: widget.pengguna.namaLengkap,
        jalurBerkas: hasil.jalurBerkas,
        jumlahWajahTerdeteksi: hasil.jumlahWajah,
        statusKeterangan: hasil.keterangan,
        waktuIso: DateTime.now().toIso8601String(),
      ),
    );

    if (!mounted) return;
    setState(() => _statusProctoringTerakhir = hasil.keterangan);

    if (hasil.jumlahWajah > 1) {
      await _tanganiPelanggaran('multitarget_wajah', hasil.keterangan);
    } else if (hasil.jumlahWajah == 0) {
      await wadah.repoKeamanan.catatPelanggaran(
        LogPelanggaran(
          id: 'log-${DateTime.now().millisecondsSinceEpoch}',
          idUjian: widget.ujian.id,
          judulUjian: widget.ujian.judul,
          idSiswa: widget.pengguna.id,
          namaSiswa: widget.pengguna.namaLengkap,
          jenisPelanggaran: 'wajah_tidak_terlihat',
          deskripsi: hasil.keterangan,
          waktuIso: DateTime.now().toIso8601String(),
          tingkat: 'peringatan',
        ),
      );
      await wadah.layananKeamanan.ucapkanPeringatan(
        'Perhatian, wajah Anda tidak terdeteksi di depan kamera.',
      );
    }
  }

  Future<void> _tanganiPelanggaran(String jenis, String pesan) async {
    if (_sudahDikumpulkan || _terkunciPelanggaran) return;
    final wadah = PenyediaWadah.dari(context);

    setState(() {
      _jumlahPelanggaran++;
      _terkunciPelanggaran = true;
      _alasanTerkunci = pesan;
      _galatPin = null;
    });

    await wadah.repoKeamanan.catatPelanggaran(
      LogPelanggaran(
        id: 'log-${DateTime.now().microsecondsSinceEpoch}-$_jumlahPelanggaran',
        idUjian: widget.ujian.id,
        judulUjian: widget.ujian.judul,
        idSiswa: widget.pengguna.id,
        namaSiswa: widget.pengguna.namaLengkap,
        jenisPelanggaran: jenis,
        deskripsi: pesan,
        waktuIso: DateTime.now().toIso8601String(),
        tingkat: 'kritis',
      ),
    );

    await wadah.layananAudio.bunyikanAlarmPelanggaran(
      pesanSuara: 'Peringatan! Anda terdeteksi melanggar aturan ujian. $pesan Harap panggil pengawas.',
    );
  }

  Future<void> _bukaKunciDenganPinPengawas() async {
    final wadah = PenyediaWadah.dari(context);
    final pinMasuk = _pinPengendali.text.trim();
    final pinCocok = pinMasuk == widget.ujian.pinPengawas ||
        pinMasuk == widget.kebijakan.pinPengawasUtama;

    if (!pinCocok) {
      setState(() => _galatPin = 'PIN pengawas tidak sesuai.');
      return;
    }

    _pinPengendali.clear();
    setState(() {
      _terkunciPelanggaran = false;
      _galatPin = null;
    });
    await wadah.layananAudio.hentikanAlarmPelanggaran();
    if (!mounted) return;

    if (_jumlahPelanggaran >= widget.ujian.maksPelanggaran) {
      await _kumpulkanUjian(otomatis: true);
    }
  }

  Future<void> _konfirmasiKumpulkan() async {
    final jumlahTerjawab = _jawabanSiswa.values.where((v) => v.trim().isNotEmpty).length;
    final lanjut = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kumpulkan Ujian Sekarang?'),
        content: Text(
          'Anda telah menjawab $jumlahTerjawab dari ${_daftarSoal.length} soal. '
          'Setelah dikumpulkan, nilai akan langsung dihitung dan Anda tidak dapat mengubah jawaban.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Periksa Lagi'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Ya, Kumpulkan'),
          ),
        ],
      ),
    );
    if (lanjut == true) {
      await _kumpulkanUjian(otomatis: false);
    }
  }

  Future<void> _kumpulkanUjian({required bool otomatis}) async {
    if (_sudahDikumpulkan) return;
    _sudahDikumpulkan = true;
    _timerHitungMundur?.cancel();
    _timerPembersihClipboard?.cancel();
    _timerProctoringKamera?.cancel();

    final wadah = PenyediaWadah.dari(context);
    await wadah.layananAudio.hentikanAlarmPelanggaran();
    await wadah.layananKeamanan.akhiriModeUjian();
    await wadah.layananKamera.lepaskan();

    final ringkasan = PenghitungNilai.hitung(
      daftarSoal: _daftarSoal,
      jawabanSiswa: _jawabanSiswa,
    );

    final hasil = HasilUjian(
      id: 'hsl-${DateTime.now().millisecondsSinceEpoch}',
      idUjian: widget.ujian.id,
      judulUjian: widget.ujian.judul,
      mataPelajaran: widget.ujian.mataPelajaran,
      idSiswa: widget.pengguna.id,
      namaSiswa: widget.pengguna.namaLengkap,
      kelasSiswa: widget.pengguna.kelas,
      jenjang: widget.pengguna.jenjang,
      nilaiOtomatis: ringkasan.nilaiSkalaSeratus,
      nilaiAkhir: ringkasan.nilaiSkalaSeratus,
      jumlahBenar: ringkasan.jumlahBenar,
      totalSoal: _daftarSoal.length,
      durasiDetikDipakai: _detikTerpakai,
      jumlahPelanggaran: _jumlahPelanggaran,
      selesaiPadaIso: DateTime.now().toIso8601String(),
      jawabanEsaiRingkas: ringkasan.ringkasanEsai,
    );

    await wadah.repoHasil.simpanHasil(hasil);
    await wadah.layananAudio.bunyikanUjianSelesai();

    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(otomatis ? 'Ujian Diselesaikan Otomatis' : 'Ujian Berhasil Dikumpulkan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nilai Sementara Anda: ${FormatIndonesia.formatNilai(hasil.nilaiAkhir)}',
              style: Theme.of(ctx).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text('Jawaban Benar: ${hasil.jumlahBenar} dari ${hasil.totalSoal} butir soal'),
            Text('Predikat: ${PenghitungNilai.tentukanPredikat(hasil.nilaiAkhir)}'),
            Text('Catatan Pelanggaran: ${hasil.jumlahPelanggaran} kali'),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Lihat Rapor dan Peringkat'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  void _bukaMenuPengawas() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Panel Pengawas Ruangan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Status proctoring: $_statusProctoringTerakhir'),
            const SizedBox(height: 6),
            Text('Pelanggaran tercatat: $_jumlahPelanggaran / ${widget.ujian.maksPelanggaran}'),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(ctx).pop();
                PenyediaWadah.dari(context).layananKeamanan.picuSimulasiPelanggaran(
                      jenis: 'fokus_hilang',
                      pesan: 'Simulasi deteksi jendela mengambang / keluar fokus layar.',
                    );
              },
              icon: const Icon(Icons.notifications_active_outlined, size: 18),
              label: const Text('Uji Alarm Keluar Fokus'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timerHitungMundur?.cancel();
    _timerPembersihClipboard?.cancel();
    _timerProctoringKamera?.cancel();
    _subPeristiwa?.cancel();
    _pinPengendali.dispose();
    for (final c in _pengendaliEsai.values) {
      c.dispose();
    }
    _wadahTersimpan?.layananAudio.hentikanAlarmPelanggaran();
    _wadahTersimpan?.layananKeamanan.akhiriModeUjian();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final skema = tema.colorScheme;
    final ukuranTeksSoal = widget.pengguna.jenjang == JenjangSekolah.sd ? 18.0 : 16.5;

    if (_gagalPengawasan) {
      return Scaffold(appBar: AppBar(title: const Text('Periksa perangkat')),body: SafeArea(child: Padding(padding: const EdgeInsets.all(20),
        child: PanelStatusData(jenis: JenisStatusData.galat, judul: 'Pengawasan belum aktif',penjelasan: 'Panggil pengawas dan ulangi pemeriksaan sebelum memulai ujian.',labelAksi: 'Kembali', aksi: () => Navigator.pop(context,false)))));
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_sudahDikumpulkan && !_terkunciPelanggaran) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tombol kembali dikunci selama ujian berlangsung. Selesaikan ujian terlebih dahulu.'),
            ),
          );
        }
      },
      child: SelectionContainer.disabled(
        child: Stack(
          children: [
            Scaffold(
              appBar: AppBar(
                automaticallyImplyLeading: false,
                title: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: _sisaDetik <= 300
                            ? skema.error.withValues(alpha: 0.14)
                            : skema.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _sisaDetik <= 300 ? skema.error : skema.outlineVariant,
                        ),
                      ),
                      child: Text(
                        FormatIndonesia.formatTimerDetik(_sisaDetik),
                        style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: _sisaDetik <= 300 ? skema.error : skema.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.ujian.mataPelajaran,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                actions: [
                  IconButton(
                    tooltip: 'Panel Pengawas dan Uji Sensor',
                    onPressed: _bukaMenuPengawas,
                    icon: const Icon(Icons.shield_outlined),
                  ),
                  TextButton(
                    onPressed: _daftarSoal.isEmpty ? null : _konfirmasiKumpulkan,
                    child: const Text('Kumpulkan'),
                  ),
                ],
              ),
              body: SafeArea(
                child: _sedangMemuat
                    ? const Padding(
                        padding: EdgeInsets.all(20),
                        child: PanelStatusData(
                          jenis: JenisStatusData.memuat,
                          judul: 'Menyiapkan Ruang Ujian Terkunci',
                          penjelasan: 'Mengacak soal dan mengaktifkan pengawasan layar...',
                        ),
                      )
                    : _daftarSoal.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(20),
                            child: PanelStatusData(
                              jenis: JenisStatusData.kosong,
                              judul: 'Soal Belum Tersedia',
                              penjelasan: 'Guru belum menambahkan butir soal untuk ujian ini.',
                              labelAksi: 'Kembali',
                              aksi: () => Navigator.of(context).pop(false),
                            ),
                          )
                        : _bangunKontenSoal(tema, skema, ukuranTeksSoal),
              ),
            ),

            // Lapisan watermark dinamis di atas seluruh ruang soal tanpa menghalangi sentuhan.
            Positioned.fill(
              child: WatermarkDinamis(
                teksIdentitas: '${widget.pengguna.namaLengkap} (${widget.pengguna.nomorInduk})',
                kodeSesi: '${widget.pengguna.kelas} • ${widget.ujian.id}',
              ),
            ),

            if (_terkunciPelanggaran) _bangunOverlayPenguncian(tema, skema),
          ],
        ),
      ),
    );
  }

  Widget _bangunKontenSoal(ThemeData tema, ColorScheme skema, double ukuranTeksSoal) {
    final soalAktif = _daftarSoal[_indeksSoalAktif];
    final sedangRagu = _soalRaguRagu.contains(soalAktif.id);
    final jawabanAktif = _jawabanSiswa[soalAktif.id] ?? '';

    return Column(
      children: [
        // Strip nomor soal yang dapat digulir horizontal dengan tombol >= 44dp
        Container(
          height: 60,
          decoration: BoxDecoration(
            color: skema.surface,
            border: Border(bottom: BorderSide(color: skema.outlineVariant)),
          ),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: _daftarSoal.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, idx) {
              final s = _daftarSoal[idx];
              final aktif = idx == _indeksSoalAktif;
              final terjawab = (_jawabanSiswa[s.id] ?? '').trim().isNotEmpty;
              final ragu = _soalRaguRagu.contains(s.id);

              final Color latarChip;
              final Color teksChip;
              if (aktif) {
                latarChip = skema.primary;
                teksChip = skema.onPrimary;
              } else if (ragu) {
                latarChip = skema.tertiary;
                teksChip = skema.onTertiary;
              } else if (terjawab) {
                latarChip = skema.secondary;
                teksChip = skema.onSecondary;
              } else {
                latarChip = skema.surfaceContainerHighest;
                teksChip = skema.onSurface;
              }

              return InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => setState(() => _indeksSoalAktif = idx),
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: latarChip,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: aktif ? skema.primary : skema.outlineVariant,
                    ),
                  ),
                  child: Text(
                    '${idx + 1}',
                    style: tema.textTheme.labelLarge?.copyWith(color: teksChip),
                  ),
                ),
              );
            },
          ),
        ),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    LencanaStatus(
                      label: 'Soal ${_indeksSoalAktif + 1} dari ${_daftarSoal.length}',
                      ikon: Icons.article_outlined,
                      nada: NadaLencana.netral,
                    ),
                    LencanaStatus(
                      label: soalAktif.jenis.label,
                      ikon: Icons.list_alt_outlined,
                      nada: NadaLencana.netral,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                KartuEditorial(
                  padding: const EdgeInsets.all(18),
                  child: Text(
                    soalAktif.pertanyaan,
                    style: tema.textTheme.bodyLarge?.copyWith(
                      fontSize: ukuranTeksSoal,
                      height: 1.6,
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                if (soalAktif.jenis == JenisSoal.pilihanGanda)
                  ...soalAktif.daftarOpsi.map((opsi) {
                    final dipilih = jawabanAktif == opsi.idAsli;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: KartuEditorial(
                        warnaLatar: dipilih
                            ? skema.primary.withValues(alpha: 0.08)
                            : skema.surface,
                        warnaBatas: dipilih ? skema.primary : skema.outlineVariant,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        onTap: () {
                          PenyediaWadah.dari(context).layananAudio.bunyikanKlikHalus();
                          setState(() => _jawabanSiswa[soalAktif.id] = opsi.idAsli);
                        },
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: dipilih ? skema.primary : skema.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                opsi.labelTampil.isEmpty ? opsi.idAsli.toUpperCase() : opsi.labelTampil,
                                style: tema.textTheme.labelLarge?.copyWith(
                                  color: dipilih ? skema.onPrimary : skema.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 5),
                                child: Text(
                                  opsi.teks,
                                  style: tema.textTheme.bodyLarge?.copyWith(
                                    fontWeight: dipilih ? FontWeight.w600 : FontWeight.w400,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  })
                else
                  TextField(
                    controller: _pengendaliEsai[soalAktif.id],
                    maxLines: 5,
                    enableInteractiveSelection: false,
                    contextMenuBuilder: (_, _) => const SizedBox.shrink(),
                    decoration: const InputDecoration(
                      labelText: 'Ketik Jawaban Uraian Singkat Anda',
                      hintText: 'Fungsi salin dan tempel dinonaktifkan selama ujian...',
                    ),
                    onChanged: (teks) => _jawabanSiswa[soalAktif.id] = teks,
                  ),
              ],
            ),
          ),
        ),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: skema.surface,
            border: Border(top: BorderSide(color: skema.outlineVariant)),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                  ),
                  onPressed: _indeksSoalAktif > 0
                      ? () => setState(() => _indeksSoalAktif--)
                      : null,
                  child: const Text('Sebelumnya', maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
                    backgroundColor: sedangRagu ? skema.tertiary.withValues(alpha: 0.2) : null,
                  ),
                  onPressed: () {
                    setState(() {
                      if (sedangRagu) {
                        _soalRaguRagu.remove(soalAktif.id);
                      } else {
                        _soalRaguRagu.add(soalAktif.id);
                      }
                    });
                  },
                  icon: Icon(
                    sedangRagu ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                    size: 16,
                  ),
                  label: Text(
                    sedangRagu ? 'Ditandai' : 'Ragu',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: _indeksSoalAktif < _daftarSoal.length - 1
                    ? FilledButton(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                        ),
                        onPressed: () => setState(() => _indeksSoalAktif++),
                        child: const Text('Berikutnya', maxLines: 1, overflow: TextOverflow.ellipsis),
                      )
                    : FilledButton(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                        ),
                        onPressed: _konfirmasiKumpulkan,
                        child: const Text('Selesai', maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bangunOverlayPenguncian(ThemeData tema, ColorScheme skema) {
    return Positioned.fill(
      child: Material(
        color: skema.error,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: KartuEditorial(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(Icons.lock_person_rounded, size: 48, color: skema.error),
                      const SizedBox(height: 12),
                      Text(
                        'Ujian Dikunci Sementara',
                        textAlign: TextAlign.center,
                        style: tema.textTheme.headlineMedium?.copyWith(color: skema.error),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _alasanTerkunci,
                        textAlign: TextAlign.center,
                        style: tema.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Pelanggaran ke-$_jumlahPelanggaran dari batas ${widget.ujian.maksPelanggaran}. '
                        'Alarm pengawas aktif dan tidak dapat dibisukan hingga dibuka pengawas.',
                        textAlign: TextAlign.center,
                        style: tema.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 18),
                      TextField(
                        controller: _pinPengendali,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Masukkan PIN Pengawas',
                          hintText: 'Contoh PIN demo: 202699',
                          errorText: _galatPin,
                        ),
                      ),
                      const SizedBox(height: 14),
                      FilledButton(
                        onPressed: _bukaKunciDenganPinPengawas,
                        child: const Text('Buka Kunci dan Matikan Alarm'),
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
