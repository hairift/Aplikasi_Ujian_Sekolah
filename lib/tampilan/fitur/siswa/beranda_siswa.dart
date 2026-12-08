import 'package:flutter/material.dart';
import 'package:jagaujian/domain/entitas/hasil_ujian.dart';
import 'package:jagaujian/domain/entitas/pengguna.dart';
import 'package:jagaujian/domain/entitas/ujian.dart';
import 'package:jagaujian/inti/utilitas/format_indonesia.dart';
import 'package:jagaujian/inti/wadah_ketergantungan.dart';
import 'package:jagaujian/tampilan/fitur/siswa/prasyarat_keamanan_layar.dart';
import 'package:jagaujian/tampilan/komponen/kartu_editorial.dart';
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
        kelasSiswa: widget.pengguna.kelas,
        hanyaAktif: true,
      );
      final hasil = await wadah.repoHasil.ambilHasilSiswa(widget.pengguna.id);
      final rataRata = await wadah.repoHasil.hitungRataRataSiswa(
        widget.pengguna.id,
      );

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
        builder: (_) =>
            PrasyaratKeamananLayar(ujian: ujian, pengguna: widget.pengguna),
      ),
    );
    if (!mounted) return;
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
          penjelasan:
              'Mengambil daftar ujian aktif untuk jenjang dan kelas Anda...',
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
    final ujianPrioritas = ujianBelumDikerjakan.isNotEmpty
        ? ujianBelumDikerjakan.first
        : null;

    final lainnya = _daftarUjian.where((u) => u.id != ujianPrioritas?.id);
    return RefreshIndicator(
      onRefresh: _muatData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        children: [
          Text('Jadwal ujian', style: tema.textTheme.displaySmall),
          const SizedBox(height: 4),
          Text(
            '${widget.pengguna.namaLengkap} · Kelas ${widget.pengguna.kelas}',
            style: tema.textTheme.bodyMedium?.copyWith(
              color: skema.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 22),
          if (ujianPrioritas != null)
            KartuEditorial(
              warnaLatar: const Color(0xff173f3c),
              warnaBatas: const Color(0xff173f3c),
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.event_note_outlined,
                        color: Color(0xffb4dfc9),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Ujian berikutnya',
                          style: tema.textTheme.labelLarge?.copyWith(
                            color: const Color(0xffc7e6d7),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    ujianPrioritas.judul,
                    style: tema.textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${ujianPrioritas.durasiMenit} menit   ·   ${ujianPrioritas.jumlahSoal} soal',
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: const Color(0xffdef0e6),
                    ),
                  ),
                  Text(
                    ujianPrioritas.namaGuruPembuat,
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: const Color(0xffdef0e6),
                    ),
                  ),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed: () => _bukaPrasyaratUjian(ujianPrioritas),
                    icon: const Icon(Icons.shield_outlined, size: 18),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xffd3eddc),
                      foregroundColor: const Color(0xff163e34),
                    ),
                    label: const Text('Periksa perangkat'),
                  ),
                ],
              ),
            ),
          if (_daftarUjian.isEmpty)
            PanelStatusData(
              jenis: JenisStatusData.kosong,
              judul: 'Belum ada ujian aktif',
              penjelasan: 'Jadwal akan muncul setelah guru menerbitkan ujian untuk jenjang Anda.',
              labelAksi: 'Periksa lagi',
              aksi: _muatData,
            ),
          if (lainnya.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('Jadwal lainnya', style: tema.textTheme.titleLarge),
            const SizedBox(height: 10),
            KartuEditorial(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final ujian in lainnya) ...[
                    ListTile(
                      title: Text(ujian.judul),
                      subtitle: Text(
                        _petaHasilSelesai.containsKey(ujian.id)
                            ? 'Selesai · Nilai ${FormatIndonesia.formatNilai(_petaHasilSelesai[ujian.id]!.nilaiAkhir)}'
                            : '${ujian.durasiMenit} menit · ${ujian.jumlahSoal} soal',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _petaHasilSelesai.containsKey(ujian.id)
                          ? widget.padaBukaTabHasil
                          : () => _bukaPrasyaratUjian(ujian),
                    ),
                    if (ujian != lainnya.last) const Divider(indent: 16),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          Text('Hasil belajar', style: tema.textTheme.titleLarge),
          const SizedBox(height: 10),
          KartuEditorial(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: Icon(Icons.bar_chart_rounded, color: skema.primary),
              title: const Text('Rapor saya'),
              subtitle: Text(
                _petaHasilSelesai.isEmpty
                    ? 'Belum ada ujian selesai'
                    : 'Rata-rata ${FormatIndonesia.formatNilai(_rataRataNilai)} · ${_petaHasilSelesai.length} ujian selesai',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: widget.padaBukaTabHasil,
            ),
          ),
        ],
      ),
    );
  }
}
