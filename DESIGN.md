# Desain JagaUjian

JagaUjian memakai Apple Human Interface Guidelines sebagai acuan. Portal mengarahkan siswa, guru dan admin ke tugas yang mereka perlukan. Lembar jawaban dan pensil pada halaman awal mengambil bentuk dari lembar optik ujian sekolah. [Designing for iOS](https://developer.apple.com/design/human-interface-guidelines/designing-for-ios)

## Rencana dan kriteria penerimaan

| Tahap | Perubahan | Cara memeriksa |
| --- | --- | --- |
| Akses | Portal, formulir sekolah dan pemilih demo memiliki tujuan terpisah | Dari portal, buka keduanya, kembali, masukkan data yang salah lalu masuk dengan akun yang valid |
| Jadwal | Tampilkan satu ujian berikutnya, ujian lainnya dan rapor | Cocokkan judul, durasi, jumlah soal dan hasil dengan SQLite |
| Pengawasan | Dahulukan kendala perangkat sebelum tombol mulai | Uji kegagalan kanal native, kamera wajib, interupsi, PIN dan ujian kedua |
| Layar kecil | Formulir dapat digulir saat papan ketik muncul. Tombol utama memiliki tinggi minimal 48 piksel logis | Periksa ponsel sempit, teks besar, tema gelap dan tablet |
| Rilis | Versi aplikasi, About, dokumentasi dan galeri mengacu pada build yang sama | Jalankan analisis, tes Flutter dan build. Verifikasi aset GitHub Release serta status distribusi iPhone |

## Bahasa visual

- Gunakan Source Serif 4 pada judul halaman dan Plus Jakarta Sans untuk formulir, soal, dan navigasi. Timer memakai JetBrains Mono agar posisi angka tetap stabil.
- Latar terang memakai `#F4F6F3`, teks utama `#172D29`, dan aksi primer `#165A49`. Mode gelap memakai latar `#111B19` dan aksen `#8DD9BA`.
- Pada ponsel, letakkan aksi masuk tepat di bawah pengantar. Pada tablet, portal menyediakan dua kolom dan ruang kerja memakai navigasi samping. Kelompokkan pilihan demo berdasarkan peran.
- Di ruang ujian, pertahankan waktu, navigasi soal dan jawaban sebagai pusat perhatian. Sertakan teks dan ikon pada masalah pemeriksaan agar alasan pemblokiran dapat dipahami tanpa membedakan warna.

## Prompt untuk iterasi berikutnya

> Kembangkan JagaUjian, aplikasi Flutter berbahasa Indonesia untuk ujian SD, SMP, dan SMA pada Android dan iPhone. Ikuti Apple Human Interface Guidelines dan komponen proyek. Pertahankan halaman portal, login sekolah, serta demo terpisah. Prioritaskan jadwal dan satu tindakan utama siswa, lalu sesuaikan ruang kerja guru dan admin dengan pekerjaan masing-masing. Gunakan data SQLite aktual. Periksa alur kosong, memuat, galat, kembali, keluar sesi, tema gelap, teks besar dan papan ketik. Saat mengubah UI ujian, uji ulang pemeriksaan perangkat, kamera wajib, watermark, waktu, penguncian dan PIN pengawas. Bedakan kemampuan iOS dan Android pada antarmuka dan dokumentasi. Selesaikan perbaikan yang ditemukan, jalankan tes dan analisis, perbarui screenshot dari widget atau perangkat yang berjalan, About, dan catatan rilis. Nyatakan perangkat yang diuji dan status penandatanganan setiap paket.
