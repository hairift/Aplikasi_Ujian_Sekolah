import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:jagaujian/inti/layanan/layanan_keamanan_perangkat.dart';
import 'package:jagaujian/domain/entitas/hasil_ujian.dart';
import 'package:jagaujian/domain/entitas/log_keamanan.dart';
import 'package:jagaujian/domain/entitas/pengaturan_keamanan.dart';
import 'package:jagaujian/domain/entitas/pengguna.dart';
import 'package:jagaujian/domain/entitas/soal.dart';
import 'package:jagaujian/domain/entitas/ujian.dart';
import 'package:jagaujian/inti/konstanta/konstanta_aplikasi.dart';
import 'package:jagaujian/inti/layanan/basis_data_lokal.dart';
import 'package:jagaujian/inti/layanan/klien_jaringan_terpin.dart';
import 'package:jagaujian/inti/layanan/layanan_umpan_balik.dart';
import 'package:jagaujian/inti/utilitas/pengacak_deterministik.dart';
import 'package:jagaujian/inti/utilitas/penghitung_nilai.dart';
import 'package:jagaujian/inti/wadah_ketergantungan.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('PengacakDeterministik', () {
    final daftarSoal = List<Soal>.generate(6, (indeks) {
      return Soal(
        id: 'soal_$indeks',
        idUjian: 'uji_mtk',
        urutan: indeks + 1,
        jenis: JenisSoal.pilihanGanda,
        pertanyaan: 'Pertanyaan nomor ${indeks + 1}',
        daftarOpsi: const [
          OpsiJawaban(idAsli: 'a', teks: 'Opsi Satu'),
          OpsiJawaban(idAsli: 'b', teks: 'Opsi Dua'),
          OpsiJawaban(idAsli: 'c', teks: 'Opsi Tiga'),
          OpsiJawaban(idAsli: 'd', teks: 'Opsi Empat'),
          OpsiJawaban(idAsli: 'e', teks: 'Opsi Lima'),
        ],
        kunciBenarId: 'c',
        bobotNilai: 10,
      );
    });

    test('konsisten untuk siswa dan ujian yang sama serta berbeda antar siswa', () {
      final paketA1 = PengacakDeterministik.siapkanPaketSoalSiswa(
        daftarSoalAsli: daftarSoal,
        idSiswa: 'siswa_01',
        idUjian: 'uji_mtk',
        acakSoal: true,
        acakOpsi: true,
      );
      final paketA2 = PengacakDeterministik.siapkanPaketSoalSiswa(
        daftarSoalAsli: daftarSoal,
        idSiswa: 'siswa_01',
        idUjian: 'uji_mtk',
        acakSoal: true,
        acakOpsi: true,
      );
      final paketB = PengacakDeterministik.siapkanPaketSoalSiswa(
        daftarSoalAsli: daftarSoal,
        idSiswa: 'siswa_02',
        idUjian: 'uji_mtk',
        acakSoal: true,
        acakOpsi: true,
      );

      expect(paketA1.map((s) => s.id).toList(), paketA2.map((s) => s.id).toList());
      expect(
        paketA1.first.daftarOpsi.map((o) => o.idAsli).toList(),
        paketA2.first.daftarOpsi.map((o) => o.idAsli).toList(),
      );
      expect(
        paketA1.map((s) => s.id).toList(),
        isNot(equals(paketB.map((s) => s.id).toList())),
      );
      expect(
        paketA1.first.daftarOpsi.map((o) => o.labelTampil).toList(),
        equals(['A', 'B', 'C', 'D', 'E']),
      );
    });
  });

  group('PenghitungNilai & Pemeringkatan', () {
    test('menghitung skor pilihan ganda teracak dan esai dengan akurat', () {
      final daftarSoal = [
        const Soal(
          id: 's1',
          idUjian: 'u1',
          urutan: 1,
          jenis: JenisSoal.pilihanGanda,
          pertanyaan: '2 + 2 = ?',
          daftarOpsi: [
            OpsiJawaban(idAsli: 'a', teks: '3', labelTampil: 'B'),
            OpsiJawaban(idAsli: 'b', teks: '4', labelTampil: 'A'),
          ],
          kunciBenarId: 'b',
          bobotNilai: 20,
        ),
        const Soal(
          id: 's2',
          idUjian: 'u1',
          urutan: 2,
          jenis: JenisSoal.esai,
          pertanyaan: 'Sebutkan ibu kota Indonesia saat ini.',
          daftarOpsi: [],
          kunciBenarId: 'jakarta, dki',
          bobotNilai: 30,
        ),
      ];

      final ringkasan = PenghitungNilai.hitung(
        daftarSoal: daftarSoal,
        jawabanSiswa: {'s1': 'b', 's2': 'Provinsi DKI Jakarta'},
      );

      expect(ringkasan.jumlahBenar, 2);
      expect(ringkasan.nilaiSkalaSeratus, 100.0);
      expect(ringkasan.ringkasanEsai, contains('Provinsi DKI Jakarta'));
    });

    test('menyusun peringkat terfilter jenjang dengan rata-rata menurun', () {
      final hasil = [
        const HasilUjian(
          id: 'h1',
          idUjian: 'u1',
          judulUjian: 'Matematika',
          mataPelajaran: 'Matematika',
          jenjang: JenjangSekolah.sma,
          idSiswa: 's_a',
          namaSiswa: 'Siswa A',
          kelasSiswa: 'XI IPA 1',
          nilaiOtomatis: 75,
          nilaiAkhir: 75,
          jumlahBenar: 3,
          totalSoal: 4,
          durasiDetikDipakai: 900,
          jumlahPelanggaran: 0,
          selesaiPadaIso: '2026-11-15T08:00:00',
        ),
        const HasilUjian(
          id: 'h2',
          idUjian: 'u1',
          judulUjian: 'Matematika',
          mataPelajaran: 'Matematika',
          jenjang: JenjangSekolah.sma,
          idSiswa: 's_b',
          namaSiswa: 'Siswa B',
          kelasSiswa: 'XI IPA 1',
          nilaiOtomatis: 95,
          nilaiAkhir: 95,
          jumlahBenar: 4,
          totalSoal: 4,
          durasiDetikDipakai: 840,
          jumlahPelanggaran: 0,
          selesaiPadaIso: '2026-11-15T08:05:00',
        ),
        const HasilUjian(
          id: 'h3',
          idUjian: 'u2',
          judulUjian: 'IPA',
          mataPelajaran: 'IPA',
          jenjang: JenjangSekolah.smp,
          idSiswa: 's_c',
          namaSiswa: 'Siswa C',
          kelasSiswa: 'VIII B',
          nilaiOtomatis: 100,
          nilaiAkhir: 100,
          jumlahBenar: 5,
          totalSoal: 5,
          durasiDetikDipakai: 600,
          jumlahPelanggaran: 0,
          selesaiPadaIso: '2026-11-15T08:10:00',
        ),
      ];

      final peringkatSma = PenghitungNilai.susunPeringkat(
        semuaHasil: hasil,
        filterJenjang: JenjangSekolah.sma,
      );
      expect(peringkatSma.length, 2);
      expect(peringkatSma.first.idSiswa, 's_b');
      expect(peringkatSma.first.peringkat, 1);
      expect(peringkatSma[1].idSiswa, 's_a');
      expect(peringkatSma[1].peringkat, 2);
    });
  });

  test('Kanal mobile yang gagal mengembalikan status tidak tersedia dan menolak aktivasi', () async {
    const kanal = MethodChannel('id.jagaujian.app/keamanan');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(kanal, (_) async => throw PlatformException(code: 'temporarily_unavailable'));
    addTearDown(() => messenger.setMockMethodCallHandler(kanal, null));
    final layanan = _KeamananSelulerUji();
    expect(await layanan.periksaKeamananPerangkat(), isNull);
    expect(await layanan.mulaiModeUjian(), isFalse);
  });

  group('KlienJaringanTerpin', () {
    test('menolak URL HTTP tidak terenkripsi dan memvalidasi format pin SHA-256', () async {
      final klien = KlienJaringanTerpin(
        daftarPinSha256Base64: KonstantaAplikasi.pinSertifikatBawaan,
      );
      final hasilHttp = await klien.ujiKoneksiTerpin(Uri.parse('http://contoh.sch.id'));
      expect(hasilHttp.berhasil, isFalse);
      expect(hasilHttp.pesan, contains('HTTPS'));

      final sertifikatPalsu = _SertifikatUji(Uint8List.fromList([1, 2, 3, 4]));
      final cocok = KlienJaringanTerpin.verifikasiSertifikat(
        sertifikat: sertifikatPalsu,
        daftarPinDiizinkan: KonstantaAplikasi.pinSertifikatBawaan,
      );
      expect(cocok, isFalse);
    });
  });

  group('BasisDataLokal & Repositori SQLite Dalam Memori', () {
    late BasisDataLokal dbLokal;
    late WadahKetergantungan wadah;

    setUp(() async {
      dbLokal = BasisDataLokal(dalamMemori: true);
      await dbLokal.dapatkanBasisData();
      wadah = WadahKetergantungan(basisData: dbLokal);
    });

    tearDown(() async {
      wadah.dispose();
      await dbLokal.tutup();
    });

    test('jadwal siswa mengikuti jenjang, kelas tujuan dan ujian lintas kelas', () async {
      Future<List<Ujian>> jadwal(String kelas) => wadah.repoUjian.ambilSemuaUjian(
        filterJenjang: JenjangSekolah.sma, kelasSiswa: kelas, hanyaAktif: true);
      final sendiri = await jadwal(' xi ipa 1 ');
      expect(sendiri, isNotEmpty);
      expect(await jadwal('XII B'), isEmpty);
      final db = await dbLokal.dapatkanBasisData();
      await db.update('ujian', {'kelas_target': 'Semua'}, where: 'id = ?', whereArgs: [sendiri.first.id]);
      expect((await jadwal('XII B')).single.id, sendiri.first.id);
    });

    test('login demo semua peran berhasil dan sandi salah ditolak', () async {
      final demo = await wadah.repoOtentikasi.ambilDaftarAkunDemo();
      expect(demo.length, greaterThanOrEqualTo(5));

      final admin = await wadah.repoOtentikasi.masuk(
        identitas: 'admin@jagaujian.sch.id',
        kataSandi: 'Admin123!',
        kodeSekolah: KonstantaAplikasi.kodeSekolahBawaan,
      );
      expect(admin?.peran, PeranPengguna.admin);

      final guru = await wadah.repoOtentikasi.masuk(
        identitas: 'guru@jagaujian.sch.id',
        kataSandi: 'Guru123!',
        kodeSekolah: KonstantaAplikasi.kodeSekolahBawaan,
      );
      expect(guru?.peran, PeranPengguna.guru);

      final gagal = await wadah.repoOtentikasi.masuk(
        identitas: 'sma01@jagaujian.sch.id',
        kataSandi: 'Salah123!',
        kodeSekolah: KonstantaAplikasi.kodeSekolahBawaan,
      );
      expect(gagal, isNull);
    });

    test('integrasi penuh simpan hasil siswa -> edit nilai guru -> perbarui rata-rata dan peringkat', () async {
      final siswaSma = await wadah.repoOtentikasi.masuk(
        identitas: 'sma01@jagaujian.sch.id',
        kataSandi: 'Siswa123!',
        kodeSekolah: KonstantaAplikasi.kodeSekolahBawaan,
      );
      expect(siswaSma, isNotNull);

      const idHasilBaru = 'hasil_uji_integrasi_1';
      await wadah.repoHasil.simpanHasil(
        HasilUjian(
          id: idHasilBaru,
          idUjian: 'ujian_sma_mtk',
          judulUjian: 'Tryout Integrasi',
          mataPelajaran: 'Matematika',
          jenjang: JenjangSekolah.sma,
          idSiswa: siswaSma!.id,
          namaSiswa: siswaSma.namaLengkap,
          kelasSiswa: siswaSma.kelas,
          nilaiOtomatis: 60.0,
          nilaiAkhir: 60.0,
          jumlahBenar: 3,
          totalSoal: 5,
          durasiDetikDipakai: 1200,
          jumlahPelanggaran: 0,
          selesaiPadaIso: DateTime.now().toIso8601String(),
        ),
      );

      final rataAwal = await wadah.repoHasil.hitungRataRataSiswa(siswaSma.id);
      await wadah.repoHasil.perbaruiNilaiGuru(
        idHasil: idHasilBaru,
        nilaiBaru: 88.0,
        isRemedial: true,
        catatanGuru: 'Nilai diperbaiki setelah remedial lisan.',
      );
      final rataBaru = await wadah.repoHasil.hitungRataRataSiswa(siswaSma.id);
      expect(rataBaru, greaterThan(rataAwal));

      final csv = wadah.repoHasil.buatCsvRekapNilai(
        await wadah.repoHasil.ambilHasilSiswa(siswaSma.id),
      );
      expect(csv, contains('Tryout Integrasi'));
      expect(csv, contains('88.0'));
    });

    test('CRUD ujian, kebijakan keamanan, log pelanggaran, dan laporan umpan balik', () async {
      const ujianBaru = Ujian(
        id: 'uji_test_1',
        judul: 'Ujian Fisika Dasar',
        mataPelajaran: 'Fisika',
        jenjang: JenjangSekolah.sma,
        kelasTarget: 'XI IPA',
        durasiMenit: 45,
        idGuruPembuat: 'guru_1',
        namaGuruPembuat: 'Rizky Pratama, S.Pd.',
        status: StatusUjian.aktif,
        pinPengawas: '202699',
        acakSoal: true,
        acakOpsi: true,
        wajibKameraProctoring: true,
        wajibModeKetat: true,
        maksPelanggaran: 3,
        dibuatPadaIso: '2026-11-15T10:00:00',
      );
      await wadah.repoUjian.simpanUjian(ujianBaru);
      final semuaUjian = await wadah.repoUjian.ambilSemuaUjian(
        filterJenjang: JenjangSekolah.sma,
      );
      expect(semuaUjian.any((u) => u.id == 'uji_test_1'), isTrue);

      await wadah.repoKeamanan.simpanKebijakanGlobal(
        const KebijakanKeamananGlobal(
          namaSekolah: 'SMA Negeri 1 Nusantara',
          kodeSekolah: KonstantaAplikasi.kodeSekolahBawaan,
          pinPengawasUtama: '123456',
          wajibLockTask: true,
          wajibBlokirVpnDanDns: true,
          wajibCekAksesibilitas: true,
          wajibDeteksiPeriferal: true,
          intervalProctoringDetik: 180,
          batasPelanggaranMaks: 3,
          pinSertifikatTls: '47DEQpj8HBSa+/TImW+5JCeuQeRkm5NMpJWZG3hSuFU=',
          modeUjiEmulatorDiizinkan: true,
        ),
      );
      final kebijakan = await wadah.repoKeamanan.ambilKebijakanGlobal();
      expect(kebijakan.pinPengawasUtama, '123456');

      await wadah.repoKeamanan.catatPelanggaran(
        const LogPelanggaran(
          id: 'log_1',
          idUjian: 'uji_test_1',
          judulUjian: 'Ujian Fisika Dasar',
          idSiswa: 'siswa_1',
          namaSiswa: 'Budi Santoso',
          jenisPelanggaran: 'Kehilangan Fokus',
          deskripsi: 'Terdeteksi jendela mengambang saat uji coba.',
          tingkat: 'kritis',
          waktuIso: '2026-11-15T10:05:00',
        ),
      );
      final log = await wadah.repoKeamanan.ambilSemuaLogPelanggaran();
      expect(log.any((l) => l.id == 'log_1'), isTrue);

      await wadah.repoKeamanan.simpanLaporanUmpanBalik(
        const LaporanUmpanBalik(
          id: 'fb_1',
          pengirimEmail: 'guru@jagaujian.sch.id',
          kategori: 'Laporan Bug',
          tingkat: 'Sedang',
          deskripsi: 'Detail pengujian umpan balik ke pengembang.',
          diagnostik: 'Android 14 / JagaUjian 1.0.0',
          waktuIso: '2026-11-15T10:10:00',
        ),
      );
    });
  });
}

class _SertifikatUji implements X509Certificate {
  _SertifikatUji(this._der);

  final Uint8List _der;

  @override
  Uint8List get der => _der;

  @override
  DateTime get endValidity => DateTime(2030);

  @override
  String get issuer => 'CN=Test';

  @override
  String get pem => '';

  @override
  Uint8List get sha1 => Uint8List(20);

  @override
  DateTime get startValidity => DateTime(2025);

  @override
  String get subject => 'CN=Test';
}

class _KeamananSelulerUji extends LayananKeamananPerangkat {
  @override
  bool get isPerangkatMobile => true;
}
