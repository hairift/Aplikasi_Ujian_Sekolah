import 'package:flutter/material.dart';
import 'package:jagaujian/domain/entitas/pengguna.dart';
import 'package:jagaujian/inti/wadah_ketergantungan.dart';
import 'package:jagaujian/tampilan/fitur/admin/dasbor_admin.dart';
import 'package:jagaujian/tampilan/fitur/admin/kebijakan_keamanan_admin.dart';
import 'package:jagaujian/tampilan/fitur/admin/kelola_pengguna_admin.dart';
import 'package:jagaujian/tampilan/fitur/guru/dasbor_guru.dart';
import 'package:jagaujian/tampilan/fitur/guru/kelola_ujian_guru.dart';
import 'package:jagaujian/tampilan/fitur/guru/pengawasan_dan_nilai_guru.dart';
import 'package:jagaujian/tampilan/fitur/pengaturan/layar_pengaturan.dart';
import 'package:jagaujian/tampilan/fitur/siswa/beranda_siswa.dart';
import 'package:jagaujian/tampilan/fitur/siswa/hasil_dan_peringkat_siswa.dart';
import 'package:jagaujian/tampilan/komponen/lencana_status.dart';
import 'package:jagaujian/tampilan/komponen/logo_jagaujian.dart';

class _ItemNavigasiPeran {
  const _ItemNavigasiPeran({
    required this.label,
    required this.ikon,
    required this.ikonAktif,
    required this.halaman,
  });

  final String label;
  final IconData ikon;
  final IconData ikonAktif;
  final Widget halaman;
}

/// Kerangka navigasi terpadu untuk Admin, Guru, dan Siswa dengan tata letak adaptif ponsel dan tablet.
class KerangkaUtama extends StatefulWidget {
  const KerangkaUtama({
    super.key,
    required this.pengguna,
  });

  final Pengguna pengguna;

  @override
  State<KerangkaUtama> createState() => _KerangkaUtamaState();
}

class _KerangkaUtamaState extends State<KerangkaUtama> {
  int _indeksTab = 0;

  @override
  void didUpdateWidget(covariant KerangkaUtama oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pengguna.id != widget.pengguna.id) {
      _indeksTab = 0;
    }
  }

  void _pindahTab(int indeks) {
    final wadah = PenyediaWadah.dari(context);
    wadah.layananAudio.bunyikanKlikHalus();
    setState(() => _indeksTab = indeks);
  }

  List<_ItemNavigasiPeran> _bangunDaftarTab() {
    switch (widget.pengguna.peran) {
      case PeranPengguna.siswa:
        return [
          _ItemNavigasiPeran(
            label: 'Beranda',
            ikon: Icons.home_outlined,
            ikonAktif: Icons.home_rounded,
            halaman: BerandaSiswa(
              pengguna: widget.pengguna,
              padaBukaTabHasil: () => _pindahTab(1),
            ),
          ),
          _ItemNavigasiPeran(
            label: 'Nilai',
            ikon: Icons.assessment_outlined,
            ikonAktif: Icons.assessment_rounded,
            halaman: HasilDanPeringkatSiswa(pengguna: widget.pengguna),
          ),
          const _ItemNavigasiPeran(
            label: 'Setelan',
            ikon: Icons.tune_outlined,
            ikonAktif: Icons.tune_rounded,
            halaman: LayarPengaturan(),
          ),
        ];
      case PeranPengguna.guru:
        return [
          _ItemNavigasiPeran(
            label: 'Ringkas',
            ikon: Icons.dashboard_outlined,
            ikonAktif: Icons.dashboard_rounded,
            halaman: DasborGuru(
              pengguna: widget.pengguna,
              padaBukaTabUjian: () => _pindahTab(1),
              padaBukaTabPengawasan: () => _pindahTab(2),
            ),
          ),
          _ItemNavigasiPeran(
            label: 'Bank Soal',
            ikon: Icons.menu_book_outlined,
            ikonAktif: Icons.menu_book_rounded,
            halaman: KelolaUjianGuru(pengguna: widget.pengguna),
          ),
          const _ItemNavigasiPeran(
            label: 'Nilai & Log',
            ikon: Icons.fact_check_outlined,
            ikonAktif: Icons.fact_check_rounded,
            halaman: PengawasanDanNilaiGuru(),
          ),
          const _ItemNavigasiPeran(
            label: 'Setelan',
            ikon: Icons.tune_outlined,
            ikonAktif: Icons.tune_rounded,
            halaman: LayarPengaturan(),
          ),
        ];
      case PeranPengguna.admin:
        return [
          _ItemNavigasiPeran(
            label: 'Dasbor',
            ikon: Icons.space_dashboard_outlined,
            ikonAktif: Icons.space_dashboard_rounded,
            halaman: DasborAdmin(
              pengguna: widget.pengguna,
              padaBukaTabPengguna: () => _pindahTab(1),
              padaBukaTabKeamanan: () => _pindahTab(2),
            ),
          ),
          _ItemNavigasiPeran(
            label: 'Pengguna',
            ikon: Icons.groups_outlined,
            ikonAktif: Icons.groups_rounded,
            halaman: KelolaPenggunaAdmin(penggunaAktif: widget.pengguna),
          ),
          const _ItemNavigasiPeran(
            label: 'Keamanan',
            ikon: Icons.shield_outlined,
            ikonAktif: Icons.shield_rounded,
            halaman: KebijakanKeamananAdmin(),
          ),
          const _ItemNavigasiPeran(
            label: 'Setelan',
            ikon: Icons.tune_outlined,
            ikonAktif: Icons.tune_rounded,
            halaman: LayarPengaturan(),
          ),
        ];
    }
  }

  Future<void> _konfirmasiKeluar(WadahKetergantungan wadah) async {
    final keluar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari Sesi?'),
        content: Text(
          'Anda masuk sebagai ${widget.pengguna.namaLengkap} (${widget.pengguna.peran.label}).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (keluar == true) {
      wadah.layananAudio.bunyikanKlikHalus();
      wadah.keluarSesi();
    }
  }

  String _teksLencanaPeran(double lebarLayar) {
    if (widget.pengguna.peran == PeranPengguna.siswa) {
      return 'Siswa ${widget.pengguna.jenjang.label}';
    }
    if (lebarLayar < 430) {
      return widget.pengguna.peran == PeranPengguna.admin ? 'Admin' : 'Guru';
    }
    return widget.pengguna.peran.label;
  }

  @override
  Widget build(BuildContext context) {
    final wadah = PenyediaWadah.dari(context);
    final daftarTab = _bangunDaftarTab();
    final indeksAman = _indeksTab.clamp(0, daftarTab.length - 1);
    final tema = Theme.of(context);
    final lebarLayar = MediaQuery.sizeOf(context).width;
    final modeTablet = lebarLayar >= 720;
    final relDiperluas = lebarLayar >= 1040;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: Row(
          children: [
            const Flexible(
              flex: 0,
              child: LogoJagaUjian(
                ukuranIkon: 28,
                tampilkanTeks: true,
                tampilkanSubjudul: false,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Align(
                alignment: Alignment.centerLeft,
                child: LencanaStatus(
                  label: _teksLencanaPeran(lebarLayar),
                  ikon: widget.pengguna.peran == PeranPengguna.admin
                      ? Icons.verified_user_outlined
                      : (widget.pengguna.peran == PeranPengguna.guru
                          ? Icons.school_outlined
                          : Icons.badge_outlined),
                  nada: widget.pengguna.peran == PeranPengguna.admin
                      ? NadaLencana.aksen
                      : (widget.pengguna.peran == PeranPengguna.guru
                          ? NadaLencana.aman
                          : NadaLencana.peringatan),
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: wadah.isModeGelap
                ? 'Ubah ke mode terang'
                : 'Ubah ke mode gelap',
            onPressed: () {
              wadah.layananAudio.bunyikanKlikHalus();
              wadah.gantiModeTema(!wadah.isModeGelap);
            },
            icon: Icon(
              wadah.isModeGelap
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
          IconButton(
            tooltip: 'Keluar sesi',
            onPressed: () => _konfirmasiKeluar(wadah),
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: tema.colorScheme.outlineVariant,
          ),
        ),
      ),
      body: modeTablet
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: indeksAman,
                  extended: relDiperluas,
                  labelType: relDiperluas
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.all,
                  onDestinationSelected: _pindahTab,
                  destinations: [
                    for (final item in daftarTab)
                      NavigationRailDestination(
                        icon: Icon(item.ikon),
                        selectedIcon: Icon(item.ikonAktif),
                        label: Text(item.label),
                      ),
                  ],
                ),
                VerticalDivider(
                  width: 1,
                  color: tema.colorScheme.outlineVariant,
                ),
                Expanded(child: daftarTab[indeksAman].halaman),
              ],
            )
          : daftarTab[indeksAman].halaman,
      bottomNavigationBar: modeTablet
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: tema.colorScheme.outlineVariant),
                ),
              ),
              child: NavigationBar(
                selectedIndex: indeksAman,
                onDestinationSelected: _pindahTab,
                destinations: [
                  for (final item in daftarTab)
                    NavigationDestination(
                      icon: Icon(item.ikon),
                      selectedIcon: Icon(item.ikonAktif),
                      label: item.label,
                    ),
                ],
              ),
            ),
    );
  }
}
