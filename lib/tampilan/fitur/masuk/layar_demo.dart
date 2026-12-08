import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:jagaujian/domain/entitas/pengguna.dart';
import 'package:jagaujian/inti/wadah_ketergantungan.dart';

class LayarDemo extends StatefulWidget {
  const LayarDemo({super.key});
  @override
  State<LayarDemo> createState() => _LayarDemoState();
}

class _LayarDemoState extends State<LayarDemo> {
  Future<List<Pengguna>>? _akun;
  bool _sibuk = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _akun ??= PenyediaWadah.dari(context).repoOtentikasi.ambilDaftarAkunDemo();
  }

  Future<void> _pilih(Pengguna akun) async {
    if (_sibuk) return;
    setState(() => _sibuk = true);
    try {
      final pengguna = await PenyediaWadah.dari(context).repoOtentikasi.masuk(
        identitas: akun.email,
        kodeSekolah: akun.kodeSekolah,
        kataSandi: switch (akun.peran) {
          PeranPengguna.siswa => 'Siswa123!',
          PeranPengguna.guru => 'Guru123!',
          PeranPengguna.admin => 'Admin123!',
        },
      );
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      if (pengguna != null) {
        Navigator.pop(context, pengguna);
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Akun demo ini sudah berubah. Pilih akun lain.'),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Akun gagal dibuka. Coba lagi.')),
        );
      }
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Portal ujian')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 570),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text('Akun demo', style: tema.textTheme.displaySmall),
                const SizedBox(height: 8),
                Text(
                  'Pilih peran untuk mencoba data contoh pada perangkat ini.',
                  style: tema.textTheme.bodyLarge,
                ),
                FutureBuilder<List<Pengguna>>(
                  future: _akun,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return TextButton(
                        onPressed: () => setState(
                          () =>
                              _akun = PenyediaWadah.dari(context).repoOtentikasi
                                  .ambilDaftarAkunDemo(),
                        ),
                        child: const Text('Gagal memuat akun. Coba lagi'),
                      );
                    }
                    final daftar = snapshot.data;
                    if (daftar == null) {
                      return const Center(
                        child: CircularProgressIndicator.adaptive(),
                      );
                    }
                    if (daftar.isEmpty) {
                      return const ListTile(
                        title: Text('Semua akun demo telah dinonaktifkan.'),
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final peran in [
                          PeranPengguna.siswa,
                          PeranPengguna.guru,
                          PeranPengguna.admin,
                        ])
                          if (daftar.any((akun) => akun.peran == peran)) ...[
                            Padding(
                              padding: const EdgeInsets.fromLTRB(2, 24, 0, 8),
                              child: Text(
                                peran.label,
                                style: tema.textTheme.titleMedium,
                              ),
                            ),
                            Material(
                              color: tema.colorScheme.surface,
                              borderRadius: BorderRadius.circular(14),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                children: [
                                  for (final akun in daftar.where(
                                    (p) => p.peran == peran,
                                  )) ...[
                                    ListTile(
                                      enabled: !_sibuk,
                                      onTap: () => _pilih(akun),
                                      title: Text(akun.namaLengkap),
                                      subtitle: Text(
                                        peran == PeranPengguna.siswa
                                            ? '${akun.jenjang.label} · ${akun.kelas}\n${akun.email}'
                                            : akun.email,
                                      ),
                                      trailing: const Icon(
                                        CupertinoIcons.chevron_forward,
                                        size: 16,
                                      ),
                                    ),
                                    if (akun !=
                                        daftar.lastWhere(
                                          (p) => p.peran == peran,
                                        ))
                                      const Divider(indent: 16),
                                  ],
                                ],
                              ),
                            ),
                          ],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
