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
          Text('Administrasi', style: tema.textTheme.displaySmall),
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
                  'Pengawasan sekolah',
                  style: tema.textTheme.titleLarge?.copyWith(color: skema.onPrimary),
                ),
                const SizedBox(height: 6),
                Text(
                  'Interval kamera ${_kebijakan!.intervalProctoringDetik} dtk • '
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
                      label: const Text('Atur kebijakan'),
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: skema.onPrimary,
                        side: BorderSide(color: skema.onPrimary.withValues(alpha: 0.6)),
                      ),
                      onPressed: widget.padaBukaTabPengguna,
                      icon: const Icon(Icons.group_outlined, size: 18),
                      label: const Text('Kelola akun'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          Text('Data sekolah',style:tema.textTheme.titleLarge),
          const SizedBox(height:10),
          KartuEditorial(padding: EdgeInsets.zero, child:Column(children:[
            ListTile(leading:const Icon(Icons.groups_outlined), title:const Text('Pengguna'),
              subtitle:Text('$_jumlahSiswa siswa · $_jumlahGuru guru · $_jumlahAdmin admin'),
              trailing:const Icon(Icons.chevron_right), onTap:widget.padaBukaTabPengguna),
            const Divider(indent:16),
            ListTile(leading:const Icon(Icons.assignment_outlined),title:const Text('Paket ujian'),trailing:Text('$_jumlahUjian',style:tema.textTheme.titleLarge)),
            const Divider(indent:16),
            ListTile(leading:const Icon(Icons.history),title:const Text('Catatan keamanan'),trailing:Text('$_jumlahLog',style:tema.textTheme.titleLarge)),
          ])),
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
