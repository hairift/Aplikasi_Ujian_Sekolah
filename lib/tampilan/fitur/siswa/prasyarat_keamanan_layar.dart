import 'dart:async';

import 'package:flutter/material.dart';
import 'package:jagaujian/inti/layanan/layanan_proctoring_kamera.dart';
import 'package:jagaujian/domain/entitas/pengaturan_keamanan.dart';
import 'package:jagaujian/domain/entitas/pengguna.dart';
import 'package:jagaujian/domain/entitas/status_perangkat.dart';
import 'package:jagaujian/domain/entitas/ujian.dart';
import 'package:jagaujian/inti/wadah_ketergantungan.dart';
import 'package:jagaujian/tampilan/fitur/siswa/ruang_ujian_layar.dart';
import 'package:jagaujian/tampilan/komponen/kartu_editorial.dart';
import 'package:jagaujian/tampilan/komponen/panel_status_data.dart';

class _ButirPemeriksaan {
  const _ButirPemeriksaan({
    required this.nama,
    required this.detail,
    required this.aman,
    required this.kritikal,
  });

  final String nama;
  final String detail;
  final bool aman;
  final bool kritikal;
}

class PrasyaratKeamananLayar extends StatefulWidget {
  const PrasyaratKeamananLayar({
    super.key,
    required this.ujian,
    required this.pengguna,
  });

  final Ujian ujian;
  final Pengguna pengguna;

  @override
  State<PrasyaratKeamananLayar> createState() => _PrasyaratKeamananLayarState();
}

class _PrasyaratKeamananLayarState extends State<PrasyaratKeamananLayar> {
  bool _sedangMemeriksa = true;
  StatusKeamananPerangkat? _status;
  KebijakanKeamananGlobal? _kebijakan;
  bool _membuka = false;
  LayananProctoringKamera? _kamera;
  Future<bool>? _persiapan;

  @override
  void dispose() {
    final kamera = _kamera;
    if (kamera != null) {
      unawaited(
        (_persiapan ?? Future.value(false)).then((_) => kamera.lepaskan()),
      );
    }
    super.dispose();
  }

  bool _kameraSiap = false;
  String _statusKamera = 'Memeriksa kamera...';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _jalankanPemeriksaan());
  }

  Future<void> _jalankanPemeriksaan() async {
    setState(() => _sedangMemeriksa = true);
    final wadah = PenyediaWadah.dari(context);
    try {
      final status = await wadah.layananKeamanan.periksaKeamananPerangkat();
      final kebijakan = await wadah.repoKeamanan.ambilKebijakanGlobal();

      if (!mounted) return;
      var kameraSiap = true;
      var pesanKamera = 'Tidak diwajibkan pada ujian ini.';
      if (status != null && widget.ujian.wajibKameraProctoring) {
        if (wadah.layananKeamanan.isPerangkatMobile) {
          _kamera = wadah.layananKamera;
          _persiapan = _kamera!.periksaDanSiapkanKamera();
          kameraSiap = await _persiapan!;
          pesanKamera = wadah.layananKamera.pesanStatus;
        } else {
          kameraSiap = false;
          pesanKamera = 'Kamera proctoring penuh tersedia di Android/iOS (mode simulasi desktop aktif).';
        }
      }

      if (!mounted) return;
      setState(() {
        _status = status;
        _kebijakan = kebijakan;
        _kameraSiap = kameraSiap;
        _statusKamera = pesanKamera;
        _sedangMemeriksa = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _status = null;
          _sedangMemeriksa = false;
        });
      }
    }
  }

  List<_ButirPemeriksaan> _susunDaftarPemeriksaan() {
    final s = _status!;
    final keb = _kebijakan!;
    return [
      if (s.isEmulator)
        _ButirPemeriksaan(
          nama: 'Perangkat simulasi',
          detail: keb.modeUjiEmulatorDiizinkan
              ? 'Mode uji emulator diizinkan oleh admin.'
              : 'Gunakan perangkat fisik untuk ujian ini.',
          aman: keb.modeUjiEmulatorDiizinkan,
          kritikal: true,
        ),
      _ButirPemeriksaan(
        nama: 'Integritas Sistem (Root / Jailbreak)',
        detail: s.isRooted
            ? 'Perangkat terdeteksi dimodifikasi (Root atau Jailbreak).'
            : (s.isEmulator
                  ? 'Berjalan di lingkungan emulator pengujian.'
                  : 'Sistem operasi utuh tanpa modifikasi root/jailbreak.'),
        aman: !s.isRooted,
        kritikal: true,
      ),
      _ButirPemeriksaan(
        nama: 'Keamanan Jaringan (VPN, Proxy, Custom DNS)',
        detail: (s.isVpnAktif || s.isProxyAktif || s.isCustomDnsAktif)
            ? 'Terdeteksi ${s.isVpnAktif ? 'VPN ' : ''}${s.isProxyAktif ? 'Proxy ' : ''}${s.isCustomDnsAktif ? s.infoDns : ''}. Nonaktifkan sebelum ujian.'
            : 'Koneksi langsung tanpa VPN maupun proxy (${s.infoDns}).',
        aman:
            !s.isVpnAktif &&
            !s.isProxyAktif &&
            (!keb.wajibBlokirVpnDanDns || !s.isCustomDnsAktif),
        kritikal: keb.wajibBlokirVpnDanDns,
      ),
      _ButirPemeriksaan(
        nama: 'Layanan Aksesibilitas Pihak Ketiga',
        detail: s.layananAksesibilitasBerbahaya.isNotEmpty
            ? 'Aktif: ${s.layananAksesibilitasBerbahaya.join(", ")}. Matikan di Setelan Aksesibilitas.'
            : 'Tidak ada auto-clicker atau layanan aksesibilitas pihak ketiga aktif.',
        aman: s.layananAksesibilitasBerbahaya.isEmpty,
        kritikal: keb.wajibCekAksesibilitas,
      ),
      _ButirPemeriksaan(
        nama: 'Deteksi Overlay dan Jendela Mengambang',
        detail: s.isIzinOverlayAktif
            ? 'Izin tampil di atas aplikasi lain aktif. Layar ujian akan mengunci jika tersentuh overlay.'
            : 'Tidak ada jendela mengambang yang terdeteksi.',
        aman: !s.isIzinOverlayAktif,
        kritikal: false,
      ),
      _ButirPemeriksaan(
        nama: 'Blokir Layar Terbelah (Split Screen / PiP)',
        detail: s.isSplitScreenAtauPip
            ? 'Aplikasi sedang berada pada mode multi-jendela. Kembalikan ke layar penuh.'
            : 'Aplikasi berjalan pada mode layar penuh tunggal.',
        aman: !s.isSplitScreenAtauPip,
        kritikal: true,
      ),
      _ButirPemeriksaan(
        nama: 'Pencegahan Layar Eksternal & Mirroring',
        detail: s.layarEksternalTerdeteksi.isNotEmpty
            ? 'Terdeteksi: ${s.layarEksternalTerdeteksi.join(", ")}. Cabut HDMI/Miracast.'
            : 'Tidak ada proyektor, Chromecast, atau monitor eksternal terhubung.',
        aman: s.layarEksternalTerdeteksi.isEmpty,
        kritikal: true,
      ),
      _ButirPemeriksaan(
        nama: 'Deteksi Keyboard & Mouse Eksternal',
        detail: s.periferalEksternalTerdeteksi.isNotEmpty
            ? 'Terhubung: ${s.periferalEksternalTerdeteksi.join(", ")}. Lepaskan periferal eksternal.'
            : 'Tidak ada keyboard Bluetooth atau mouse OTG terhubung.',
        aman: s.periferalEksternalTerdeteksi.isEmpty,
        kritikal: keb.wajibDeteksiPeriferal,
      ),
      _ButirPemeriksaan(
        nama: s.platform == 'ios' ? 'Akses Terpandu' : 'Sematkan layar',
        detail: s.isLockTaskAktif
            ? 'Layar terkunci pada aplikasi ujian.'
            : s.platform == 'ios'
            ? 'Aktifkan Akses Terpandu di Pengaturan â†’ Aksesibilitas, mulai sesinya, lalu periksa ulang.'
            : 'Permintaan penyematan muncul saat ujian dimulai.',
        aman: s.platform != 'ios' || !keb.wajibLockTask || s.isLockTaskAktif,
        kritikal: keb.wajibLockTask,
      ),
      _ButirPemeriksaan(
        nama: 'Kamera Proctoring & Deteksi Multi-Wajah',
        detail: _statusKamera,
        aman: !widget.ujian.wajibKameraProctoring || _kameraSiap,
        kritikal:
            widget.ujian.wajibKameraProctoring &&
            !(s.isEmulator &&
                keb.modeUjiEmulatorDiizinkan &&
                !widget.ujian.wajibModeKetat),
      ),
    ];
  }

  Future<void> _mulaiRuangUjian() async {
    if (_membuka) return;
    setState(() => _membuka = true);
    final wadah = PenyediaWadah.dari(context);
    await wadah.layananAudio.bunyikanKlikHalus();
    if (!mounted) return;
    final selesai = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => RuangUjianLayar(
          ujian: widget.ujian,
          pengguna: widget.pengguna,
          kebijakan: _kebijakan!,
        ),
      ),
    );
    if (mounted) Navigator.of(context).pop(selesai == true);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final skema = tema.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Periksa perangkat')),
      body: SafeArea(
        child: _sedangMemeriksa
            ? const Padding(
                padding: EdgeInsets.all(20),
                child: PanelStatusData(
                  jenis: JenisStatusData.memuat,
                  judul: 'Memeriksa Sensor Keamanan Perangkat',
                  penjelasan: 'Memverifikasi integritas sistem, jaringan, aksesibilitas, layar eksternal, dan kamera...',
                ),
              )
            : _status == null || _kebijakan == null
            ? Padding(
                padding: const EdgeInsets.all(20),
                child: PanelStatusData(
                  jenis: JenisStatusData.galat,
                  judul: 'Pemeriksaan belum tersedia',
                  penjelasan: 'Status perangkat belum dapat dibaca. Periksa ulang atau hubungi pengawas.',
                  labelAksi: 'Periksa ulang',
                  aksi: _jalankanPemeriksaan,
                ),
              )
            : Builder(
                builder: (context) {
                  final butir = _susunDaftarPemeriksaan();
                  final adaPenghalangKritis = butir.any(
                    (b) => !b.aman && b.kritikal,
                  );
                  final bolehLanjut = !adaPenghalangKritis;

                  return ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Text(
                        'Kesiapan ujian',
                        style: tema.textTheme.displaySmall,
                      ),
                      const SizedBox(height: 6),
                      Text(widget.ujian.judul, style: tema.textTheme.bodyLarge),
                      const SizedBox(height: 18),
                      KartuEditorial(
                        warnaLatar: skema.surfaceContainerHighest,
                        child: Row(
                          children: [
                            Icon(
                              bolehLanjut
                                  ? Icons.verified_outlined
                                  : Icons.report_outlined,
                              color: bolehLanjut
                                  ? skema.secondary
                                  : skema.error,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                bolehLanjut
                                    ? 'Siap memulai ujian'
                                    : '${butir.where((b) => !b.aman && b.kritikal).length} kendala perlu ditangani',
                                style: tema.textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Pemeriksaan perangkat',
                        style: tema.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      KartuEditorial(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (final item in [
                              ...butir.where((b) => !b.aman),
                              ...butir.where((b) => b.aman),
                            ])
                              ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 5,
                                ),
                                leading: Icon(
                                  item.aman
                                      ? Icons.check_circle_outline
                                      : Icons.error_outline,
                                  color: item.aman
                                      ? skema.secondary
                                      : item.kritikal
                                      ? skema.error
                                      : skema.onSurfaceVariant,
                                ),
                                title: Text(
                                  item.nama,
                                  style: tema.textTheme.titleMedium,
                                ),
                                subtitle: Text(
                                  item.aman
                                      ? item.detail
                                      : '${item.kritikal ? "Diblokir" : "Perhatian"} Â· ${item.detail}',
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _jalankanPemeriksaan,
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text('Periksa Ulang Perangkat'),
                          ),
                          if (_status!.platform == 'android')
                            OutlinedButton.icon(
                              onPressed: () async {
                                await PenyediaWadah.dari(context)
                                    .layananKeamanan
                                    .aktifkanLockTask();
                                if (!mounted) return;
                                await _jalankanPemeriksaan();
                              },
                              icon: const Icon(
                                Icons.push_pin_outlined,
                                size: 18,
                              ),
                              label: const Text('Uji Pin Layar (Lock Task)'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: bolehLanjut && !_membuka
                            ? _mulaiRuangUjian
                            : null,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(
                          bolehLanjut
                              ? 'Mulai ujian'
                              : 'Perangkat Belum Memenuhi Syarat Keamanan',
                        ),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}
