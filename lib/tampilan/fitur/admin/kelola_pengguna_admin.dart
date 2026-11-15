import 'package:flutter/material.dart';
import 'package:jagaujian/domain/entitas/pengguna.dart';
import 'package:jagaujian/inti/konstanta/konstanta_aplikasi.dart';
import 'package:jagaujian/inti/utilitas/format_indonesia.dart';
import 'package:jagaujian/inti/wadah_ketergantungan.dart';
import 'package:jagaujian/tampilan/komponen/kartu_editorial.dart';
import 'package:jagaujian/tampilan/komponen/lencana_status.dart';
import 'package:jagaujian/tampilan/komponen/panel_status_data.dart';

class KelolaPenggunaAdmin extends StatefulWidget {
  const KelolaPenggunaAdmin({super.key, required this.penggunaAktif});

  final Pengguna penggunaAktif;

  @override
  State<KelolaPenggunaAdmin> createState() => _KelolaPenggunaAdminState();
}

class _KelolaPenggunaAdminState extends State<KelolaPenggunaAdmin> {
  bool _sedangMemuat = true;
  List<Pengguna> _daftarPengguna = const [];
  PeranPengguna? _filterPeran;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _muatData());
  }

  Future<void> _muatData() async {
    setState(() => _sedangMemuat = true);
    final semua = await PenyediaWadah.dari(context).repoOtentikasi.ambilSemuaPengguna();
    if (!mounted) return;
    setState(() {
      _daftarPengguna = semua;
      _sedangMemuat = false;
    });
  }

  Future<void> _tambahPenggunaDialog() async {
    final namaCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final indukCtrl = TextEditingController();
    final kelasCtrl = TextEditingController(text: 'XI IPA 1');
    final sandiCtrl = TextEditingController(text: 'Sekolah123!');
    var peran = PeranPengguna.siswa;
    var jenjang = JenjangSekolah.sma;
    final kunciForm = GlobalKey<FormState>();

    final simpan = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) {
          return AlertDialog(
            title: const Text('Tambah Pengguna Baru'),
            content: SizedBox(
              width: 440,
              child: Form(
                key: kunciForm,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: namaCtrl,
                        decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: emailCtrl,
                        decoration: const InputDecoration(labelText: 'Alamat Email'),
                        validator: (v) =>
                            (v == null || !v.contains('@')) ? 'Email tidak valid' : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: indukCtrl,
                        decoration: const InputDecoration(labelText: 'NIS / NIP'),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<PeranPengguna>(
                        initialValue: peran,
                        decoration: const InputDecoration(labelText: 'Peran Pengguna'),
                        items: PeranPengguna.values
                            .map((p) => DropdownMenuItem(value: p, child: Text(p.label)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setStateDialog(() => peran = v);
                        },
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<JenjangSekolah>(
                        initialValue: jenjang,
                        decoration: const InputDecoration(labelText: 'Jenjang Sekolah'),
                        items: JenjangSekolah.values
                            .map((j) => DropdownMenuItem(value: j, child: Text(j.label)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setStateDialog(() => jenjang = v);
                        },
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: kelasCtrl,
                        decoration: const InputDecoration(labelText: 'Kelas atau Jabatan'),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: sandiCtrl,
                        decoration: const InputDecoration(labelText: 'Kata Sandi Awal'),
                        validator: (v) =>
                            (v == null || v.length < 6) ? 'Minimal 6 karakter' : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () {
                  if (kunciForm.currentState?.validate() ?? false) {
                    Navigator.of(ctx).pop(true);
                  }
                },
                child: const Text('Simpan Pengguna'),
              ),
            ],
          );
        },
      ),
    );

    if (simpan != true || !mounted) return;
    final wadah = PenyediaWadah.dari(context);
    final kebijakan = await wadah.repoKeamanan.ambilKebijakanGlobal();
    final penggunaBaru = Pengguna(
      id: 'usr-${DateTime.now().millisecondsSinceEpoch}',
      namaLengkap: namaCtrl.text.trim(),
      email: emailCtrl.text.trim().toLowerCase(),
      nomorInduk: indukCtrl.text.trim(),
      peran: peran,
      jenjang: jenjang,
      kelas: kelasCtrl.text.trim().isEmpty ? '-' : kelasCtrl.text.trim(),
      kodeSekolah: kebijakan.kodeSekolah.isEmpty
          ? KonstantaAplikasi.kodeSekolahBawaan
          : kebijakan.kodeSekolah,
      kataSandiHash: FormatIndonesia.hashKataSandi(sandiCtrl.text),
    );

    try {
      await wadah.repoOtentikasi.simpanPengguna(penggunaBaru);
      await _muatData();
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menambah akun (email mungkin sudah terdaftar): $err')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final wadah = PenyediaWadah.dari(context);
    final daftarTampil = _filterPeran == null
        ? _daftarPengguna
        : _daftarPengguna.where((p) => p.peran == _filterPeran).toList();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Kelola Akun Pengguna', style: tema.textTheme.headlineMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Tambah dan kelola Admin, Guru, serta Siswa SD, SMP, dan SMA dalam satu basis data.',
                    style: tema.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            FilledButton.icon(
              onPressed: _tambahPenggunaDialog,
              icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
              label: const Text('Tambah Akun'),
            ),
          ],
        ),
        const SizedBox(height: 14),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('Semua'),
                selected: _filterPeran == null,
                onSelected: (_) => setState(() => _filterPeran = null),
              ),
              const SizedBox(width: 8),
              ...PeranPengguna.values.map((peran) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(peran.label),
                    selected: _filterPeran == peran,
                    onSelected: (_) => setState(() => _filterPeran = peran),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (_sedangMemuat)
          const PanelStatusData(
            jenis: JenisStatusData.memuat,
            judul: 'Memuat Daftar Pengguna',
            penjelasan: 'Mengambil data akun Admin, Guru, dan Siswa...',
          )
        else if (daftarTampil.isEmpty)
          PanelStatusData(
            jenis: JenisStatusData.kosong,
            judul: 'Tidak Ada Akun pada Filter Ini',
            penjelasan: 'Tambahkan akun baru atau ubah pilihan filter peran di atas.',
            labelAksi: 'Tampilkan Semua',
            aksi: () => setState(() => _filterPeran = null),
          )
        else
          ...daftarTampil.map((pgn) {
            final adalahDiriSendiri = pgn.id == widget.penggunaAktif.id;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: KartuEditorial(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              LencanaStatus(
                                label: '${pgn.peran.label} • ${pgn.jenjang.label}',
                                ikon: Icons.badge_outlined,
                                nada: pgn.aktif ? NadaLencana.aman : NadaLencana.bahaya,
                              ),
                              if (pgn.isAkunDemo)
                                const LencanaStatus(
                                  label: 'AKUN DEMO',
                                  ikon: Icons.science_outlined,
                                  nada: NadaLencana.aksen,
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(pgn.namaLengkap, style: tema.textTheme.titleMedium),
                          Text(
                            '${pgn.email} • ID: ${pgn.nomorInduk} • ${pgn.kelas}',
                            style: tema.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (!adalahDiriSendiri)
                      IconButton(
                        tooltip: 'Hapus akun',
                        onPressed: () async {
                          await wadah.repoOtentikasi.hapusPengguna(pgn.id);
                          await _muatData();
                        },
                        icon: Icon(Icons.delete_outline, color: tema.colorScheme.error),
                      ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
