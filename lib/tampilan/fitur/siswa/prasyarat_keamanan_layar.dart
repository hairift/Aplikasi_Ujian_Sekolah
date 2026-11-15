import 'package:flutter/material.dart';
import 'package:jagaujian/domain/entitas/pengaturan_keamanan.dart';
import 'package:jagaujian/domain/entitas/pengguna.dart';
import 'package:jagaujian/domain/entitas/status_perangkat.dart';
import 'package:jagaujian/domain/entitas/ujian.dart';
import 'package:jagaujian/inti/wadah_ketergantungan.dart';
import 'package:jagaujian/tampilan/fitur/siswa/ruang_ujian_layar.dart';
import 'package:jagaujian/tampilan/komponen/kartu_editorial.dart';
import 'package:jagaujian/tampilan/komponen/lencana_status.dart';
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
    final status = await wadah.layananKeamanan.periksaKeamananPerangkat();
    final kebijakan = await wadah.repoKeamanan.ambilKebijakanGlobal();

    var kameraSiap = true;
    var pesanKamera = 'Tidak diwajibkan pada ujian ini.';
    if (widget.ujian.wajibKameraProctoring) {
      if (wadah.layananKeamanan.isPerangkatMobile) {
        kameraSiap = await wadah.layananKamera.periksaDanSiapkanKamera();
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
  }

  List<_ButirPemeriksaan> _susunDaftarPemeriksaan() {
    final s = _status!;
    final keb = _kebijakan!;
    return [
      _ButirPemeriksaan(
        nama: 'Integritas Sistem (Root / Jailbreak)',
        detail: s.isRooted
            ? 'Perangkat terdeteksi dimodifikasi (Root atau Jailbreak).'
            : (s.isEmulator ? 'Berjalan di lingkungan emulator pengujian.' : 'Sistem operasi utuh tanpa modifikasi root/jailbreak.'),
        aman: !s.isRooted,
        kritikal: true,
      ),
      _ButirPemeriksaan(
        nama: 'Keamanan Jaringan (VPN, Proxy, Custom DNS)',
        detail: (s.isVpnAktif || s.isProxyAktif || s.isCustomDnsAktif)
            ? 'Terdeteksi ${s.isVpnAktif ? 'VPN ' : ''}${s.isProxyAktif ? 'Proxy ' : ''}${s.isCustomDnsAktif ? s.infoDns : ''}. Nonaktifkan sebelum ujian.'
            : 'Koneksi langsung tanpa VPN maupun proxy (${s.infoDns}).',
        aman: !s.isVpnAktif && !s.isProxyAktif && (!keb.wajibBlokirVpnDanDns || !s.isCustomDnsAktif),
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
        nama: 'Screen Pinning / Lock Task Mode',
        detail: s.isLockTaskAktif
            ? 'Layar terkunci pada aplikasi ujian.'
            : 'Lock Task akan diaktifkan otomatis ketika ruang ujian dimulai.',
        aman: true,
        kritikal: false,
      ),
      _ButirPemeriksaan(
        nama: 'Kamera Proctoring & Deteksi Multi-Wajah',
        detail: _statusKamera,
        aman: !widget.ujian.wajibKameraProctoring || _kameraSiap || keb.modeUjiEmulatorDiizinkan,
        kritikal: widget.ujian.wajibKameraProctoring && !keb.modeUjiEmulatorDiizinkan,
      ),
    ];
  }

  Future<void> _mulaiRuangUjian() async {
    final wadah = PenyediaWadah.dari(context);
    await wadah.layananAudio.bunyikanKlikHalus();
    if (!mounted) return;
    final selesai = await Navigator.of(context).pushReplacement<bool, bool>(
      MaterialPageRoute<bool>(
        builder: (_) => RuangUjianLayar(
          ujian: widget.ujian,
          pengguna: widget.pengguna,
          kebijakan: _kebijakan!,
        ),
      ),
    );
    if (selesai == true && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final skema = tema.colorScheme;
    final wadah = PenyediaWadah.dari(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Pemeriksaan Keamanan Pra-Ujian')),
      body: SafeArea(
        child: _sedangMemeriksa || _status == null || _kebijakan == null
            ? const Padding(
                padding: EdgeInsets.all(20),
                child: PanelStatusData(
                  jenis: JenisStatusData.memuat,
                  judul: 'Memeriksa Sensor Keamanan Perangkat',
                  penjelasan:
                      'Memverifikasi integritas sistem, jaringan, aksesibilitas, layar eksternal, dan kamera...',
                ),
              )
            : Builder(
                builder: (context) {
                  final butir = _susunDaftarPemeriksaan();
                  final adaPenghalangKritis = butir.any((b) => !b.aman && b.kritikal);
                  final bolehLanjut =
                      !adaPenghalangKritis || (!widget.ujian.wajibModeKetat && _kebijakan!.modeUjiEmulatorDiizinkan);

                  return ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      KartuEditorial(
                        warnaLatar: skema.surfaceContainerHighest,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.ujian.judul, style: tema.textTheme.titleLarge),
                            const SizedBox(height: 6),
                            Text(
                              '${widget.ujian.mataPelajaran} • Durasi ${widget.ujian.durasiMenit} menit • '
                              'Batas pelanggaran: ${widget.ujian.maksPelanggaran} kali',
                              style: tema.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 10),
                            LencanaStatus(
                              label: bolehLanjut
                                  ? (adaPenghalangKritis
                                      ? 'Siap dalam mode uji (peringatan diabaikan)'
                                      : 'Perangkat siap memasuki ruang ujian')
                                  : 'Selesaikan kendala bertanda Bahaya sebelum memulai',
                              ikon: bolehLanjut ? Icons.verified_outlined : Icons.gpp_bad_outlined,
                              nada: bolehLanjut
                                  ? (adaPenghalangKritis ? NadaLencana.peringatan : NadaLencana.aman)
                                  : NadaLencana.bahaya,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...butir.map((item) {
                        final nada = item.aman
                            ? NadaLencana.aman
                            : (item.kritikal ? NadaLencana.bahaya : NadaLencana.peringatan);
                        final label = item.aman
                            ? 'Aman'
                            : (item.kritikal ? 'Diblokir' : 'Peringatan');
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: KartuEditorial(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  item.aman
                                      ? Icons.check_circle_outline_rounded
                                      : (item.kritikal
                                          ? Icons.cancel_outlined
                                          : Icons.warning_amber_rounded),
                                  color: item.aman
                                      ? skema.secondary
                                      : (item.kritikal ? skema.error : skema.tertiary),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.nama, style: tema.textTheme.titleMedium),
                                      const SizedBox(height: 3),
                                      Text(item.detail, style: tema.textTheme.bodySmall),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                LencanaStatus(
                                  label: label,
                                  ikon: item.aman ? Icons.lock_outline : Icons.priority_high_rounded,
                                  nada: nada,
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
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
                          if (wadah.layananKeamanan.isPerangkatMobile)
                            OutlinedButton.icon(
                              onPressed: () async {
                                await wadah.layananKeamanan.aktifkanLockTask();
                                await _jalankanPemeriksaan();
                              },
                              icon: const Icon(Icons.push_pin_outlined, size: 18),
                              label: const Text('Uji Pin Layar (Lock Task)'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: bolehLanjut ? _mulaiRuangUjian : null,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(
                          bolehLanjut
                              ? 'Aktifkan Kunci Ujian dan Mulai Mengerjakan'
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
