# Rancangan Arsitektur Aplikasi JagaUjian

Dokumen ini menjelaskan struktur kode, alur data lintas peran, skema basis data lokal, dan integrasi modul keamanan native pada aplikasi **JagaUjian** (SD, SMP, dan SMA).

## 1. Gambaran Umum Lapisan Arsitektur

JagaUjian menggunakan arsitektur berlapis (*layered architecture*) di dalam satu aplikasi Flutter tunggal yang melayani tiga peran (**Admin**, **Guru**, dan **Siswa**) secara luring-pertama (*offline-first*) menggunakan SQLite lokal sehingga sekolah dapat mengoperasikan ujian tanpa biaya langganan cloud bulanan.

```mermaid
flowchart TB
    UI["Lapisan Tampilan (lib/tampilan/)<br/>PortalSekolah, LayarMasuk, LayarDemo, KerangkaUtama, Peran Siswa, Guru, Admin, Setelan"]
    DI["Wadah Ketergantungan (lib/inti/wadah_ketergantungan.dart)<br/>PenyediaWadah InheritedNotifier + Sesi & Tema"]
    REPO["Lapisan Data & Repositori (lib/data/repositori/)<br/>RepositoriOtentikasi, RepositoriUjian, RepositoriHasil, RepositoriKeamanan"]
    DOMAIN["Lapisan Domain & Utilitas (lib/domain/, lib/inti/utilitas/)<br/>Entitas Data, PengacakDeterministik, PenghitungNilai, FormatIndonesia"]
    SERVICE["Lapisan Layanan (lib/inti/layanan/)<br/>BasisDataLokal, LayananKeamananPerangkat, LayananAudioUjian, KlienJaringanTerpin, LayananProctoringKamera, LayananUmpanBalik"]
    NATIVE["Lapisan Keamanan Native<br/>Android Kotlin (MainActivity, PengawasKeamananAndroid, PemutarAlarmDarurat)<br/>iOS Swift (AppDelegate, PengawasKeamananIos)"]

    UI --> DI
    DI --> REPO
    DI --> SERVICE
    REPO --> DOMAIN
    REPO --> SERVICE
    SERVICE --> NATIVE
```

## 2. Alur Penggunaan Terpadu Multi-Peran

1. **Admin Sekolah**: mengelola kebijakan keamanan global (`KebijakanKeamananGlobal`), mengatur PIN pengawas utama, mengelola daftar akun Admin/Guru/Siswa lintas jenjang SD/SMP/SMA, dan meninjau log pelanggaran serta laporan bug.
2. **Guru Pengampu**: membuat paket ujian (`Ujian`), mengelola bank butir soal pilihan ganda dan uraian singkat (`Soal`), mengaktifkan opsi acak soal/opsi dan pengawasan ketat, memantau insiden keamanan siswa, serta mengoreksi atau mengedit nilai remedial (`HasilUjian`) lalu mengekspor rekap dalam format CSV.
3. **Siswa (SD, SMP, SMA)**: menjalankan pemeriksaan prasyarat keamanan perangkat (`PrasyaratKeamananLayar`), mengerjakan soal teracak deterministik di bawah proteksi aktif (`RuangUjianLayar`) lengkap dengan *watermark* dinamis dan proctoring kamera, lalu langsung melihat nilai, rata-rata pribadi, dan papan peringkat jenjang/kelas (`HasilDanPeringkatSiswa`).

## 3. Struktur Direktori Sumber Kode

- `lib/main.dart`: titik masuk aplikasi, inisialisasi lokal tanggal Indonesia (`id_ID`), inisialisasi basis data SQLite, serta akar tema terang dan gelap.
- `lib/inti/konstanta/`: token warna terverifikasi WCAG AA (`palet_warna.dart`) dan konfigurasi bawaan aplikasi (`konstanta_aplikasi.dart`).
- `lib/inti/tema/`: definisi tipografi (`PlusJakartaSans`, `SourceSerif4`, `JetBrainsMono`) dan komponen Material 3 (`tema_aplikasi.dart`).
- `lib/inti/layanan/`: integrasi SQLite, *platform channel* keamanan perangkat, pemutar audio anti-mute, klien TLS terpin SHA-256, deteksi wajah kamera depan, dan penyusun laporan bug via email (`hairift@gmail.com`).
- `lib/inti/utilitas/`: `PengacakDeterministik` (pengacakan berbasis SHA-256 per siswa dan ujian), `PenghitungNilai` (skor PG/esai otomatis dan penyusun peringkat), dan pemformatan Indonesia (`FormatIndonesia`).
- `lib/domain/entitas/`: model data imutabel untuk `Pengguna`, `Ujian`, `Soal`, `HasilUjian`, `LogPelanggaran`, `BuktiFotoProctoring`, `StatusKeamananPerangkat`, `PeristiwaKeamanan`, dan `KebijakanKeamananGlobal`.
- `lib/data/repositori/`: kelas akses SQLite terstruktur (`RepositoriOtentikasi`, `RepositoriUjian`, `RepositoriHasil`, `RepositoriKeamanan`).
- `lib/tampilan/komponen/`: komponen antarmuka pakai ulang (`LogoJagaUjian`, `KartuEditorial`, `LencanaStatus`, `PanelStatusData`, `WatermarkDinamis`).
- `lib/tampilan/fitur/`: layar masuk, kerangka navigasi adaptif (`KerangkaUtama`), pengaturan/laporan bug, serta folder fitur `admin/`, `guru/`, dan `siswa/`.

## 4. Skema Basis Data Lokal SQLite

Basis data lokal (`jagaujian_lokal_v1.db`) disimpan di perangkat melalui `BasisDataLokal` dan menggunakan 8 tabel relasional logis berikut:

```mermaid
erDiagram
    pengguna ||--o{ hasil_ujian : "mengumpulkan"
    pengguna ||--o{ log_pelanggaran : "tercatat_pada"
    pengguna ||--o{ bukti_foto : "memiliki"
    ujian ||--o{ soal : "memuat"
    ujian ||--o{ hasil_ujian : "menghasilkan"
    ujian ||--o{ log_pelanggaran : "memantau"
    ujian ||--o{ bukti_foto : "merekam"

    pengguna {
        TEXT id PK
        TEXT nama_lengkap
        TEXT email UK
        TEXT nomor_induk
        TEXT peran
        TEXT jenjang
        TEXT kelas
        TEXT kode_sekolah
        TEXT kata_sandi_hash
        INTEGER is_akun_demo
        INTEGER aktif
    }

    ujian {
        TEXT id PK
        TEXT judul
        TEXT mata_pelajaran
        TEXT jenjang
        TEXT kelas_target
        INTEGER durasi_menit
        TEXT id_guru_pembuat
        TEXT nama_guru_pembuat
        TEXT pin_pengawas
        TEXT status
        INTEGER acak_soal
        INTEGER acak_opsi
        INTEGER wajib_kamera_proctoring
        INTEGER wajib_mode_ketat
        INTEGER maks_pelanggaran
        TEXT dibuat_pada
    }

    soal {
        TEXT id PK
        TEXT id_ujian
        INTEGER urutan
        TEXT jenis
        TEXT pertanyaan
        TEXT opsi_json
        TEXT kunci_benar_id
        INTEGER bobot_nilai
        TEXT pembahasan_singkat
    }

    hasil_ujian {
        TEXT id PK
        TEXT id_ujian
        TEXT judul_ujian
        TEXT mata_pelajaran
        TEXT id_siswa
        TEXT nama_siswa
        TEXT kelas_siswa
        TEXT jenjang
        REAL nilai_otomatis
        REAL nilai_akhir
        INTEGER jumlah_benar
        INTEGER total_soal
        INTEGER durasi_detik_dipakai
        INTEGER jumlah_pelanggaran
        TEXT selesai_pada
        INTEGER is_remedial
        TEXT catatan_guru
        TEXT jawaban_esai_ringkas
        INTEGER nilai_sudah_diedit
    }

    log_pelanggaran {
        TEXT id PK
        TEXT id_ujian
        TEXT judul_ujian
        TEXT id_siswa
        TEXT nama_siswa
        TEXT jenis_pelanggaran
        TEXT deskripsi
        TEXT waktu
        TEXT tingkat
        INTEGER sudah_ditinjau
    }

    bukti_foto {
        TEXT id PK
        TEXT id_ujian
        TEXT id_siswa
        TEXT nama_siswa
        TEXT jalur_berkas
        INTEGER jumlah_wajah
        TEXT status_keterangan
        TEXT waktu
    }

    kebijakan_keamanan {
        INTEGER id PK
        TEXT nama_sekolah
        TEXT kode_sekolah
        TEXT pin_pengawas_utama
        INTEGER wajib_lock_task
        INTEGER wajib_blokir_vpn_dns
        INTEGER wajib_cek_aksesibilitas
        INTEGER wajib_deteksi_periferal
        INTEGER interval_proctoring_detik
        INTEGER batas_pelanggaran_maks
        TEXT pin_sertifikat_tls
        INTEGER mode_uji_emulator
    }

    laporan_umpan_balik {
        TEXT id PK
        TEXT pengirim_email
        TEXT kategori
        TEXT tingkat
        TEXT deskripsi
        TEXT diagnostik
        TEXT waktu
    }
```

## 5. Algoritma Pengacakan Deterministik dan Penilaian

1. **Pengacakan Deterministik (`PengacakDeterministik`)**:
   - Benih acak (*seed*) diturunkan dari hash SHA-256 string `idSiswa::idUjian::soal` untuk mengacak urutan soal dan `idSiswa::idUjian::idSoal::opsi` untuk mengacak opsi A, B, C, D, dan E.
   - Setiap siswa menerima susunan soal serta posisi huruf opsi yang berbeda dari teman di sebelahnya, sementara koreksi tetap merujuk pada `idAsli` jawaban.
2. **Koreksi Otomatis dan Remedial (`PenghitungNilai`)**:
   - Soal pilihan ganda dicocokkan langsung dengan `kunciBenarId`, sedangkan soal uraian singkat dinilai berdasarkan kecocokan kata kunci yang diatur guru.
   - Guru dapat menyunting nilai akhir (`nilai_akhir`), memberi tanda remedial (`is_remedial`), dan menambahkan catatan pembinaan yang otomatis memperbarui rata-rata dan peringkat siswa.
