# Panduan Penggunaan JagaUjian

Panduan singkat ini membantu Admin, Guru, dan Siswa mengoperasikan aplikasi **JagaUjian** termasuk akun demo pengujian.

## 1. Akun Demo Bawaan untuk Uji Coba

Semua akun menggunakan **Kode Sekolah**: `SMAN1-NUSANTARA` dan **PIN Pengawas Bawaan**: `202699`.

| Peran | Jenjang / Kelas | Email Masuk | Kata Sandi | Fungsi Uji |
| :--- | :--- | :--- | :--- | :--- |
| **Admin Sekolah** | Semua Jenjang | `admin@jagaujian.sch.id` | `Admin123!` | Pengelolaan akun, kebijakan keamanan global, lihat log dan PIN master |
| **Guru Pengampu** | Pengampu Mapel | `guru@jagaujian.sch.id` | `Guru123!` | Buat ujian, kelola bank soal, tinjau pelanggaran, edit nilai remedial, ekspor CSV |
| **Siswa SMA 1** | XI IPA 1 | `sma01@jagaujian.sch.id` | `Siswa123!` | Prasyarat keamanan, kerjakan ujian 5 opsi (A-E), lihat nilai & peringkat |
| **Siswa SMA 2** | XI IPA 1 | `sma02@jagaujian.sch.id` | `Siswa123!` | Pembanding pengacakan soal/opsi deterministik dan papan peringkat |
| **Siswa SMP** | VIII B | `smp01@jagaujian.sch.id` | `Siswa123!` | Uji soal dan penilaian tingkat SMP |
| **Siswa SD** | VI A | `sd01@jagaujian.sch.id` | `Siswa123!` | Uji tampilan soal lebih besar yang ramah pembaca SD |

Dari portal, pilih **Masuk akun sekolah** lalu isi kode sekolah, identitas, dan kata sandi. Untuk mencoba peran contoh, kembali ke portal dan pilih **Jelajahi demo**. Ketuk nama peserta atau petugas. Tombol keluar sesi mengembalikan Anda ke portal.

Demo memakai penyimpanan lokal yang sama. Untuk pemakaian sekolah, sediakan akun admin sekolah, nonaktifkan semua akun contoh, dan ganti PIN pengawas utama serta PIN setiap ujian.


## 2. Alur Cepat Menguji Fitur Anti-Curang

1. Masuk sebagai **Siswa SMA 1** (`sma01@jagaujian.sch.id`).
2. Pada tab **Beranda**, pilih salah satu ujian aktif dan ketuk **Periksa perangkat**.
3. Di layar **Prasyarat Keamanan**, periksa indikator root/jailbreak, VPN, DNS, overlay, aksesibilitas, layar eksternal, dan izin kamera.
   - Pada iPhone dengan kebijakan sematkan layar wajib, aktifkan Akses Terpandu melalui Pengaturan → Aksesibilitas. Mulai sesi Akses Terpandu saat JagaUjian terbuka, lalu pilih **Periksa Ulang Perangkat**. Jika kamera wajib, izinkan akses kamera.
   - Catatan penguji emulator: jika menguji di emulator Android, pastikan **Mode Uji Emulator Diizinkan** aktif di menu **Admin -> Keamanan**.
4. Ketuk **Mulai ujian** untuk masuk ke **Ruang Ujian**.
5. Di Ruang Ujian, amati:
   - Soal dan urutan huruf opsi teracak unik untuk setiap siswa.
   - Teks **Watermark Dinamis** (nama, NIS, kelas, ID ujian) bergerak berkala di latar depan tanpa menghalangi sentuhan.
   - Hitung mundur waktu berjalan dengan peringatan audio ketika sisa waktu mencapai 5 menit dan pengumpulan otomatis saat waktu habis.
   - Menekan tombol keluar/Home atau mensimulasikan kehilangan fokus akan membunyikan **alarm keras anti-mute**, memunculkan pengumuman suara, mencatat log pelanggaran ke SQLite, serta mengunci layar sampai PIN pengawas (`202699`) dimasukkan.

## 3. Mengelola Nilai Remedial dan Ekspor CSV

1. Masuk sebagai **Guru Pengampu** (`guru@jagaujian.sch.id`).
2. Buka tab **Nilai & Log**.
3. Pada daftar hasil siswa, ketuk **Edit Nilai / Remedial**, ubah angka nilai akhir, tandai status remedial, lalu simpan.
4. Perubahan nilai otomatis memperbarui rata-rata dan peringkat pada akun siswa terkait.
5. Ketuk **Salin CSV Rekap Nilai** untuk menyalin laporan siap olah ke spreadsheet.

## 4. Melaporkan Bug ke Pengembang

1. Buka tab **Setelan** (atau tombol **Bantuan dan pengaturan** di portal).
2. Pilih kategori masalah dan tingkat dampak, isi deskripsi, lalu ketuk **Kirim Laporan ke Email Pengembang**.
3. Aplikasi menyiapkan ringkasan diagnostik perangkat beserta tujuan surat ke `hairift@gmail.com`.
