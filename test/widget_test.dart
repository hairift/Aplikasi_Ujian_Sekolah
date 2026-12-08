import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:jagaujian/inti/layanan/basis_data_lokal.dart';
import 'package:jagaujian/inti/tema/tema_aplikasi.dart';
import 'package:jagaujian/inti/wadah_ketergantungan.dart';
import 'package:jagaujian/main.dart';
import 'package:jagaujian/tampilan/fitur/siswa/ruang_ujian_layar.dart';
import 'package:jagaujian/tampilan/komponen/watermark_dinamis.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeDateFormatting('id_ID');
  });

  Future<(WadahKetergantungan, BasisDataLokal)> siapkanAplikasiUji() async {
    final basisData = BasisDataLokal(dalamMemori: true);
    await basisData.dapatkanBasisData();
    final wadah = WadahKetergantungan(basisData: basisData);
    return (wadah, basisData);
  }

  testWidgets('LayarMasuk merender akun demo dan navigasi ke peran Siswa, Guru, Admin tanpa overflow pada layar sempit 360px', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final (wadah, basisData) = await siapkanAplikasiUji();
    addTearDown(() async {
      wadah.dispose();
      await basisData.tutup();
    });

    await tester.pumpWidget(AplikasiJagaUjian(wadah: wadah));
    await tester.pumpAndSettle();

    expect(find.text('JagaUjian'), findsWidgets);
    expect(find.byType(TextFormField), findsNothing);
    await tester.tap(find.text('Masuk akun sekolah'));
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNWidgets(3));
    await tester.tap(find.text('Masuk'));
    await tester.pump();
    expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    Future<void> bukaDemo() async {
      await tester.tap(find.text('Jelajahi demo'));
      await tester.pumpAndSettle();
    }
    await bukaDemo();

    // Uji masuk cepat menggunakan tombol demo Guru
    final tombolMasukGuru = find.textContaining('guru@jagaujian.sch.id');
    await tester.dragUntilVisible(tombolMasukGuru.hitTestable(), find.byType(ListView), const Offset(0, -180));
    await tester.pumpAndSettle();
    await tester.tap(tombolMasukGuru);
    await tester.pumpAndSettle();

    expect(find.text('Ringkas'), findsOneWidget);
    expect(find.text('Bank Soal'), findsOneWidget);
    expect(find.text('Nilai & Log'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Uji perpindahan seluruh tab Guru dan tombol tema gelap
    await tester.tap(find.text('Bank Soal'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Nilai & Log'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Setelan'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Ubah ke mode gelap'));
    await tester.pumpAndSettle();
    expect(wadah.isModeGelap, isTrue);

    // Uji keluar sesi dan masuk sebagai Admin
    await tester.tap(find.byTooltip('Keluar sesi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    await bukaDemo();
    final tombolAdmin = find.textContaining('admin@jagaujian.sch.id');
    await tester.dragUntilVisible(tombolAdmin.hitTestable(), find.byType(ListView), const Offset(0, -180));
    await tester.pumpAndSettle();
    await tester.tap(tombolAdmin);
    await tester.pumpAndSettle();

    expect(find.text('Dasbor'), findsOneWidget);
    final tabPengguna = find.descendant(of: find.byType(NavigationBar), matching: find.text('Pengguna'));
    expect(tabPengguna, findsOneWidget);
    expect(find.text('Keamanan'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(tabPengguna);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Keamanan'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Kembali masuk sebagai Siswa SMA dan uji semua tab
    await tester.tap(find.byTooltip('Keluar sesi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    await bukaDemo();
    final tombolSiswa = find.textContaining('sma01@jagaujian.sch.id').last;
    await tester.dragUntilVisible(tombolSiswa.hitTestable(), find.byType(ListView), const Offset(0, -180));
    await tester.pumpAndSettle();
    await tester.tap(tombolSiswa);
    await tester.pumpAndSettle();
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Nilai'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Nilai'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Login sekolah menolak sandi salah dan membuka jadwal setelah dikoreksi', (tester) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final (wadah, db) = await siapkanAplikasiUji();
    addTearDown(() async { wadah.dispose(); await db.tutup(); });
    await tester.pumpWidget(AplikasiJagaUjian(wadah: wadah));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Masuk akun sekolah'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(1), 'sma01@jagaujian.sch.id');
    await tester.enterText(find.byType(TextFormField).last, 'keliru');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.textContaining('tidak cocok'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).last, 'Siswa123!');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Jadwal ujian'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tata letak tablet >= 720px menampilkan NavigationRail dan alur Siswa berjalan mulus', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(900, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final (wadah, basisData) = await siapkanAplikasiUji();
    addTearDown(() async {
      wadah.dispose();
      await basisData.tutup();
    });

    await tester.pumpWidget(AplikasiJagaUjian(wadah: wadah));
    await tester.pumpAndSettle();

    final demoSiswa = (await wadah.repoOtentikasi.ambilDaftarAkunDemo())
        .firstWhere((p) => p.email == 'sma01@jagaujian.sch.id');
    wadah.aturPenggunaAktif(demoSiswa);
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Nilai'), findsOneWidget);

    await tester.tap(find.text('Nilai'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Setelan'));
    await tester.pumpAndSettle();
    expect(find.textContaining('hairift@gmail.com'), findsWidgets);

    expect(tester.takeException(), isNull);
  });

  testWidgets('RuangUjianLayar menampilkan watermark, mengunci saat keluar aplikasi, dan terbuka dengan PIN pengawas', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final (wadah, basisData) = await siapkanAplikasiUji();
    addTearDown(() async {
      wadah.dispose();
      await basisData.tutup();
    });

    final siswa = (await wadah.repoOtentikasi.ambilDaftarAkunDemo())
        .firstWhere((p) => p.email == 'sma01@jagaujian.sch.id');
    final ujian = (await wadah.repoUjian.ambilSemuaUjian(
      filterJenjang: siswa.jenjang,
      hanyaAktif: true,
    )).first;
    final kebijakan = await wadah.repoKeamanan.ambilKebijakanGlobal();

    await tester.pumpWidget(
      PenyediaWadah(
        wadah: wadah,
        child: MaterialApp(
          theme: TemaAplikasi.buatTemaTerang(),
          home: RuangUjianLayar(
            ujian: ujian,
            pengguna: siswa,
            kebijakan: kebijakan,
          ),
        ),
      ),
    );

    for (var i = 0; i < 30; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 100));
      if (find.text('Menyiapkan Ruang Ujian Terkunci').evaluate().isEmpty) break;
    }
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(WatermarkDinamis), findsOneWidget);
    expect(find.textContaining('Soal 1 dari'), findsOneWidget);

    // Simulasikan siswa keluar lalu kembali ke aplikasi sehingga overlay penguncian tetap aktif
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(milliseconds: 100));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Ujian Dikunci Sementara'), findsOneWidget);

    // Masukkan PIN salah terlebih dahulu untuk memastikan validasi penolakan berjalan
    await tester.enterText(find.byType(TextField).last, '000000');
    await tester.pump(const Duration(milliseconds: 100));
    final tombolBukaKunci = find.widgetWithText(FilledButton, 'Buka Kunci dan Matikan Alarm');
    await tester.ensureVisible(tombolBukaKunci);
    await tester.pump();
    await tester.tap(tombolBukaKunci);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('PIN pengawas tidak sesuai.'), findsOneWidget);

    // Masukkan PIN pengawas yang valid untuk membuka kunci
    await tester.enterText(find.byType(TextField).last, '202699');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.ensureVisible(tombolBukaKunci);
    await tester.pump();
    await tester.tap(tombolBukaKunci);
    await tester.pump();
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 100));
      if (find.text('Ujian Dikunci Sementara').evaluate().isEmpty) break;
    }
    expect(find.text('Ujian Dikunci Sementara'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
