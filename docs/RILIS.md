# JagaUjian 1.1.0

Portal sekolah, formulir masuk, dan akun demo kini memiliki halaman masing-masing. Jadwal siswa mengikuti kelas tujuan dan mencakup ujian untuk semua kelas di jenjang yang sama. Beranda menampilkan satu ujian berikutnya dan tautan ke rapor. Hasil pemeriksaan perangkat menempatkan kendala di urutan teratas. Alur selesai ujian mengembalikan hasil ke beranda untuk membuka rapor.

Versi 1.1.0+2 memakai skema SQLite versi 1 yang sama dengan rilis sebelumnya. APK uji menggunakan konfigurasi penandatanganan debug dari proyek. Instalasi pembaruan Android memerlukan sertifikat yang sama dengan aplikasi yang sudah terpasang. Menghapus aplikasi juga menghapus data lokal.

## Android

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

## iPhone

Target minimum iOS 15.0. Pada macOS dengan Xcode dan Flutter 3.47.1, jalankan perintah berikut dari akar proyek. Skrip menyiapkan bundel pendeteksi wajah versi 9.0.3 dan memverifikasi SHA-256 sebelum Xcode menyalin model ke Runner.

```sh
flutter pub get
sh ios/siapkan_model.sh
flutter build ios --release --no-codesign
```

Untuk TestFlight atau App Store, pilih tim Apple Developer pemilik aplikasi di target Runner, pastikan bundle ID terdaftar, buat arsip bertanda tangan dengan `flutter build ipa --release`, lalu unggah melalui Xcode Organizer atau Transporter. Versi GitHub ini menyediakan distribusi uji Android dan sumber iPhone. [Status build iPhone](https://github.com/hairift/Aplikasi_Ujian_Sekolah/actions/workflows/ios.yml)

Sebelum distribusi ke siswa, uji pada iPhone fisik dengan kebijakan sekolah yang sebenarnya. Coba izin kamera ditolak dan diberikan, Akses Terpandu, screenshot, perekaman, berpindah aplikasi, alarm dan pembukaan kembali dengan PIN. Selesaikan ujian lalu mulai ujian kedua untuk memeriksa sensor, kamera dan nilai.

### Menjalankan paket simulator

Ekstrak `JagaUjian-simulator.zip` di Mac dengan Xcode. Jalankan simulator iPhone yang kompatibel, lalu seret `Runner.app` ke layar simulator. Paket ini memakai target iOS Simulator. Instalasi pada iPhone fisik memerlukan arsip perangkat yang ditandatangani oleh tim sekolah.

## Galeri

```sh
flutter test tool/galeri.dart
```

Perintah ini menulis ulang PNG di `docs/screenshots/` menggunakan widget aplikasi, font bawaan proyek, dan SQLite dalam memori. Tangkapan ruang ujian berasal dari renderer Flutter agar proteksi tangkapan layar perangkat tetap aktif.
