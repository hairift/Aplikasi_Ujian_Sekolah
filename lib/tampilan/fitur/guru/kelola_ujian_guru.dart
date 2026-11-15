import 'package:flutter/material.dart';
import 'package:jagaujian/domain/entitas/pengguna.dart';
import 'package:jagaujian/domain/entitas/soal.dart';
import 'package:jagaujian/domain/entitas/ujian.dart';
import 'package:jagaujian/inti/konstanta/konstanta_aplikasi.dart';
import 'package:jagaujian/inti/wadah_ketergantungan.dart';
import 'package:jagaujian/tampilan/komponen/kartu_editorial.dart';
import 'package:jagaujian/tampilan/komponen/lencana_status.dart';
import 'package:jagaujian/tampilan/komponen/panel_status_data.dart';

class KelolaUjianGuru extends StatefulWidget {
  const KelolaUjianGuru({super.key, required this.pengguna});

  final Pengguna pengguna;

  @override
  State<KelolaUjianGuru> createState() => _KelolaUjianGuruState();
}

class _KelolaUjianGuruState extends State<KelolaUjianGuru> {
  bool _sedangMemuat = true;
  List<Ujian> _daftarUjian = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _muatData());
  }

  Future<void> _muatData() async {
    setState(() => _sedangMemuat = true);
    final daftar = await PenyediaWadah.dari(context).repoUjian.ambilSemuaUjian();
    if (!mounted) return;
    setState(() {
      _daftarUjian = daftar;
      _sedangMemuat = false;
    });
  }

  Future<void> _tampilkanDialogBuatUjian() async {
    final judulCtrl = TextEditingController();
    final mapelCtrl = TextEditingController();
    final kelasCtrl = TextEditingController(text: 'XI IPA 1');
    final durasiCtrl = TextEditingController(text: '45');
    final pinCtrl = TextEditingController(text: KonstantaAplikasi.pinPengawasBawaan);
    var jenjang = JenjangSekolah.sma;
    var acakSoal = true;
    var acakOpsi = true;
    var wajibKamera = true;
    var modeKetat = false;
    final kunciForm = GlobalKey<FormState>();

    final simpan = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setStateDialog) {
            return AlertDialog(
              title: const Text('Buat Paket Ujian Baru'),
              content: SizedBox(
                width: 440,
                child: Form(
                  key: kunciForm,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: judulCtrl,
                          decoration: const InputDecoration(labelText: 'Judul Ujian'),
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: mapelCtrl,
                          decoration: const InputDecoration(labelText: 'Mata Pelajaran'),
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<JenjangSekolah>(
                          initialValue: jenjang,
                          decoration: const InputDecoration(labelText: 'Jenjang Pendidikan'),
                          items: JenjangSekolah.values
                              .map((j) => DropdownMenuItem(value: j, child: Text(j.label)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setStateDialog(() => jenjang = v);
                          },
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: kelasCtrl,
                                decoration: const InputDecoration(labelText: 'Target Kelas'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: durasiCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(labelText: 'Durasi (Menit)'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: pinCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'PIN Buka Kunci Pengawas'),
                        ),
                        const SizedBox(height: 8),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Acak urutan soal dan opsi A-E per siswa'),
                          value: acakSoal && acakOpsi,
                          onChanged: (v) {
                            setStateDialog(() {
                              acakSoal = v ?? true;
                              acakOpsi = v ?? true;
                            });
                          },
                        ),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Foto wajah berkala proctoring'),
                          value: wajibKamera,
                          onChanged: (v) => setStateDialog(() => wajibKamera = v ?? true),
                        ),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Mode Ketat (blokir penuh jika sensor gagal)'),
                          value: modeKetat,
                          onChanged: (v) => setStateDialog(() => modeKetat = v ?? false),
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
                  child: const Text('Simpan Ujian'),
                ),
              ],
            );
          },
        );
      },
    );

    if (simpan != true || !mounted) return;
    final wadah = PenyediaWadah.dari(context);
    final ujianBaru = Ujian(
      id: 'ujn-${DateTime.now().millisecondsSinceEpoch}',
      judul: judulCtrl.text.trim(),
      mataPelajaran: mapelCtrl.text.trim(),
      jenjang: jenjang,
      kelasTarget: kelasCtrl.text.trim().isEmpty ? 'Semua' : kelasCtrl.text.trim(),
      durasiMenit: int.tryParse(durasiCtrl.text.trim()) ?? 45,
      idGuruPembuat: widget.pengguna.id,
      namaGuruPembuat: widget.pengguna.namaLengkap,
      pinPengawas: pinCtrl.text.trim().isEmpty
          ? KonstantaAplikasi.pinPengawasBawaan
          : pinCtrl.text.trim(),
      status: StatusUjian.aktif,
      acakSoal: acakSoal,
      acakOpsi: acakOpsi,
      wajibKameraProctoring: wajibKamera,
      wajibModeKetat: modeKetat,
      maksPelanggaran: 3,
      dibuatPadaIso: DateTime.now().toIso8601String(),
    );
    await wadah.repoUjian.simpanUjian(ujianBaru);
    await _muatData();
  }

  Future<void> _bukaBankSoal(Ujian ujian) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => _LayarBankSoal(ujian: ujian),
      ),
    );
    await _muatData();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final wadah = PenyediaWadah.dari(context);

    return Scaffold(
      body: _sedangMemuat
          ? const Padding(
              padding: EdgeInsets.all(20),
              child: PanelStatusData(
                jenis: JenisStatusData.memuat,
                judul: 'Memuat Daftar Ujian',
                penjelasan: 'Mengambil paket ujian dan jumlah butir soal...',
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Ujian dan Bank Soal', style: tema.textTheme.headlineMedium),
                          const SizedBox(height: 4),
                          Text(
                            'Susun soal pilihan ganda (SD/SMP/SMA) atau uraian serta kelola PIN pengawas.',
                            style: tema.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton.icon(
                      onPressed: _tampilkanDialogBuatUjian,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Buat Ujian'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (_daftarUjian.isEmpty)
                  PanelStatusData(
                    jenis: JenisStatusData.kosong,
                    judul: 'Belum Ada Paket Ujian',
                    penjelasan: 'Tekan tombol Buat Ujian untuk membuat jadwal dan bank soal baru.',
                    labelAksi: 'Buat Ujian Pertama',
                    aksi: _tampilkanDialogBuatUjian,
                  )
                else
                  ..._daftarUjian.map((ujian) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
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
                                      label: '${ujian.jenjang.label} • ${ujian.status.label}',
                                      ikon: Icons.assignment_outlined,
                                      nada: ujian.status == StatusUjian.aktif
                                          ? NadaLencana.aman
                                          : NadaLencana.netral,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'PIN: ${ujian.pinPengawas}',
                                  style: tema.textTheme.bodySmall?.copyWith(fontFamily: 'JetBrainsMono'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(ujian.judul, style: tema.textTheme.titleMedium),
                            const SizedBox(height: 4),
                            Text(
                              '${ujian.mataPelajaran} • Kelas ${ujian.kelasTarget} • '
                              '${ujian.durasiMenit} menit • ${ujian.jumlahSoal} soal',
                              style: tema.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 10,
                              runSpacing: 8,
                              children: [
                                FilledButton.icon(
                                  onPressed: () => _bukaBankSoal(ujian),
                                  icon: const Icon(Icons.library_books_outlined, size: 18),
                                  label: const Text('Kelola Butir Soal'),
                                ),
                                OutlinedButton(
                                  onPressed: () async {
                                    final statusBaru = ujian.status == StatusUjian.aktif
                                        ? StatusUjian.selesai
                                        : StatusUjian.aktif;
                                    await wadah.repoUjian.perbaruiUjian(
                                      ujian.salinDengan(status: statusBaru),
                                    );
                                    await _muatData();
                                  },
                                  child: Text(
                                    ujian.status == StatusUjian.aktif
                                        ? 'Tutup Ujian'
                                        : 'Aktifkan Ujian',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
    );
  }
}

class _LayarBankSoal extends StatefulWidget {
  const _LayarBankSoal({required this.ujian});

  final Ujian ujian;

  @override
  State<_LayarBankSoal> createState() => _LayarBankSoalState();
}

class _LayarBankSoalState extends State<_LayarBankSoal> {
  bool _sedangMemuat = true;
  List<Soal> _daftarSoal = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _muatSoal());
  }

  Future<void> _muatSoal() async {
    setState(() => _sedangMemuat = true);
    final soal = await PenyediaWadah.dari(context).repoUjian.ambilSoalUjian(widget.ujian.id);
    if (!mounted) return;
    setState(() {
      _daftarSoal = soal;
      _sedangMemuat = false;
    });
  }

  Future<void> _tambahSoalDialog() async {
    final tanyaCtrl = TextEditingController();
    final jumlahOpsi = widget.ujian.jenjang.jumlahOpsiBawaan;
    final opsiCtrls = List.generate(jumlahOpsi, (_) => TextEditingController());
    final kataKunciEsaiCtrl = TextEditingController();
    final bobotCtrl = TextEditingController(text: '20');
    var jenis = JenisSoal.pilihanGanda;
    var kunciIndeks = 0;

    final simpan = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) {
          return AlertDialog(
            title: const Text('Tambah Butir Soal'),
            content: SizedBox(
              width: 460,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<JenisSoal>(
                      initialValue: jenis,
                      decoration: const InputDecoration(labelText: 'Jenis Soal'),
                      items: JenisSoal.values
                          .map((j) => DropdownMenuItem(value: j, child: Text(j.label)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setStateDialog(() => jenis = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: tanyaCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Teks Pertanyaan'),
                    ),
                    const SizedBox(height: 10),
                    if (jenis == JenisSoal.pilihanGanda) ...[
                      for (var i = 0; i < jumlahOpsi; i++) ...[
                        TextField(
                          controller: opsiCtrls[i],
                          decoration: InputDecoration(
                            labelText: 'Pilihan ${String.fromCharCode(65 + i)}',
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      DropdownButtonFormField<int>(
                        initialValue: kunciIndeks,
                        decoration: const InputDecoration(labelText: 'Kunci Jawaban Benar'),
                        items: List.generate(
                          jumlahOpsi,
                          (i) => DropdownMenuItem(
                            value: i,
                            child: Text('Pilihan ${String.fromCharCode(65 + i)}'),
                          ),
                        ),
                        onChanged: (v) => setStateDialog(() => kunciIndeks = v ?? 0),
                      ),
                    ] else ...[
                      TextField(
                        controller: kataKunciEsaiCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Kata Kunci Esai (pisahkan dengan koma)',
                          hintText: 'Contoh: fotosintesis,klorofil',
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    TextField(
                      controller: bobotCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Bobot Nilai Soal'),
                    ),
                  ],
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
                  if (tanyaCtrl.text.trim().isNotEmpty) {
                    Navigator.of(ctx).pop(true);
                  }
                },
                child: const Text('Simpan Soal'),
              ),
            ],
          );
        },
      ),
    );

    if (simpan != true || !mounted) return;
    final wadah = PenyediaWadah.dari(context);
    final daftarOpsi = jenis == JenisSoal.pilihanGanda
        ? List.generate(
            jumlahOpsi,
            (i) => OpsiJawaban(
              idAsli: String.fromCharCode(97 + i),
              teks: opsiCtrls[i].text.trim().isEmpty
                  ? 'Pilihan ${String.fromCharCode(65 + i)}'
                  : opsiCtrls[i].text.trim(),
            ),
          )
        : const <OpsiJawaban>[];

    final soalBaru = Soal(
      id: 'sl-${DateTime.now().millisecondsSinceEpoch}',
      idUjian: widget.ujian.id,
      urutan: _daftarSoal.length + 1,
      jenis: jenis,
      pertanyaan: tanyaCtrl.text.trim(),
      daftarOpsi: daftarOpsi,
      kunciBenarId: jenis == JenisSoal.pilihanGanda
          ? String.fromCharCode(97 + kunciIndeks)
          : kataKunciEsaiCtrl.text.trim(),
      bobotNilai: int.tryParse(bobotCtrl.text.trim()) ?? 20,
    );
    await wadah.repoUjian.simpanSoal(soalBaru);
    await _muatSoal();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final wadah = PenyediaWadah.dari(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Bank Soal: ${widget.ujian.mataPelajaran}'),
        actions: [
          FilledButton.icon(
            onPressed: _tambahSoalDialog,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Tambah Soal'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: _sedangMemuat
            ? const Padding(
                padding: EdgeInsets.all(20),
                child: PanelStatusData(
                  jenis: JenisStatusData.memuat,
                  judul: 'Memuat Butir Soal',
                  penjelasan: 'Mengambil daftar soal yang tersimpan...',
                ),
              )
            : _daftarSoal.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(20),
                    child: PanelStatusData(
                      jenis: JenisStatusData.kosong,
                      judul: 'Belum Ada Soal di Paket Ini',
                      penjelasan: 'Tambahkan soal pilihan ganda atau uraian singkat untuk ujian ini.',
                      labelAksi: 'Tambah Soal Pertama',
                      aksi: _tambahSoalDialog,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: _daftarSoal.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, idx) {
                      final soal = _daftarSoal[idx];
                      return KartuEditorial(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: LencanaStatus(
                                      label: 'No. ${idx + 1} • ${soal.jenis.label} • Bobot ${soal.bobotNilai}',
                                      ikon: Icons.help_outline_rounded,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                IconButton(
                                  tooltip: 'Hapus soal ini',
                                  onPressed: () async {
                                    await wadah.repoUjian.hapusSoal(soal.id);
                                    await _muatSoal();
                                  },
                                  icon: Icon(Icons.delete_outline, color: tema.colorScheme.error),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(soal.pertanyaan, style: tema.textTheme.bodyLarge),
                            if (soal.daftarOpsi.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              ...soal.daftarOpsi.map((o) {
                                final benar = o.idAsli == soal.kunciBenarId;
                                return Text(
                                  '${o.idAsli.toUpperCase()}. ${o.teks}${benar ? ' (Kunci)' : ''}',
                                  style: tema.textTheme.bodySmall?.copyWith(
                                    color: benar ? tema.colorScheme.secondary : null,
                                    fontWeight: benar ? FontWeight.w700 : null,
                                  ),
                                );
                              }),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
