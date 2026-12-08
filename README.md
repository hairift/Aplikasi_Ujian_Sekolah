<div align="center">
  <img src="assets/images/logo_jagaujian.png" alt="Logo JagaUjian" width="112" />
  <h1>JagaUjian</h1>
  <p><strong>Portal ujian sekolah dengan pemeriksaan perangkat dan pengawasan sesi</strong></p>
  <p>
    Gratis pakai untuk sekolah â€¢ Offline-First SQLite â€¢ Android &amp; iOS Flutter â€¢ Pelaporan Bug ke <code>hairift@gmail.com</code>
  </p>
</div>

---

## Ringkasan Produk

**JagaUjian** menyatukan kebutuhan **Admin Sekolah**, **Guru Pengampu**, dan **Siswa (jenjang SD, SMP, hingga SMA)** di dalam satu aplikasi Flutter tunggal tanpa biaya langganan cloud bulanan. Seluruh bank soal, pengacakan deterministik, penilaian otomatis, peringkat jenjang, log insiden pengawasan, dan foto kamera proctoring disimpan terstruktur di SQLite lokal (`BasisDataLokal`).

Dokumentasi teknis dan operasional lengkap tersedia pada berkas berikut:

- [Rancangan Arsitektur Sistem &amp; Skema Basis Data](docs/ARSITEKTUR.md)
- [Dokumentasi Teknis Keamanan Android &amp; iOS](docs/KEAMANAN.md)
- [Panduan Pengguna &amp; Skenario Uji Demo](docs/PANDUAN_PENGGUNA.md)
- [Desain aplikasi, rencana pengembangan, dan prompt](DESIGN.md)
- [Lisensi Gratis Pakai Sekolah (Milik Sendiri)](LICENSE)

---

## Arsitektur Terpadu Multi-Peran

```mermaid
flowchart TB
    UI["Antarmuka Multi-Peran (Portal sekolah, Siswa, Guru, Admin, Setelan)"]
    DI["Wadah Ketergantungan &amp; Manajemen Sesi"]
    REPO["Repositori Data SQLite (Otentikasi, Ujian, Hasil, Keamanan)"]
    UTIL["Utilitas Deterministik (PengacakDeterministik SHA-256, PenghitungNilai)"]
    SERV["Layanan Keamanan, Audio Anti-Mute, TLS Pinning, Kamera ML Kit, Lapor Bug"]
    NATIVE["Kanal Native: Android Kotlin &amp; iOS Swift"]

    UI --> DI
    DI --> REPO
    DI --> SERV
    REPO --> UTIL
    REPO --> SERV
    SERV --> NATIVE
```

---

## Fitur Keamanan &amp; Operasional Lengkap

| Kategori | Kemampuan yang Diimplementasikan | Modul Sumber |
| :--- | :--- | :--- |
| **Deteksi Keluar Aplikasi &amp; Alarm Anti-Mute** | Mendeteksi `onUserLeaveHint` / `onStop` (Android) dan `didEnterBackgroundNotification` (iOS) serta `WidgetsBindingObserver`; membunyikan sirene pada kanal `STREAM_ALARM` dan ucapan peringatan `TextToSpeech` `id_ID` meski media dibisukan, lalu mengunci layar hingga PIN pengawas dimasukkan. | `PemutarAlarmDarurat.kt`, `MainActivity.kt`, `AppDelegate.swift`, `ruang_ujian_layar.dart` |
| **Pengawasan tangkapan dan rekaman layar** | Memasang `WindowManager.LayoutParams.FLAG_SECURE` di Android selama ruang ujian aktif dan `pelindungLayar` buram berbasis `UIScreen.isCaptured` di iOS. | `MainActivity.kt`, `AppDelegate.swift`, `PengawasKeamananIos.swift` |
| **Screen Pinning / Lock Task Mode** | Mengaktifkan `startLockTask()` / `stopLockTask()` di Android serta memeriksa status Guided Access (`UIAccessibility.isGuidedAccessEnabled`) di iOS. | `MainActivity.kt`, `PengawasKeamananIos.swift` |
| **Deteksi Root, Jailbreak, Emulator &amp; ADB** | Memeriksa tag build, biner `su`/Magisk/LSPosed, status `ADB_ENABLED` di Android, serta jalur jailbreak dan injeksi pustaka (`FridaGadget`, `SSLKillSwitch`) di iOS. | `PengawasKeamananAndroid.kt`, `PengawasKeamananIos.swift` |
| **Deteksi Kehilangan Fokus &amp; Overlay** | Memantau `onWindowFocusChanged`, `MotionEvent.FLAG_WINDOW_IS_OBSCURED`, `filterTouchesWhenObscured`, dan izin `Settings.canDrawOverlays` untuk memblokir aplikasi mengambang dan mengunci layar otomatis saat fokus jendela terganggu. | `MainActivity.kt`, `PengawasKeamananAndroid.kt` |
| **Blokir Multi-Window &amp; Split Screen** | Menetapkan `android:resizeableActivity="false"`, mengunci orientasi potret, memantau `onMultiWindowModeChanged` (Android), serta mengaktifkan `UIRequiresFullScreen` (iOS). | `AndroidManifest.xml`, `Info.plist`, `PengawasKeamananAndroid.kt` |
| **Keamanan Jaringan &amp; TLS Pinning** | Memblokir VPN aktif, HTTP/system proxy, Custom Private DNS / DNS eksternal publik, melarang lalu lintas HTTP cleartext lewat `network_security_config.xml`, serta menyediakan verifikator pin sertifikat SHA-256 X509. | `PengawasKeamananAndroid.kt`, `network_security_config.xml`, `klien_jaringan_terpin.dart` |
| **Deteksi Aksesibilitas &amp; Periferal Eksternal** | Memeriksa layanan aksesibilitas pihak ketiga (`AccessibilityManager`), layar HDMI/Miracast eksternal (`DisplayManager` / `UIScreen.screens`), dan keyboard/mouse Bluetooth atau OTG (`InputManager` / `GCKeyboard` / `GCMouse`). | `PengawasKeamananAndroid.kt`, `MainActivity.kt`, `PengawasKeamananIos.swift` |
| **AI Proctoring Kamera Depan** | Mengambil cuplikan kamera depan secara berkala dan menghitung jumlah wajah secara lokal di perangkat memakai `google_mlkit_face_detection` (tanpa biaya API cloud). | `layanan_proctoring_kamera.dart`, `ruang_ujian_layar.dart` |
| **Anti Copy-Paste &amp; Watermark Dinamis** | Menonaktifkan seleksi teks (`SelectionContainer.disabled`), menghapus clipboard secara berkala (`ClipboardManager` / `UIPasteboard`), dan menampilkan overlay bergerak `WatermarkDinamis` berisi identitas siswa dan kode ujian. | `watermark_dinamis.dart`, `ruang_ujian_layar.dart` |
| **Pengacakan Soal, Penilaian, Remedial &amp; Peringkat** | Mengacak urutan soal dan opsi A-E secara deterministik per siswa (`PengacakDeterministik`), menghitung skor instan, menyusun peringkat kelas/jenjang, mendukung koreksi remedial oleh Guru, dan mengekspor CSV nilai. | `pengacak_deterministik.dart`, `penghitung_nilai.dart`, `pengawasan_dan_nilai_guru.dart`, `hasil_dan_peringkat_siswa.dart` |

---

## Galeri Tangkapan Layar Aplikasi

Galeri v1.1.0 menampilkan widget aplikasi pada ukuran 390 Ã— 844 dengan data contoh lokal. Pemeriksaan pada galeri menggunakan lingkungan uji desktop. Untuk membuat ulang gambar, jalankan `flutter test tool/galeri.dart`.

| Portal ujian | Masuk akun sekolah | Pilih akun demo |
| :---: | :---: | :---: |
| <img src="docs/screenshots/00_portal.png" width="240" alt="Portal dengan akses akun sekolah dan demo" /> | <img src="docs/screenshots/01_layar_masuk.png" width="240" alt="Formulir akun sekolah" /> | <img src="docs/screenshots/01b_akun_demo.png" width="240" alt="Pemilih akun demo" /> |

| Jadwal siswa | Pemeriksaan perangkat |
| :---: | :---: |
| <img src="docs/screenshots/02_beranda_siswa.png" width="240" alt="Jadwal dan ujian berikutnya" /> | <img src="docs/screenshots/03_prasyarat_keamanan.png" width="240" alt="Hasil pemeriksaan perangkat" /> |

| Ruang ujian | Nilai siswa | Dasbor guru |
| :---: | :---: | :---: |
| <img src="docs/screenshots/04_ruang_ujian_watermark.png" alt="Soal ujian dengan watermark identitas" width="240" /> | <img src="docs/screenshots/05_hasil_peringkat_siswa.png" alt="Rapor dan Peringkat Siswa" width="240" /> | <img src="docs/screenshots/06_dasbor_guru_nilai.png" alt="Ruang Kerja Guru JagaUjian" width="240" /> |

| Pusat Kendali Admin Sekolah | Mode Gelap &amp; Lapor Bug ke Developer |
| :---: | :---: |
| <img src="docs/screenshots/07_dasbor_admin.png" alt="Pusat Kendali Admin Sekolah" width="240" /> | <img src="docs/screenshots/08_setelan_gelap_bug.png" alt="Setelan Mode Gelap dan Lapor Bug" width="240" /> |

---

## Mencoba aplikasi

Pilih **Jelajahi demo** di portal. Demo menggunakan basis data lokal yang sama dengan login manual. Gunakan data contoh selama evaluasi dan nonaktifkan akun contoh sebelum memakai data sekolah. Kode sekolah bawaan adalah `SMAN1-NUSANTARA` dan **PIN Pengawas Bawaan**: `202699`:

| Peran | Nama Akun Demo | Email | Kata Sandi |
| :--- | :--- | :--- | :--- |
| **Admin Sekolah** | Budi Santoso, S.Kom (Demo) | `admin@jagaujian.sch.id` | `Admin123!` |
| **Guru Pengampu** | Siti Aminah, S.Pd (Demo) | `guru@jagaujian.sch.id` | `Guru123!` |
| **Siswa SMA 1** | Raka Pratama (Demo SMA) | `sma01@jagaujian.sch.id` | `Siswa123!` |
| **Siswa SMA 2** | Kirana Dewi (Demo SMA) | `sma02@jagaujian.sch.id` | `Siswa123!` |
| **Siswa SMP** | Nadia Putri (Demo SMP) | `smp01@jagaujian.sch.id` | `Siswa123!` |
| **Siswa SD** | Dimas Mahendra (Demo SD) | `sd01@jagaujian.sch.id` | `Siswa123!` |

---

## Menjalankan, Menguji, dan Merakit Rilis

### Prasyarat Lingkungan

- Flutter 3.47.1 (Dart 3.13.1) dan Android SDK (`compileSdk 36`, `minSdk 24`, `targetSdk 35`)
- Untuk iPhone, target minimum iOS 15.0. Build memerlukan macOS, Xcode, dan model ML Kit. [Panduan build dan distribusi](docs/RILIS.md)

### Perintah Pengembangan &amp; Verifikasi

```bash
# Unduh dependensi Flutter
flutter pub get

# Analisis statis kode Dart
flutter analyze

# Jalankan seluruh unit test, repositori SQLite, dan widget test (360px & 900px)
flutter test

# Bangun APK rilis Android siap distribusi
flutter build apk --release
```

APK uji Android tersedia langsung pada halaman [GitHub Releases](https://github.com/hairift/Aplikasi_Ujian_Sekolah/releases) (`app-release.apk`).

---

## Pelaporan Bug &amp; Lisensi

- **Pelaporan Bug Resmi**: Tersedia langsung dari menu **Lapor Bug** / **Setelan** di dalam aplikasi yang menyiapkan log diagnostik perangkat menuju `hairift@gmail.com`.
- **Lisensi**: Hak Cipta (c) 2026 **hairift** (`hairift@gmail.com`). Seluruh kode sumber dan aset dirilis di bawah [Lisensi Gratis Pakai untuk Sekolah](LICENSE). Sekolah SD/SMP/SMA resmi bebas memasang dan memakai aplikasi secara penuh tanpa biaya langganan, sementara komersialisasi ulang oleh pihak ketiga dilarang tanpa izin tertulis pemilik hak cipta.
