import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:jagaujian/domain/entitas/pengguna.dart';
import 'package:jagaujian/inti/wadah_ketergantungan.dart';
import 'package:jagaujian/tampilan/fitur/masuk/layar_masuk.dart';
import 'package:jagaujian/tampilan/fitur/masuk/layar_demo.dart';
import 'package:jagaujian/tampilan/fitur/pengaturan/layar_pengaturan.dart';
import 'package:jagaujian/tampilan/komponen/logo_jagaujian.dart';

class PortalSekolah extends StatelessWidget {
  const PortalSekolah({super.key});

  Future<void> _buka(BuildContext context, Widget tujuan) async {
    final wadah = PenyediaWadah.dari(context);
    final pengguna = await Navigator.push<Pengguna>(
      context,
      MaterialPageRoute(builder: (_) => tujuan),
    );
    if (pengguna != null && context.mounted) {
      wadah.aturPenggunaAktif(pengguna);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final wadah = PenyediaWadah.dari(context);
    return Scaffold(
      appBar: AppBar(
        title: const LogoJagaUjian(ukuranIkon: 34, tampilkanSubjudul: false),
        actions: [
          IconButton(
            tooltip: wadah.isModeGelap
                ? 'Gunakan mode terang'
                : 'Gunakan mode gelap',
            icon: Icon(
              wadah.isModeGelap ? CupertinoIcons.sun_max : CupertinoIcons.moon,
            ),
            onPressed: () => wadah.gantiModeTema(!wadah.isModeGelap),
          ),
          IconButton(
            tooltip: 'Bantuan dan pengaturan',
            icon: const Icon(CupertinoIcons.question_circle),
            onPressed: () => Navigator.push<void>(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    const LayarPengaturan(sebagaiHalamanTerpisah: true),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, batas) {
            final lebar = batas.maxWidth >= 760;
            final pengantar = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Portal ujian', style: tema.textTheme.displaySmall),
                const SizedBox(height: 10),
                Text(
                  'Masuk untuk melihat jadwal, mengikuti ujian, atau mengelola kelas Anda.',
                  style: tema.textTheme.bodyLarge?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: () => _buka(context, const LayarMasuk()),
                  child: const Text('Masuk akun sekolah'),
                ),
                const SizedBox(height: 24),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(CupertinoIcons.compass),
                  title: const Text('Jelajahi demo'),
                  subtitle: const Text('Coba sebagai siswa, guru, atau admin'),
                  trailing: const Icon(
                    CupertinoIcons.chevron_forward,
                    size: 16,
                  ),
                  onTap: () => _buka(context, const LayarDemo()),
                ),
              ],
            );
            const gambar = ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(20)),
              child: AspectRatio(
                aspectRatio: 1.65,
                child: CustomPaint(painter: _LembarJawaban()),
              ),
            );
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: batas.maxHeight),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: lebar ? 1040 : 500),
                    child: Padding(
                      padding: EdgeInsets.all(lebar ? 40 : 24),
                      child: lebar
                          ? Row(
                              children: [
                                const Expanded(child: gambar),
                                const SizedBox(width: 48),
                                Expanded(child: pengantar),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                gambar,
                                const SizedBox(height: 28),
                                pengantar,
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// Ilustrasi lembar optik dan pensil menggunakan koordinat halaman tetap.
class _LembarJawaban extends CustomPainter {
  const _LembarJawaban();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 360, size.height / 218);
    final tinta = Paint();
    void kotak(
      double x,
      double y,
      double w,
      double h,
      Color warna, [
      double r = 0,
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
        tinta..color = warna,
      );
    }

    const hutan = Color(0xff173f3c),
        mint = Color(0xffa2ceba),
        kertas = Color(0xfffaf4df),
        garis = Color(0xff7a9d8e);
    kotak(0, 0, 360, 218, hutan);
    for (int i = 0; i < 30; i++) {
      canvas.drawLine(
        Offset(i * 22 - 250, 218),
        Offset(i * 22 - 32, 0),
        tinta
          ..color = const Color(0xff28514a)
          ..strokeWidth = .7,
      );
    }
    canvas.save();
    canvas.translate(71, 47);
    canvas.rotate(-.16);
    kotak(-9, 8, 206, 235, const Color(0xff85af9a), 6);
    kotak(0, 0, 206, 235, kertas, 5);
    kotak(18, 18, 31, 7, hutan, 2);
    kotak(18, 31, 92, 3, garis, 1);
    for (int i = 0; i < 11; i++) {
      kotak(148 + i * 3.5, 18, i.isEven ? 2 : 1, 16, hutan);
    }
    kotak(18, 48, 169, 1, garis);
    for (int row = 0; row < 7; row++) {
      final y = 67.0 + row * 20;
      kotak(18, y - 2, 11, 3, garis);
      for (int col = 0; col < 5; col++) {
        final p = Offset(49 + col * 26.0, y);
        canvas.drawCircle(
          p,
          5.0,
          tinta
            ..color = garis
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
        tinta.style = PaintingStyle.fill;
        if (col == [1, 3, 0, 2, 1, 4, 2][row]) {
          canvas.drawCircle(p, 3.6, tinta..color = hutan);
        }
      }
    }
    canvas.restore();
    canvas.translate(309, 39);
    canvas.rotate(.42);
    kotak(0, 0, 11, 135, const Color(0xffe6a855), 2);
    kotak(2, 0, 3, 134, const Color(0xffffce7b));
    kotak(0, 0, 11, 10, mint, 2);
    canvas.drawPath(
      Path()
        ..moveTo(0, 134)
        ..lineTo(11, 134)
        ..lineTo(5.5, 152)
        ..close(),
      tinta..color = kertas,
    );
    canvas.drawPath(
      Path()
        ..moveTo(3.4, 145)
        ..lineTo(7.6, 145)
        ..lineTo(5.5, 152)
        ..close(),
      tinta..color = const Color(0xff101d1a),
    );
  }

  @override
  bool shouldRepaint(_LembarJawaban oldDelegate) => false;
}
