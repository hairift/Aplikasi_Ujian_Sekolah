import 'package:flutter/material.dart';
import 'package:jagaujian/domain/entitas/pengaturan_keamanan.dart';
import 'package:jagaujian/domain/entitas/status_perangkat.dart';
import 'package:jagaujian/inti/layanan/klien_jaringan_terpin.dart';
import 'package:jagaujian/inti/wadah_ketergantungan.dart';
import 'package:jagaujian/tampilan/komponen/kartu_editorial.dart';
import 'package:jagaujian/tampilan/komponen/lencana_status.dart';
import 'package:jagaujian/tampilan/komponen/panel_status_data.dart';

class KebijakanKeamananAdmin extends StatefulWidget {
  const KebijakanKeamananAdmin({super.key});

  @override
  State<KebijakanKeamananAdmin> createState() => _KebijakanKeamananAdminState();
}

class _KebijakanKeamananAdminState extends State<KebijakanKeamananAdmin> {
  bool _sedangMemuat = true;
  KebijakanKeamananGlobal? _kebijakan;
  StatusKeamananPerangkat? _statusPerangkat;

  final _namaSekolahCtrl = TextEditingController();
  final _kodeSekolahCtrl = TextEditingController();
  final _pinUtamaCtrl = TextEditingController();
  final _pinTlsCtrl = TextEditingController();
  final _urlUjiTlsCtrl = TextEditingController(text: 'https://github.com');

  bool _sedangUjiTls = false;
  HasilVerifikasiPinTls? _hasilUjiTls;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _muatData());
  }

  @override
  void dispose() {
    _namaSekolahCtrl.dispose();
    _kodeSekolahCtrl.dispose();
    _pinUtamaCtrl.dispose();
    _pinTlsCtrl.dispose();
    _urlUjiTlsCtrl.dispose();
    super.dispose();
  }

  Future<void> _muatData() async {
    setState(() => _sedangMemuat = true);
    final wadah = PenyediaWadah.dari(context);
    final keb = await wadah.repoKeamanan.ambilKebijakanGlobal();
    final status = await wadah.layananKeamanan.periksaKeamananPerangkat();

    if (!mounted) return;
    _namaSekolahCtrl.text = keb.namaSekolah;
    _kodeSekolahCtrl.text = keb.kodeSekolah;
    _pinUtamaCtrl.text = keb.pinPengawasUtama;
    _pinTlsCtrl.text = keb.pinSertifikatTls;

    setState(() {
      _kebijakan = keb;
      _statusPerangkat = status;
      _sedangMemuat = false;
    });
  }

  Future<void> _simpanKebijakan() async {
    if (_kebijakan == null) return;
    final diperbarui = _kebijakan!.salinDengan(
      namaSekolah: _namaSekolahCtrl.text.trim(),
      kodeSekolah: _kodeSekolahCtrl.text.trim(),
      pinPengawasUtama: _pinUtamaCtrl.text.trim(),
      pinSertifikatTls: _pinTlsCtrl.text.trim(),
    );
    await PenyediaWadah.dari(context).repoKeamanan.simpanKebijakanGlobal(diperbarui);
    if (!mounted) return;
    setState(() => _kebijakan = diperbarui);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Kebijakan keamanan sekolah berhasil disimpan.')),
    );
  }

  Future<void> _ujiCertificatePinning() async {
    setState(() {
      _sedangUjiTls = true;
      _hasilUjiTls = null;
    });
    final daftarPin = _pinTlsCtrl.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final klien = KlienJaringanTerpin(daftarPinSha256Base64: daftarPin);
    final uri = Uri.tryParse(_urlUjiTlsCtrl.text.trim()) ?? Uri.parse('https://github.com');
    final hasil = await klien.ujiKoneksiTerpin(uri);
    if (!mounted) return;
    setState(() {
      _sedangUjiTls = false;
      _hasilUjiTls = hasil;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    if (_sedangMemuat || _kebijakan == null) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: PanelStatusData(
          jenis: JenisStatusData.memuat,
          judul: 'Memuat Kebijakan Keamanan',
          penjelasan: 'Mengambil pengaturan perlindungan perangkat dan jaringan...',
        ),
      );
    }

    final keb = _kebijakan!;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Kebijakan Keamanan & Jaringan', style: tema.textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(
          'Atur aturan penguncian perangkat ujian, sertifikat TLS server sekolah, dan PIN pengawas.',
          style: tema.textTheme.bodySmall,
        ),
        const SizedBox(height: 18),

        KartuEditorial(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Identitas Sekolah dan PIN Pengawas', style: tema.textTheme.titleMedium),
              const SizedBox(height: 12),
              TextField(
                controller: _namaSekolahCtrl,
                decoration: const InputDecoration(labelText: 'Nama Sekolah'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _kodeSekolahCtrl,
                decoration: const InputDecoration(labelText: 'Kode Sekolah (Login)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _pinUtamaCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'PIN Pengawas Utama'),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Wajibkan Lock Task Mode (Screen Pinning)'),
                value: keb.wajibLockTask,
                onChanged: (v) => setState(() => _kebijakan = keb.salinDengan(wajibLockTask: v)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Blokir VPN, Proxy, dan Custom DNS'),
                value: keb.wajibBlokirVpnDanDns,
                onChanged: (v) => setState(() => _kebijakan = keb.salinDengan(wajibBlokirVpnDanDns: v)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Deteksi Layanan Aksesibilitas / Auto-Clicker'),
                value: keb.wajibCekAksesibilitas,
                onChanged: (v) => setState(() => _kebijakan = keb.salinDengan(wajibCekAksesibilitas: v)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Blokir Keyboard/Mouse Eksternal & Layar Luar'),
                value: keb.wajibDeteksiPeriferal,
                onChanged: (v) => setState(() => _kebijakan = keb.salinDengan(wajibDeteksiPeriferal: v)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Izinkan Mode Uji Emulator / Lab'),
                subtitle: const Text('Memungkinkan pengujian fitur pada emulator tanpa memblokir akses masuk.'),
                value: keb.modeUjiEmulatorDiizinkan,
                onChanged: (v) =>
                    setState(() => _kebijakan = keb.salinDengan(modeUjiEmulatorDiizinkan: v)),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _simpanKebijakan,
                icon: const Icon(Icons.save_outlined, size: 18),
                label: const Text('Simpan Kebijakan Sekolah'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        KartuEditorial(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('SSL/TLS Certificate Pinning Server Sekolah', style: tema.textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(
                'Menolak koneksi apabila sertifikat HTTPS server tidak cocok dengan sidik jari SHA-256 resmi '
                '(mencegah penyadapan Charles Proxy / Wireshark).',
                style: tema.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _pinTlsCtrl,
                decoration: const InputDecoration(
                  labelText: 'Pin SHA-256 Base64 Sertifikat Resmi (pisahkan koma)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _urlUjiTlsCtrl,
                decoration: const InputDecoration(labelText: 'Alamat HTTPS Target Pengujian'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _sedangUjiTls ? null : _ujiCertificatePinning,
                icon: const Icon(Icons.verified_user_outlined, size: 18),
                label: Text(_sedangUjiTls ? 'Menguji Jabat Tangan TLS...' : 'Uji Verifikasi Certificate Pinning'),
              ),
              if (_hasilUjiTls != null) ...[
                const SizedBox(height: 12),
                LencanaStatus(
                  label: _hasilUjiTls!.berhasil ? 'Pin Cocok' : 'Diblokir oleh Pinning',
                  ikon: _hasilUjiTls!.berhasil ? Icons.lock_outline : Icons.gpp_maybe_outlined,
                  nada: _hasilUjiTls!.berhasil ? NadaLencana.aman : NadaLencana.peringatan,
                ),
                const SizedBox(height: 6),
                Text(_hasilUjiTls!.pesan, style: tema.textTheme.bodySmall),
              ],
            ],
          ),
        ),

        if (_statusPerangkat != null) ...[
          const SizedBox(height: 18),
          KartuEditorial(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Diagnostik Perangkat Admin Saat Ini', style: tema.textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(
                  'Platform: ${_statusPerangkat!.platform} • '
                  'Root/Jailbreak: ${_statusPerangkat!.isRooted ? "Ya" : "Tidak"} • '
                  'VPN: ${_statusPerangkat!.isVpnAktif ? "Aktif" : "Tidak"} • '
                  'DNS: ${_statusPerangkat!.infoDns}',
                  style: tema.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
