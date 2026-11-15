# DESIGN.md - Arah Desain JagaUjian

## Design Read
Membaca proyek ini sebagai: Aplikasi mobile dan tablet ujian sekolah terpadu (SD, SMP, SMA) untuk peran Admin, Guru, dan Siswa, dengan bahasa visual **Editorial Sekolah Modern** (lembar ujian resmi yang rapi, nyaman dibaca dalam durasi panjang, dan tegas saat pengawasan keamanan), dial **ENERGY 2 / RHYTHM 2 / MOTION 1**.

## Dial Liveliness
- **ENERGY 2 (Seimbang & Tegas)**: Judul editorial jelas, kartu berbatas tegas, tombol primer solid dengan kontras tinggi.
- **RHYTHM 2 (Konsisten dengan Variasi Fungsional)**: Kartu fokus utama di bagian atas berbeda tata letak dengan daftar jadwal atau baris soal, tanpa repetisi kisi kartu seragam.
- **MOTION 1 (Tenang & Bertujuan)**: Transisi layar singkat (180-220 ms), umpan balik tekan tombol taktil, dan perpindahan watermark keamanan secara perlahan tanpa animasi loop berkedip atau memantul. Menghormati pengaturan aksesibilitas pengurangan gerak sistem.

## Palet Warna (Terverifikasi WCAG AA >= 4.5:1)
Dibatasi 3 warna inti + 1 aksen (+ netral dan semantik).

### Mode Terang (Default)
- `latarUtama`: `#FAF8F4` (Kertas ujian hangat, mengurangi silau saat membaca soal lama)
- `permukaanKartu`: `#FFFFFF` (Batas `1px` `#D9D4C7`, komponen interaktif `#6E685C` -> rasio 5.53:1)
- `permukaanSekunder`: `#F1EDE4`
- `warnaUtama` (Inti 1 - Biru Dongker Tinta): `#13293D` (rasio 14.02:1 di `#FAF8F4`, teks `#FFFFFF` 14.87:1)
- `warnaSekunder` (Inti 2 - Hijau Zamrud Akademik): `#1B6B52` (rasio 6.05:1 di `#FAF8F4`, teks `#FFFFFF` 6.42:1)
- `teksSekunder` (Inti 3 - Abu Batu Tulis): `#4E5863` (rasio 6.83:1 di `#FAF8F4`)
- `warnaAksen` (Aksen 1 - Emas Hangat): `#E8A838` (digunakan khusus untuk penanda fokus soal aktif, indikator pengawas, dan peringkat pertama; teks `#13293D` di atasnya 7.14:1)
- `warnaBahaya`: `#A92626` (rasio 6.62:1 di `#FAF8F4`, teks `#FFFFFF` 7.02:1)
- `warnaPeringatan`: `#9A5B00` (rasio 5.12:1 di `#FAF8F4`)

### Mode Gelap (Toggle Penuh)
- `latarUtamaGelap`: `#0F1720`
- `permukaanKartuGelap`: `#18232F` (batas interaktif `#8393A4`)
- `permukaanSekunderGelap`: `#131C26`
- `teksUtamaGelap`: `#F4F1EA` (rasio 16.00:1 di `#0F1720`)
- `teksSekunderGelap`: `#BAC4CE` (rasio 8.99:1 di `#18232F`)
- `warnaUtamaGelap`: `#6CB4EE` (teks `#0F1720` di atasnya 8.08:1)
- `warnaSekunderGelap`: `#4AC29A` (teks `#0F1720` di atasnya 8.14:1)
- `warnaAksenGelap`: `#F2BD5C` (teks `#0F1720` di atasnya 10.49:1)
- `warnaBahayaGelap`: `#F27979` (rasio 5.90:1 di `#18232F`)

## Tipografi
- **Tampilan & UI Utama**: `Plus Jakarta Sans` (dirancang di Indonesia oleh Tokotype, proporsi terbuka, sangat nyaman untuk kalimat soal panjang dan label Bahasa Indonesia).
- **Judul Editorial & Sertifikat Hasil**: `Source Serif 4` (memberi wibawa institusi pendidikan pada layar masuk dan lembar rapor hasil).
- **Timer & Kode Keamanan**: `JetBrains Mono` dengan `tabular-nums` khusus untuk hitung mundur ujian, token pengawas, dan log audit keamanan agar angka tidak bergeser tiap detik.

## Bentuk, Elevasi & Identitas Visual
- **Motif Identitas**: Garis aturan tipis editorial (`1px`) dan perisai geometris berujung pena **JagaUjian**.
- **Variasi Radius (R-11)**: Kartu `12 px`, tombol & kolom isian `10 px`, chip nomor soal & lencana status `6 px`. Tidak menggunakan bentuk pil di seluruh elemen.
- **Elevasi (R-12)**: Permukaan utama duduk datar di atas bidang kertas dengan batas `1px` presisi; bayangan halus hanya diterapkan pada bilah aksi bawah dan panel peringatan pengawas.
- **Tanpa AI Slop**: Tidak ada gradien biru-ungu, tidak ada blur glassmorphism berlebihan, tidak ada efek cahaya glow dekoratif, tidak ada emoji di teks antarmuka, dan seluruh angka/identitas bersifat nyata dari basis data atau diberi label `[AKUN DEMO UJI COBA]`.

## Catatan Keputusan Desain (R-31)
- **Warna**: Kertas hangat `#FAF8F4` dan tinta dongker `#13293D` dipilih untuk meniru kertas soal cetak yang ramah mata saat ujian berdurasi 60 sampai 120 menit.
- **Tata Letak**: Layar beranda tiap peran mengutamakan satu keputusan utama (Siswa: mulai/lanjut ujian aktif; Guru: kelola ujian dan pantau pelanggaran; Admin: kebijakan keamanan dan pengguna) sebelum informasi sekunder.
- **Tipografi**: `Plus Jakarta Sans` memaksimalkan keterbacaan pilihan ganda A sampai E di layar ponsel sempit tanpa membuat huruf tampak sesak.
- **Spasi & Target Sentuh**: Seluruh tombol dan chip nomor soal memiliki target sentuh minimum `48 x 48 dp` (di atas batas `44 px` R-03) dengan jarak antar target minimal `8 dp`.
- **Ikon**: Menggunakan ikon Material Rounded yang dipasangkan dengan label teks Bahasa Indonesia agar siswa SD hingga SMA langsung paham tanpa menebak.
