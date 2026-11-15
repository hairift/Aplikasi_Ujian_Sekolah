import 'package:flutter/material.dart';
import 'package:jagaujian/domain/entitas/pengaturan_keamanan.dart';
import 'package:jagaujian/domain/entitas/pengguna.dart';
import 'package:jagaujian/inti/wadah_ketergantungan.dart';
import 'package:jagaujian/tampilan/komponen/kartu_editorial.dart';
import 'package:jagaujian/tampilan/komponen/lencana_status.dart';
import 'package:jagaujian/tampilan/komponen/panel_status_data.dart';

class DasborAdmin extends StatefulWidget {
  const DasborAdmin({
    super.key,
    required this.pengguna,
    required this.padaBukaTabPengguna,
    required this.padaBukaTabKeamanan,
  });

  final Pengguna pengguna;
  final VoidCallback padaBukaTabPengguna;
  final VoidCallback padaBukaTabKeamanan;

  @override
  State<DasborAdmin> createState() => _DasborAdminState();
}

class _DasborAdminState extends State<DasborAdmin> {
  bool _sedangMemuat = true;
  int _jumlahAdmin = 0;
  int _jumlahGuru = 0;
  int _jumlahSiswa = 0;
  int _jumlahUjian = 0;
  int _jumlahLog = 0;
  KebijakanKeamananGlobal? _kebijakan;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _muatData());
  }

  Future<void> _muatData() async {
    setState(() => _sedangMemuat = true);
    final wadah = PenyediaWadah.dari(context);
    final pengguna = await wadah.repoOtentikasi.ambilSemuaPengguna();
    final ujian = await wadah.repoUjian.ambilSemuaUjian();
    final log = await wadah.repoKeamanan.ambilSemuaLogPelanggaran();
    final kebijakan = await wadah.repoKeamanan.ambilKebijakanGlobal();

    if (!mounted) return;
    setState(() {
      _jumlahAdmin = pengguna.where((p) => p.peran == PeranPengguna.admin).length;
      _jumlahGuru = pengguna.where((p) => p.peran == PeranPengguna.guru).length;
      _jumlahSiswa = pengguna.where((p) => p.peran == PeranPengguna.siswa).length;
      _jumlahUjian = ujian.length;
      _jumlahLog = log.length;
      _kebijakan = kebijakan;
      _sedangMemuat = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final skema = tema.colorScheme;

    if (_sedangMemuat || _kebijakan == null) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: PanelStatusData(
          jenis: JenisStatusData.memuat,
          judul: 'Memuat Pusat Kendali Admin',
          penjelasan: 'Menghitung data pengguna, paket ujian, dan kebijakan keamanan sekolah...',
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _muatData,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Pusat Kendali Administrator', style: tema.textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(
            '${_kebijakan!.namaSekolah} • Kode ${_kebijakan!.kodeSekolah}',
            style: tema.textTheme.bodyMedium?.copyWith(color: skema.onSurfaceVariant),
          ),
          const SizedBox(height: 18),

          KartuEditorial(
            warnaLatar: skema.primary,
            warnaBatas: skema.primary,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kebijakan Proteksi Sistem Aktif',
                  style: tema.textTheme.titleLarge?.copyWith(color: skema.onPrimary),
                ),
                const SizedBox(height: 6),
                Text(
                  'PIN Pengawas Utama: ${_kebijakan!.pinPengawasUtama} • '
                  'Interval Proctoring: ${_kebijakan!.intervalProctoringDetik} dtk • '
                  'Batas Pelanggaran: ${_kebijakan!.batasPelanggaranMaks}x',
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: skema.onPrimary.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: skema.tertiary,
                        foregroundColor: skema.onTertiary,
                      ),
                      onPressed: widget.padaBukaTabKeamanan,
                      icon: const Icon(Icons.security_outlined, size: 18),
                      label: const Text('Atur Kebijakan Keamanan'),
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: skema.onPrimary,
                        side: BorderSide(color: skema.onPrimary.withValues(alpha: 0.6)),
                      ),
                      onPressed: widget.padaBukaTabPengguna,
                      icon: const Icon(Icons.group_outlined, size: 18),
                      label: const Text('Kelola Akun Sekolah'),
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
              _KartuRingkasanAdmin(judul: 'Siswa Terdaftar', nilai: '$_jumlahSiswa'),
              _KartuRingkasanAdmin(judul: 'Guru Pengampu', nilai: '$_jumlahGuru'),
              _KartuRingkasanAdmin(judul: 'Admin Sistem', nilai: '$_jumlahAdmin'),
              _KartuRingkasanAdmin(judul: 'Paket Ujian', nilai: '$_jumlahUjian'),
              _KartuRingkasanAdmin(judul: 'Log Keamanan', nilai: '$_jumlahLog'),
            ],
          ),
          const SizedBox(height: 20),

          KartuEditorial(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Status Modul Keamanan Bawaan', style: tema.textTheme.titleMedium),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    LencanaStatus(
                      label: _kebijakan!.wajibLockTask ? 'Lock Task Wajib' : 'Lock Task Opsional',
                      ikon: Icons.push_pin_outlined,
                      nada: _kebijakan!.wajibLockTask ? NadaLencana.aman : NadaLencana.netral,
                    ),
                    LencanaStatus(
                      label: _kebijakan!.wajibBlokirVpnDanDns
                          ? 'Blokir VPN & Custom DNS'
                          : 'VPN Longgar',
                      ikon: Icons.vpn_lock_outlined,
                      nada: _kebijakan!.wajibBlokirVpnDanDns
                          ? NadaLencana.aman
                          : NadaLencana.peringatan,
                    ),
                    LencanaStatus(
                      label: _kebijakan!.wajibCekAksesibilitas
                          ? 'Deteksi Auto-Clicker Aktif'
                          : 'Aksesibilitas Longgar',
                      ikon: Icons.accessibility_new_outlined,
                      nada: _kebijakan!.wajibCekAksesibilitas
                          ? NadaLencana.aman
                          : NadaLencana.peringatan,
                    ),
                    LencanaStatus(
                      label: _kebijakan!.wajibDeteksiPeriferal
                          ? 'Blokir Periferal & Layar Luar'
                          : 'Periferal Longgar',
                      ikon: Icons.usb_outlined,
                      nada: _kebijakan!.wajibDeteksiPeriferal
                          ? NadaLencana.aman
                          : NadaLencana.peringatan,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KartuRingkasanAdmin extends StatelessWidget {
  const _KartuRingkasanAdmin({required this.judul, required this.nilai});

  final String judul;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return SizedBox(
      width: 152,
      child: KartuEditorial(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(judul, style: tema.textTheme.bodySmall),
            const SizedBox(height: 4),
            Text(nilai, style: tema.textTheme.headlineMedium),
          ],
        ),
      ),
    );
  }
}
