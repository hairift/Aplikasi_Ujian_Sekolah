import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:jagaujian/domain/entitas/hasil_ujian.dart';
import 'package:jagaujian/domain/entitas/pengaturan_keamanan.dart';
import 'package:jagaujian/domain/entitas/pengguna.dart';
import 'package:jagaujian/domain/entitas/soal.dart';
import 'package:jagaujian/domain/entitas/ujian.dart';
import 'package:jagaujian/inti/konstanta/konstanta_aplikasi.dart';
import 'package:jagaujian/inti/utilitas/format_indonesia.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Mengelola koneksi SQLite lokal lintas Android, iOS, desktop, dan pengujian unit
/// tanpa ketergantungan layanan cloud berbayar.
class BasisDataLokal {
  BasisDataLokal({this.dalamMemori = false});

  final bool dalamMemori;
  Database? _db;

  Future<Database> dapatkanBasisData() async {
    if (_db != null) return _db!;

    if (dalamMemori) {
      sqfliteFfiInit();
      _db = await databaseFactoryFfiNoIsolate.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, versi) async {
            await _buatSkemaTabel(db);
            await _isiDataAwal(db);
          },
        ),
      );
      return _db!;
    }

    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      final jalurDesktop = p.join(Directory.current.path, '.data_lokal', 'jagaujian_lokal_v1.db');
      await Directory(p.dirname(jalurDesktop)).create(recursive: true);
      _db = await databaseFactoryFfi.openDatabase(
        jalurDesktop,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, versi) async {
            await _buatSkemaTabel(db);
            await _isiDataAwal(db);
          },
        ),
      );
      return _db!;
    }

    final jalur = p.join(await getDatabasesPath(), 'jagaujian_lokal_v1.db');
    _db = await openDatabase(
      jalur,
      version: 1,
      onCreate: (db, versi) async {
        await _buatSkemaTabel(db);
        await _isiDataAwal(db);
      },
    );
    return _db!;
  }

  Future<void> tutup() async {
    await _db?.close();
    _db = null;
  }

  Future<void> resetKeDataDemo() async {
    final db = await dapatkanBasisData();
    await db.transaction((txn) async {
      await txn.delete('bukti_foto');
      await txn.delete('log_pelanggaran');
      await txn.delete('hasil_ujian');
      await txn.delete('soal');
      await txn.delete('ujian');
      await txn.delete('pengguna');
      await txn.delete('kebijakan_keamanan');
      await txn.delete('laporan_umpan_balik');
    });
    await _isiDataAwal(db);
  }

  Future<void> _buatSkemaTabel(Database db) async {
    await db.execute('''
      CREATE TABLE pengguna (
        id TEXT PRIMARY KEY,
        nama_lengkap TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        nomor_induk TEXT NOT NULL,
        peran TEXT NOT NULL,
        jenjang TEXT NOT NULL,
        kelas TEXT,
        kode_sekolah TEXT NOT NULL,
        kata_sandi_hash TEXT NOT NULL,
        is_akun_demo INTEGER NOT NULL DEFAULT 0,
        aktif INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE ujian (
        id TEXT PRIMARY KEY,
        judul TEXT NOT NULL,
        mata_pelajaran TEXT NOT NULL,
        jenjang TEXT NOT NULL,
        kelas_target TEXT NOT NULL,
        durasi_menit INTEGER NOT NULL,
        id_guru_pembuat TEXT NOT NULL,
        nama_guru_pembuat TEXT NOT NULL,
        pin_pengawas TEXT NOT NULL,
        status TEXT NOT NULL,
        acak_soal INTEGER NOT NULL DEFAULT 1,
        acak_opsi INTEGER NOT NULL DEFAULT 1,
        wajib_kamera_proctoring INTEGER NOT NULL DEFAULT 1,
        wajib_mode_ketat INTEGER NOT NULL DEFAULT 1,
        maks_pelanggaran INTEGER NOT NULL DEFAULT 3,
        dibuat_pada TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE soal (
        id TEXT PRIMARY KEY,
        id_ujian TEXT NOT NULL,
        urutan INTEGER NOT NULL,
        jenis TEXT NOT NULL,
        pertanyaan TEXT NOT NULL,
        opsi_json TEXT NOT NULL,
        kunci_benar_id TEXT NOT NULL,
        bobot_nilai INTEGER NOT NULL DEFAULT 10,
        pembahasan_singkat TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE hasil_ujian (
        id TEXT PRIMARY KEY,
        id_ujian TEXT NOT NULL,
        judul_ujian TEXT NOT NULL,
        mata_pelajaran TEXT NOT NULL,
        id_siswa TEXT NOT NULL,
        nama_siswa TEXT NOT NULL,
        kelas_siswa TEXT NOT NULL,
        jenjang TEXT NOT NULL,
        nilai_otomatis REAL NOT NULL,
        nilai_akhir REAL NOT NULL,
        jumlah_benar INTEGER NOT NULL,
        total_soal INTEGER NOT NULL,
        durasi_detik_dipakai INTEGER NOT NULL,
        jumlah_pelanggaran INTEGER NOT NULL DEFAULT 0,
        selesai_pada TEXT NOT NULL,
        is_remedial INTEGER NOT NULL DEFAULT 0,
        catatan_guru TEXT,
        jawaban_esai_ringkas TEXT,
        nilai_sudah_diedit INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE log_pelanggaran (
        id TEXT PRIMARY KEY,
        id_ujian TEXT NOT NULL,
        judul_ujian TEXT NOT NULL,
        id_siswa TEXT NOT NULL,
        nama_siswa TEXT NOT NULL,
        jenis_pelanggaran TEXT NOT NULL,
        deskripsi TEXT NOT NULL,
        waktu TEXT NOT NULL,
        tingkat TEXT NOT NULL,
        sudah_ditinjau INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE bukti_foto (
        id TEXT PRIMARY KEY,
        id_ujian TEXT NOT NULL,
        id_siswa TEXT NOT NULL,
        nama_siswa TEXT NOT NULL,
        jalur_berkas TEXT NOT NULL,
        jumlah_wajah INTEGER NOT NULL,
        status_keterangan TEXT NOT NULL,
        waktu TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE kebijakan_keamanan (
        id INTEGER PRIMARY KEY,
        nama_sekolah TEXT NOT NULL,
        kode_sekolah TEXT NOT NULL,
        pin_pengawas_utama TEXT NOT NULL,
        wajib_lock_task INTEGER NOT NULL DEFAULT 1,
        wajib_blokir_vpn_dns INTEGER NOT NULL DEFAULT 1,
        wajib_cek_aksesibilitas INTEGER NOT NULL DEFAULT 1,
        wajib_deteksi_periferal INTEGER NOT NULL DEFAULT 1,
        interval_proctoring_detik INTEGER NOT NULL DEFAULT 45,
        batas_pelanggaran_maks INTEGER NOT NULL DEFAULT 3,
        pin_sertifikat_tls TEXT NOT NULL,
        mode_uji_emulator INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE laporan_umpan_balik (
        id TEXT PRIMARY KEY,
        pengirim_email TEXT NOT NULL,
        kategori TEXT NOT NULL,
        tingkat TEXT NOT NULL,
        deskripsi TEXT NOT NULL,
        diagnostik TEXT NOT NULL,
        waktu TEXT NOT NULL
      )
    ''');
  }

  Future<void> _isiDataAwal(Database db) async {
    final batch = db.batch();

    final kebijakan = KebijakanKeamananGlobal(
      namaSekolah: 'Sekolah Terpadu Nusantara (Mode Demo)',
      kodeSekolah: KonstantaAplikasi.kodeSekolahBawaan,
      pinPengawasUtama: KonstantaAplikasi.pinPengawasBawaan,
      wajibLockTask: true,
      wajibBlokirVpnDanDns: true,
      wajibCekAksesibilitas: true,
      wajibDeteksiPeriferal: true,
      intervalProctoringDetik: 45,
      batasPelanggaranMaks: 3,
      pinSertifikatTls: KonstantaAplikasi.pinSertifikatBawaan.first,
      modeUjiEmulatorDiizinkan: true,
    );
    batch.insert('kebijakan_keamanan', kebijakan.keMap());

    final daftarPengguna = <Pengguna>[
      Pengguna(
        id: 'usr-admin-1',
        namaLengkap: 'Budi Santoso, S.Kom (Demo)',
        email: 'admin@jagaujian.sch.id',
        nomorInduk: 'ADM-001',
        peran: PeranPengguna.admin,
        jenjang: JenjangSekolah.sma,
        kelas: 'Tata Usaha & Proktor',
        kodeSekolah: KonstantaAplikasi.kodeSekolahBawaan,
        kataSandiHash: FormatIndonesia.hashKataSandi('Admin123!'),
        isAkunDemo: true,
      ),
      Pengguna(
        id: 'usr-guru-1',
        namaLengkap: 'Siti Aminah, S.Pd (Demo)',
        email: 'guru@jagaujian.sch.id',
        nomorInduk: '198704122011012004',
        peran: PeranPengguna.guru,
        jenjang: JenjangSekolah.sma,
        kelas: 'Pengampu SD / SMP / SMA',
        kodeSekolah: KonstantaAplikasi.kodeSekolahBawaan,
        kataSandiHash: FormatIndonesia.hashKataSandi('Guru123!'),
        isAkunDemo: true,
      ),
      Pengguna(
        id: 'usr-siswa-sma-1',
        namaLengkap: 'Raka Pratama (Demo SMA)',
        email: 'sma01@jagaujian.sch.id',
        nomorInduk: '24110081',
        peran: PeranPengguna.siswa,
        jenjang: JenjangSekolah.sma,
        kelas: 'XI IPA 1',
        kodeSekolah: KonstantaAplikasi.kodeSekolahBawaan,
        kataSandiHash: FormatIndonesia.hashKataSandi('Siswa123!'),
        isAkunDemo: true,
      ),
      Pengguna(
        id: 'usr-siswa-sma-2',
        namaLengkap: 'Kirana Dewi (Demo SMA)',
        email: 'sma02@jagaujian.sch.id',
        nomorInduk: '24110082',
        peran: PeranPengguna.siswa,
        jenjang: JenjangSekolah.sma,
        kelas: 'XI IPA 1',
        kodeSekolah: KonstantaAplikasi.kodeSekolahBawaan,
        kataSandiHash: FormatIndonesia.hashKataSandi('Siswa123!'),
        isAkunDemo: true,
      ),
      Pengguna(
        id: 'usr-siswa-smp-1',
        namaLengkap: 'Nadia Putri (Demo SMP)',
        email: 'smp01@jagaujian.sch.id',
        nomorInduk: '24080042',
        peran: PeranPengguna.siswa,
        jenjang: JenjangSekolah.smp,
        kelas: 'VIII B',
        kodeSekolah: KonstantaAplikasi.kodeSekolahBawaan,
        kataSandiHash: FormatIndonesia.hashKataSandi('Siswa123!'),
        isAkunDemo: true,
      ),
      Pengguna(
        id: 'usr-siswa-sd-1',
        namaLengkap: 'Dimas Mahendra (Demo SD)',
        email: 'sd01@jagaujian.sch.id',
        nomorInduk: '24060015',
        peran: PeranPengguna.siswa,
        jenjang: JenjangSekolah.sd,
        kelas: 'VI A',
        kodeSekolah: KonstantaAplikasi.kodeSekolahBawaan,
        kataSandiHash: FormatIndonesia.hashKataSandi('Siswa123!'),
        isAkunDemo: true,
      ),
    ];
    for (final pgn in daftarPengguna) {
      batch.insert('pengguna', pgn.keMap());
    }

    final waktuSekarang = DateTime.now();
    final daftarUjian = <Ujian>[
      Ujian(
        id: 'ujn-sma-mat',
        judul: 'Penilaian Akhir Semester Matematika Wajib',
        mataPelajaran: 'Matematika',
        jenjang: JenjangSekolah.sma,
        kelasTarget: 'XI IPA 1',
        durasiMenit: 45,
        idGuruPembuat: 'usr-guru-1',
        namaGuruPembuat: 'Siti Aminah, S.Pd (Demo)',
        pinPengawas: KonstantaAplikasi.pinPengawasBawaan,
        status: StatusUjian.aktif,
        acakSoal: true,
        acakOpsi: true,
        wajibKameraProctoring: true,
        wajibModeKetat: false,
        maksPelanggaran: 3,
        dibuatPadaIso: waktuSekarang.subtract(const Duration(days: 1)).toIso8601String(),
      ),
      Ujian(
        id: 'ujn-smp-ipa',
        judul: 'Ujian Tengah Semester Ilmu Pengetahuan Alam',
        mataPelajaran: 'IPA Terpadu',
        jenjang: JenjangSekolah.smp,
        kelasTarget: 'VIII B',
        durasiMenit: 35,
        idGuruPembuat: 'usr-guru-1',
        namaGuruPembuat: 'Siti Aminah, S.Pd (Demo)',
        pinPengawas: KonstantaAplikasi.pinPengawasBawaan,
        status: StatusUjian.aktif,
        acakSoal: true,
        acakOpsi: true,
        wajibKameraProctoring: true,
        wajibModeKetat: false,
        maksPelanggaran: 3,
        dibuatPadaIso: waktuSekarang.subtract(const Duration(days: 1)).toIso8601String(),
      ),
      Ujian(
        id: 'ujn-sd-tematik',
        judul: 'Evaluasi Harian Tematik dan Literasi',
        mataPelajaran: 'Bahasa Indonesia & Sains',
        jenjang: JenjangSekolah.sd,
        kelasTarget: 'VI A',
        durasiMenit: 30,
        idGuruPembuat: 'usr-guru-1',
        namaGuruPembuat: 'Siti Aminah, S.Pd (Demo)',
        pinPengawas: KonstantaAplikasi.pinPengawasBawaan,
        status: StatusUjian.aktif,
        acakSoal: true,
        acakOpsi: true,
        wajibKameraProctoring: false,
        wajibModeKetat: false,
        maksPelanggaran: 3,
        dibuatPadaIso: waktuSekarang.subtract(const Duration(hours: 6)).toIso8601String(),
      ),
      Ujian(
        id: 'ujn-sma-sejarah',
        judul: 'Kuis Sejarah Pergerakan Nasional',
        mataPelajaran: 'Sejarah Indonesia',
        jenjang: JenjangSekolah.sma,
        kelasTarget: 'XI IPA 1',
        durasiMenit: 20,
        idGuruPembuat: 'usr-guru-1',
        namaGuruPembuat: 'Siti Aminah, S.Pd (Demo)',
        pinPengawas: KonstantaAplikasi.pinPengawasBawaan,
        status: StatusUjian.aktif,
        acakSoal: true,
        acakOpsi: true,
        wajibKameraProctoring: true,
        wajibModeKetat: false,
        maksPelanggaran: 3,
        dibuatPadaIso: waktuSekarang.subtract(const Duration(hours: 2)).toIso8601String(),
      ),
    ];
    for (final u in daftarUjian) {
      batch.insert('ujian', u.keMap());
    }

    final daftarSoal = <Soal>[
      // Soal SMA Matematika (5 opsi A-E + 1 Esai)
      const Soal(
        id: 'sl-sma-1',
        idUjian: 'ujn-sma-mat',
        urutan: 1,
        jenis: JenisSoal.pilihanGanda,
        pertanyaan: 'Diketahui fungsi f(x) = 3x - 4 dan g(x) = x^2 + 2. Nilai komposisi (f o g)(2) adalah...',
        daftarOpsi: [
          OpsiJawaban(idAsli: 'a', teks: '10'),
          OpsiJawaban(idAsli: 'b', teks: '14'),
          OpsiJawaban(idAsli: 'c', teks: '18'),
          OpsiJawaban(idAsli: 'd', teks: '6'),
          OpsiJawaban(idAsli: 'e', teks: '22'),
        ],
        kunciBenarId: 'b',
        bobotNilai: 20,
      ),
      const Soal(
        id: 'sl-sma-2',
        idUjian: 'ujn-sma-mat',
        urutan: 2,
        jenis: JenisSoal.pilihanGanda,
        pertanyaan: 'Jumlah 6 suku pertama deret aritmetika dengan suku awal 4 dan beda 3 adalah...',
        daftarOpsi: [
          OpsiJawaban(idAsli: 'a', teks: '57'),
          OpsiJawaban(idAsli: 'b', teks: '63'),
          OpsiJawaban(idAsli: 'c', teks: '69'),
          OpsiJawaban(idAsli: 'd', teks: '72'),
          OpsiJawaban(idAsli: 'e', teks: '54'),
        ],
        kunciBenarId: 'c',
        bobotNilai: 20,
      ),
      const Soal(
        id: 'sl-sma-3',
        idUjian: 'ujn-sma-mat',
        urutan: 3,
        jenis: JenisSoal.pilihanGanda,
        pertanyaan: 'Nilai determinan matriks A = [[5, 2], [3, 4]] adalah...',
        daftarOpsi: [
          OpsiJawaban(idAsli: 'a', teks: '14'),
          OpsiJawaban(idAsli: 'b', teks: '26'),
          OpsiJawaban(idAsli: 'c', teks: '11'),
          OpsiJawaban(idAsli: 'd', teks: '20'),
          OpsiJawaban(idAsli: 'e', teks: '8'),
        ],
        kunciBenarId: 'a',
        bobotNilai: 20,
      ),
      const Soal(
        id: 'sl-sma-4',
        idUjian: 'ujn-sma-mat',
        urutan: 4,
        jenis: JenisSoal.pilihanGanda,
        pertanyaan: 'Turunan pertama dari y = 2x^3 - 5x + 9 adalah...',
        daftarOpsi: [
          OpsiJawaban(idAsli: 'a', teks: '6x^2 + 5'),
          OpsiJawaban(idAsli: 'b', teks: '6x^2 - 5'),
          OpsiJawaban(idAsli: 'c', teks: '3x^2 - 5'),
          OpsiJawaban(idAsli: 'd', teks: '6x - 5'),
          OpsiJawaban(idAsli: 'e', teks: '2x^2 - 5'),
        ],
        kunciBenarId: 'b',
        bobotNilai: 20,
      ),
      const Soal(
        id: 'sl-sma-5',
        idUjian: 'ujn-sma-mat',
        urutan: 5,
        jenis: JenisSoal.esai,
        pertanyaan: 'Jelaskan secara singkat syarat dua vektor saling tegak lurus menggunakan perkalian titik (dot product).',
        daftarOpsi: [],
        kunciBenarId: 'nol,0,tegak lurus',
        bobotNilai: 20,
      ),

      // Soal SMA Sejarah
      const Soal(
        id: 'sl-sej-1',
        idUjian: 'ujn-sma-sejarah',
        urutan: 1,
        jenis: JenisSoal.pilihanGanda,
        pertanyaan: 'Organisasi pergerakan modern pertama di Indonesia yang berdiri pada 20 Mei 1908 adalah...',
        daftarOpsi: [
          OpsiJawaban(idAsli: 'a', teks: 'Sarekat Islam'),
          OpsiJawaban(idAsli: 'b', teks: 'Budi Utomo'),
          OpsiJawaban(idAsli: 'c', teks: 'Indische Partij'),
          OpsiJawaban(idAsli: 'd', teks: 'Perhimpunan Indonesia'),
          OpsiJawaban(idAsli: 'e', teks: 'Taman Siswa'),
        ],
        kunciBenarId: 'b',
        bobotNilai: 50,
      ),
      const Soal(
        id: 'sl-sej-2',
        idUjian: 'ujn-sma-sejarah',
        urutan: 2,
        jenis: JenisSoal.pilihanGanda,
        pertanyaan: 'Kongres Pemuda II yang melahirkan ikrar Sumpah Pemuda diselenggarakan di kota...',
        daftarOpsi: [
          OpsiJawaban(idAsli: 'a', teks: 'Bandung'),
          OpsiJawaban(idAsli: 'b', teks: 'Yogyakarta'),
          OpsiJawaban(idAsli: 'c', teks: 'Surabaya'),
          OpsiJawaban(idAsli: 'd', teks: 'Batavia (Jakarta)'),
          OpsiJawaban(idAsli: 'e', teks: 'Semarang'),
        ],
        kunciBenarId: 'd',
        bobotNilai: 50,
      ),

      // Soal SMP IPA (4 opsi A-D)
      const Soal(
        id: 'sl-smp-1',
        idUjian: 'ujn-smp-ipa',
        urutan: 1,
        jenis: JenisSoal.pilihanGanda,
        pertanyaan: 'Bagian sel tumbuhan yang berfungsi sebagai tempat berlangsungnya fotosintesis adalah...',
        daftarOpsi: [
          OpsiJawaban(idAsli: 'a', teks: 'Mitokondria'),
          OpsiJawaban(idAsli: 'b', teks: 'Kloroplas'),
          OpsiJawaban(idAsli: 'c', teks: 'Ribosom'),
          OpsiJawaban(idAsli: 'd', teks: 'Vakuola'),
        ],
        kunciBenarId: 'b',
        bobotNilai: 25,
      ),
      const Soal(
        id: 'sl-smp-2',
        idUjian: 'ujn-smp-ipa',
        urutan: 2,
        jenis: JenisSoal.pilihanGanda,
        pertanyaan: 'Jika gaya sebesar 40 N bekerja pada benda bermassa 8 kg, percepatan yang dialami benda adalah...',
        daftarOpsi: [
          OpsiJawaban(idAsli: 'a', teks: '5 m/s^2'),
          OpsiJawaban(idAsli: 'b', teks: '320 m/s^2'),
          OpsiJawaban(idAsli: 'c', teks: '0,2 m/s^2'),
          OpsiJawaban(idAsli: 'd', teks: '32 m/s^2'),
        ],
        kunciBenarId: 'a',
        bobotNilai: 25,
      ),
      const Soal(
        id: 'sl-smp-3',
        idUjian: 'ujn-smp-ipa',
        urutan: 3,
        jenis: JenisSoal.pilihanGanda,
        pertanyaan: 'Perubahan wujud benda dari gas langsung menjadi padat disebut...',
        daftarOpsi: [
          OpsiJawaban(idAsli: 'a', teks: 'Menyublim'),
          OpsiJawaban(idAsli: 'b', teks: 'Mengembun'),
          OpsiJawaban(idAsli: 'c', teks: 'Mengkristal (Deposisi)'),
          OpsiJawaban(idAsli: 'd', teks: 'Membeku'),
        ],
        kunciBenarId: 'c',
        bobotNilai: 25,
      ),
      const Soal(
        id: 'sl-smp-4',
        idUjian: 'ujn-smp-ipa',
        urutan: 4,
        jenis: JenisSoal.pilihanGanda,
        pertanyaan: 'Pembuluh darah yang membawa darah kaya oksigen dari paru-paru kembali ke jantung adalah...',
        daftarOpsi: [
          OpsiJawaban(idAsli: 'a', teks: 'Arteri pulmonalis'),
          OpsiJawaban(idAsli: 'b', teks: 'Vena pulmonalis'),
          OpsiJawaban(idAsli: 'c', teks: 'Vena cava superior'),
          OpsiJawaban(idAsli: 'd', teks: 'Aorta'),
        ],
        kunciBenarId: 'b',
        bobotNilai: 25,
      ),

      // Soal SD Tematik (4 opsi A-D dengan bahasa ramah anak SD)
      const Soal(
        id: 'sl-sd-1',
        idUjian: 'ujn-sd-tematik',
        urutan: 1,
        jenis: JenisSoal.pilihanGanda,
        pertanyaan: 'Kalimat utama yang terletak di awal paragraf disebut paragraf...',
        daftarOpsi: [
          OpsiJawaban(idAsli: 'a', teks: 'Deduktif'),
          OpsiJawaban(idAsli: 'b', teks: 'Induktif'),
          OpsiJawaban(idAsli: 'c', teks: 'Campuran'),
          OpsiJawaban(idAsli: 'd', teks: 'Naratif'),
        ],
        kunciBenarId: 'a',
        bobotNilai: 25,
      ),
      const Soal(
        id: 'sl-sd-2',
        idUjian: 'ujn-sd-tematik',
        urutan: 2,
        jenis: JenisSoal.pilihanGanda,
        pertanyaan: 'Planet terbesar di dalam tata surya kita adalah...',
        daftarOpsi: [
          OpsiJawaban(idAsli: 'a', teks: 'Mars'),
          OpsiJawaban(idAsli: 'b', teks: 'Saturnus'),
          OpsiJawaban(idAsli: 'c', teks: 'Jupiter'),
          OpsiJawaban(idAsli: 'd', teks: 'Bumi'),
        ],
        kunciBenarId: 'c',
        bobotNilai: 25,
      ),
      const Soal(
        id: 'sl-sd-3',
        idUjian: 'ujn-sd-tematik',
        urutan: 3,
        jenis: JenisSoal.pilihanGanda,
        pertanyaan: 'Contoh sumber energi alternatif yang ramah lingkungan berasal dari panas bumi disebut...',
        daftarOpsi: [
          OpsiJawaban(idAsli: 'a', teks: 'Batu bara'),
          OpsiJawaban(idAsli: 'b', teks: 'Geotermal'),
          OpsiJawaban(idAsli: 'c', teks: 'Solar diesel'),
          OpsiJawaban(idAsli: 'd', teks: 'Minyak tanah'),
        ],
        kunciBenarId: 'b',
        bobotNilai: 25,
      ),
      const Soal(
        id: 'sl-sd-4',
        idUjian: 'ujn-sd-tematik',
        urutan: 4,
        jenis: JenisSoal.pilihanGanda,
        pertanyaan: 'Hasil dari 3/4 + 1/2 dalam bentuk pecahan paling sederhana adalah...',
        daftarOpsi: [
          OpsiJawaban(idAsli: 'a', teks: '1 1/4'),
          OpsiJawaban(idAsli: 'b', teks: '4/6'),
          OpsiJawaban(idAsli: 'c', teks: '1 1/2'),
          OpsiJawaban(idAsli: 'd', teks: '5/8'),
        ],
        kunciBenarId: 'a',
        bobotNilai: 25,
      ),
    ];
    for (final s in daftarSoal) {
      batch.insert('soal', s.keMap());
    }

    // Riwayat hasil demo agar grafik rata-rata & ranking terisi secara nyata dari SQLite.
    final hasilDemo = <HasilUjian>[
      HasilUjian(
        id: 'hsl-demo-1',
        idUjian: 'ujn-arsip-fisika',
        judulUjian: 'Ulangan Harian Dinamika Gerak (Demo)',
        mataPelajaran: 'Fisika',
        idSiswa: 'usr-siswa-sma-1',
        namaSiswa: 'Raka Pratama (Demo SMA)',
        kelasSiswa: 'XI IPA 1',
        jenjang: JenjangSekolah.sma,
        nilaiOtomatis: 78.0,
        nilaiAkhir: 84.0,
        jumlahBenar: 8,
        totalSoal: 10,
        durasiDetikDipakai: 1420,
        jumlahPelanggaran: 0,
        selesaiPadaIso: waktuSekarang.subtract(const Duration(days: 10)).toIso8601String(),
        isRemedial: true,
        catatanGuru: 'Nilai diperbarui setelah tugas remedial dikumpulkan.',
        nilaiSudahDiedit: true,
      ),
      HasilUjian(
        id: 'hsl-demo-2',
        idUjian: 'ujn-arsip-bindo',
        judulUjian: 'Evaluasi Teks Argumentasi (Demo)',
        mataPelajaran: 'Bahasa Indonesia',
        idSiswa: 'usr-siswa-sma-1',
        namaSiswa: 'Raka Pratama (Demo SMA)',
        kelasSiswa: 'XI IPA 1',
        jenjang: JenjangSekolah.sma,
        nilaiOtomatis: 90.0,
        nilaiAkhir: 90.0,
        jumlahBenar: 9,
        totalSoal: 10,
        durasiDetikDipakai: 1180,
        jumlahPelanggaran: 0,
        selesaiPadaIso: waktuSekarang.subtract(const Duration(days: 4)).toIso8601String(),
      ),
      HasilUjian(
        id: 'hsl-demo-3',
        idUjian: 'ujn-arsip-fisika',
        judulUjian: 'Ulangan Harian Dinamika Gerak (Demo)',
        mataPelajaran: 'Fisika',
        idSiswa: 'usr-siswa-sma-2',
        namaSiswa: 'Kirana Dewi (Demo SMA)',
        kelasSiswa: 'XI IPA 1',
        jenjang: JenjangSekolah.sma,
        nilaiOtomatis: 92.0,
        nilaiAkhir: 92.0,
        jumlahBenar: 9,
        totalSoal: 10,
        durasiDetikDipakai: 1300,
        jumlahPelanggaran: 0,
        selesaiPadaIso: waktuSekarang.subtract(const Duration(days: 10)).toIso8601String(),
      ),
      HasilUjian(
        id: 'hsl-demo-4',
        idUjian: 'ujn-arsip-bindo',
        judulUjian: 'Evaluasi Teks Argumentasi (Demo)',
        mataPelajaran: 'Bahasa Indonesia',
        idSiswa: 'usr-siswa-sma-2',
        namaSiswa: 'Kirana Dewi (Demo SMA)',
        kelasSiswa: 'XI IPA 1',
        jenjang: JenjangSekolah.sma,
        nilaiOtomatis: 88.0,
        nilaiAkhir: 88.0,
        jumlahBenar: 9,
        totalSoal: 10,
        durasiDetikDipakai: 1210,
        jumlahPelanggaran: 0,
        selesaiPadaIso: waktuSekarang.subtract(const Duration(days: 4)).toIso8601String(),
      ),
      HasilUjian(
        id: 'hsl-demo-5',
        idUjian: 'ujn-arsip-mat-smp',
        judulUjian: 'Latihan Persamaan Linear (Demo)',
        mataPelajaran: 'Matematika',
        idSiswa: 'usr-siswa-smp-1',
        namaSiswa: 'Nadia Putri (Demo SMP)',
        kelasSiswa: 'VIII B',
        jenjang: JenjangSekolah.smp,
        nilaiOtomatis: 86.0,
        nilaiAkhir: 86.0,
        jumlahBenar: 9,
        totalSoal: 10,
        durasiDetikDipakai: 1120,
        jumlahPelanggaran: 0,
        selesaiPadaIso: waktuSekarang.subtract(const Duration(days: 5)).toIso8601String(),
      ),
      HasilUjian(
        id: 'hsl-demo-6',
        idUjian: 'ujn-arsip-mat-sd',
        judulUjian: 'Latihan Pecahan & Bangun Datar (Demo)',
        mataPelajaran: 'Matematika',
        idSiswa: 'usr-siswa-sd-1',
        namaSiswa: 'Dimas Mahendra (Demo SD)',
        kelasSiswa: 'VI A',
        jenjang: JenjangSekolah.sd,
        nilaiOtomatis: 95.0,
        nilaiAkhir: 95.0,
        jumlahBenar: 19,
        totalSoal: 20,
        durasiDetikDipakai: 980,
        jumlahPelanggaran: 0,
        selesaiPadaIso: waktuSekarang.subtract(const Duration(days: 3)).toIso8601String(),
      ),
    ];
    for (final h in hasilDemo) {
      batch.insert('hasil_ujian', h.keMap());
    }

    await batch.commit(noResult: true);
  }
}
