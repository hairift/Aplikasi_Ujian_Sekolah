<div align="center">
  <img src="assets/images/logo_jagaujian.png" alt="Logo JagaUjian" width="112" />
  <h1>JagaUjian</h1>
  <p><strong>Aplikasi Ujian Sekolah Terpadu Multi-Peran (Admin, Guru, Siswa SD/SMP/SMA) dengan Proteksi Anti-Curang Tingkat Perangkat</strong></p>
  <p>
    Gratis pakai untuk sekolah • Offline-First SQLite • Android &amp; iOS Flutter • Pelaporan Bug ke <code>hairift@gmail.com</code>
  </p>
</div>

---

## Ringkasan Produk

**JagaUjian** menyatukan kebutuhan **Admin Sekolah**, **Guru Pengampu**, dan **Siswa (jenjang SD, SMP, hingga SMA)** di dalam satu aplikasi Flutter tunggal tanpa biaya langganan cloud bulanan. Seluruh bank soal, pengacakan deterministik, penilaian otomatis, peringkat jenjang, log insiden pengawasan, dan foto kamera proctoring disimpan terstruktur di SQLite lokal (`BasisDataLokal`).

Dokumentasi teknis dan operasional lengkap tersedia pada berkas berikut:

- [Rancangan Arsitektur Sistem &amp; Skema Basis Data](docs/ARSITEKTUR.md)
- [Dokumentasi Teknis Keamanan Android &amp; iOS](docs/KEAMANAN.md)
- [Panduan Pengguna &amp; Skenario Uji Demo](docs/PANDUAN_PENGGUNA.md)
- [Spesifikasi Desain Editorial &amp; Token Warna WCAG AA](DESIGN.md)
- [Lisensi Gratis Pakai Sekolah (Milik Sendiri)](LICENSE)

---

## Arsitektur Terpadu Multi-Peran

```mermaid
flowchart TB
    UI["Antarmuka Multi-Peran (LayarMasuk, Siswa, Guru, Admin, Setelan)"]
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
| **Blokir Screenshot &amp; Screen Recording** | Memasang `WindowManager.LayoutParams.FLAG_SECURE` di Android selama ruang ujian aktif dan `pelindungLayar` buram berbasis `UIScreen.isCaptured` di iOS. | `MainActivity.kt`, `AppDelegate.swift`, `PengawasKeamananIos.swift` |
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

Seluruh gambar di bawah ini diambil langsung dari aplikasi yang berjalan di emulator Android (`app-release.apk`) serta render widget ruang ujian:

| Layar Masuk &amp; Akun Demo | Beranda Siswa SMA | Pemeriksaan Sensor Pra-Ujian |
| :---: | :---: | :---: |
| <img src="docs/screenshots/01_layar_masuk.png" alt="Layar Masuk JagaUjian" width="240" /> | <img src="docs/screenshots/02_beranda_siswa.png" alt="Beranda Siswa JagaUjian" width="240" /> | <img src="docs/screenshots/03_prasyarat_keamanan.png" alt="Prasyarat Keamanan Pra-Ujian" width="240" /> |

| Ruang Ujian &amp; Watermark Dinamis | Rapor Akademik &amp; Peringkat | Ruang Kerja Guru Pengampu |
| :---: | :---: | :---: |
| <img src="docs/screenshots/04_ruang_ujian_watermark.png" alt="Ruang Ujian Terkunci dengan Watermark" width="240" /> | <img src="docs/screenshots/05_hasil_peringkat_siswa.png" alt="Rapor dan Peringkat Siswa" width="240" /> | <img src="docs/screenshots/06_dasbor_guru_nilai.png" alt="Ruang Kerja Guru JagaUjian" width="240" /> |

| Pusat Kendali Admin Sekolah | Mode Gelap &amp; Lapor Bug ke Developer | Daftar Akun Demo Sekali Ketuk |
| :---: | :---: | :---: |
| <img src="docs/screenshots/07_dasbor_admin.png" alt="Pusat Kendali Admin Sekolah" width="240" /> | <img src="docs/screenshots/08_setelan_gelap_bug.png" alt="Setelan Mode Gelap dan Lapor Bug" width="240" /> | <img src="docs/screenshots/01b_akun_demo.png" alt="Daftar Akun Demo Uji Coba" width="240" /> |

---

## `[AKUN DEMO UJI COBA]`

Aplikasi dilengkapi panel sekali ketuk pada layar masuk serta kredensial berikut dengan **Kode Sekolah**: `SMAN1-NUSANTARA` dan **PIN Pengawas Bawaan**: `202699`:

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

- Flutter SDK (Dart `>= 3.8`) dan Android SDK (`compileSdk 36`, `minSdk 24`, `targetSdk 35`)
- Untuk target iOS: macOS dengan Xcode terbaru (`ios/Runner/Info.plist`, `AppDelegate.swift`, `PengawasKeamananIos.swift` siap dibangun di Xcode)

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

APK rilis Android tersedia langsung pada halaman [GitHub Releases](https://github.com/hairift/Aplikasi_Ujian_Sekolah/releases) (`app-release.apk`).

---

## Pelaporan Bug &amp; Lisensi

- **Pelaporan Bug Resmi**: Tersedia langsung dari menu **Lapor Bug** / **Setelan** di dalam aplikasi yang menyiapkan log diagnostik perangkat menuju `hairift@gmail.com`.
- **Lisensi**: Hak Cipta (c) 2026 **hairift** (`hairift@gmail.com`). Seluruh kode sumber dan aset dirilis di bawah [Lisensi Gratis Pakai untuk Sekolah](LICENSE). Sekolah SD/SMP/SMA resmi bebas memasang dan memakai aplikasi secara penuh tanpa biaya langganan, sementara komersialisasi ulang oleh pihak ketiga dilarang tanpa izin tertulis pemilik hak cipta.
