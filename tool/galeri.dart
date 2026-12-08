import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:jagaujian/inti/layanan/basis_data_lokal.dart';
import 'package:jagaujian/inti/tema/tema_aplikasi.dart';
import 'package:jagaujian/inti/wadah_ketergantungan.dart';
import 'package:jagaujian/main.dart';
import 'package:jagaujian/tampilan/fitur/siswa/ruang_ujian_layar.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
    final manifes =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    for (final keluarga in manifes) {
      final loader = FontLoader(keluarga['family'] as String);
      for (final font in keluarga['fonts']) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
  });
  testWidgets('Render galeri dengan akun contoh dan basis data dalam memori', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final db = BasisDataLokal(dalamMemori: true);
    await db.dapatkanBasisData();
    final wadah = WadahKetergantungan(basisData: db);
    wadah.layananAudio.aturSuaraInteraktif(false);
    final kunci = GlobalKey();
    Future<void> tampilkan(Widget app) =>
        tester.pumpWidget(RepaintBoundary(key: kunci, child: app));
    Future<void> foto(String nama) async {
      await tester.pump();
      final batas =
          kunci.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final gambar = await batas.toImage(pixelRatio: 2);
        final data = await gambar.toByteData(format: ui.ImageByteFormat.png);
        await File('docs/screenshots/$nama.png')
            .writeAsBytes(data!.buffer.asUint8List());
        gambar.dispose();
      });
      expect(tester.takeException(), isNull);
    }

    Future<void> ketuk(String teks) async {
      final item = find.text(teks).last;
      await tester.ensureVisible(item);
      await tester.tap(item);
      await tester.pumpAndSettle();
    }

    final akun = await wadah.repoOtentikasi.ambilDaftarAkunDemo();
    final siswa = akun.firstWhere((a) => a.email == 'sma01@jagaujian.sch.id');
    await tampilkan(AplikasiJagaUjian(wadah: wadah));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => precacheImage(
        const AssetImage('assets/images/logo_jagaujian.png'),
        kunci.currentContext!,
      ),
    );
    await tester.pump();
    await foto('00_portal');
    await ketuk('Masuk akun sekolah');
    await foto('01_layar_masuk');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await ketuk('Jelajahi demo');
    await foto('01b_akun_demo');
    await tester.pageBack();
    await tester.pumpAndSettle();
    wadah.aturPenggunaAktif(siswa);
    await tester.pumpAndSettle();
    await foto('02_beranda_siswa');
    await ketuk('Periksa perangkat');
    expect(find.text('Kesiapan ujian'), findsOneWidget);
    await foto('03_prasyarat_keamanan');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await ketuk('Nilai');
    await foto('05_hasil_peringkat_siswa');
    for (final peran in ['guru', 'admin']) {
      wadah.keluarSesi();
      await tester.pumpAndSettle();
      wadah.aturPenggunaAktif(akun.firstWhere((a) => a.peran.kode == peran));
      await tester.pumpAndSettle();
      await foto(peran == 'guru' ? '06_dasbor_guru_nilai' : '07_dasbor_admin');
    }
    await ketuk('Setelan');
    wadah.gantiModeTema(true);
    await tester.pumpAndSettle();
    await foto('08_setelan_gelap_bug');
    final ujian = (await wadah.repoUjian.ambilSemuaUjian(
      filterJenjang: siswa.jenjang,
      hanyaAktif: true,
    )).first;
    final kebijakan = await wadah.repoKeamanan.ambilKebijakanGlobal();
    await tampilkan(
      PenyediaWadah(
        wadah: wadah,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: TemaAplikasi.buatTemaTerang(),
          home: RuangUjianLayar(
            ujian: ujian,
            pengguna: siswa,
            kebijakan: kebijakan,
          ),
        ),
      ),
    );
    for (
      var i = 0;
      i < 40 && find.textContaining('Soal 1 dari').evaluate().isEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.textContaining('Soal 1 dari'), findsOneWidget);
    await foto('04_ruang_ujian_watermark');
    await tester.pumpWidget(const SizedBox());
    wadah.dispose();
    await db.tutup();
  });
}
