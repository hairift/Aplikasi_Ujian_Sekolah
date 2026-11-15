import 'package:jagaujian/domain/entitas/hasil_ujian.dart';
import 'package:jagaujian/domain/entitas/pengguna.dart';
import 'package:jagaujian/domain/entitas/soal.dart';

class RingkasanKoreksiUjian {
  const RingkasanKoreksiUjian({
    required this.nilaiSkalaSeratus,
    required this.jumlahBenar,
    required this.totalSoalDinilaiOtomatis,
    required this.totalBobotDiperoleh,
    required this.totalBobotMaksimal,
    required this.ringkasanEsai,
  });

  final double nilaiSkalaSeratus;
  final int jumlahBenar;
  final int totalSoalDinilaiOtomatis;
  final int totalBobotDiperoleh;
  final int totalBobotMaksimal;
  final String ringkasanEsai;
}

class PenghitungNilai {
  PenghitungNilai._();

  static RingkasanKoreksiUjian hitung({
    required List<Soal> daftarSoal,
    required Map<String, String> jawabanSiswa,
  }) {
    if (daftarSoal.isEmpty) {
      return const RingkasanKoreksiUjian(
        nilaiSkalaSeratus: 0,
        jumlahBenar: 0,
        totalSoalDinilaiOtomatis: 0,
        totalBobotDiperoleh: 0,
        totalBobotMaksimal: 0,
        ringkasanEsai: '',
      );
    }

    var bobotDiperoleh = 0;
    var bobotMaksimal = 0;
    var jumlahBenar = 0;
    var soalPg = 0;
    final catatanEsai = <String>[];

    for (var i = 0; i < daftarSoal.length; i++) {
      final soal = daftarSoal[i];
      bobotMaksimal += soal.bobotNilai;
      final jawaban = (jawabanSiswa[soal.id] ?? '').trim();

      if (soal.jenis == JenisSoal.pilihanGanda) {
        soalPg++;
        if (jawaban.isNotEmpty && jawaban == soal.kunciBenarId) {
          jumlahBenar++;
          bobotDiperoleh += soal.bobotNilai;
        }
      } else {
        final kataKunci = soal.kunciBenarId
            .split(',')
            .map((e) => e.trim().toLowerCase())
            .where((e) => e.isNotEmpty)
            .toList();
        final jawabanRendah = jawaban.toLowerCase();
        final cocok = kataKunci.isNotEmpty &&
            kataKunci.any((kunci) => jawabanRendah.contains(kunci));
        if (cocok) {
          jumlahBenar++;
          bobotDiperoleh += soal.bobotNilai;
        }
        if (jawaban.isNotEmpty) {
          catatanEsai.add('Soal ${i + 1}: $jawaban');
        }
      }
    }

    final skor = bobotMaksimal == 0
        ? 0.0
        : double.parse(((bobotDiperoleh / bobotMaksimal) * 100.0).toStringAsFixed(1));

    return RingkasanKoreksiUjian(
      nilaiSkalaSeratus: skor,
      jumlahBenar: jumlahBenar,
      totalSoalDinilaiOtomatis: soalPg,
      totalBobotDiperoleh: bobotDiperoleh,
      totalBobotMaksimal: bobotMaksimal,
      ringkasanEsai: catatanEsai.join(' | '),
    );
  }

  static List<PeringkatSiswa> susunPeringkat({
    required List<HasilUjian> semuaHasil,
    JenjangSekolah? filterJenjang,
  }) {
    final terfilter = filterJenjang == null
        ? semuaHasil
        : semuaHasil.where((h) => h.jenjang == filterJenjang).toList();

    final pengelompokan = <String, List<HasilUjian>>{};
    for (final hasil in terfilter) {
      pengelompokan.putIfAbsent(hasil.idSiswa, () => []).add(hasil);
    }

    final sementara = <PeringkatSiswa>[];
    for (final entri in pengelompokan.entries) {
      final daftar = entri.value;
      final totalNilai = daftar.fold<double>(0, (a, b) => a + b.nilaiAkhir);
      final rataRata = double.parse((totalNilai / daftar.length).toStringAsFixed(1));
      final pelanggaran = daftar.fold<int>(0, (a, b) => a + b.jumlahPelanggaran);
      final contoh = daftar.first;

      sementara.add(
        PeringkatSiswa(
          peringkat: 0,
          idSiswa: contoh.idSiswa,
          namaSiswa: contoh.namaSiswa,
          kelas: contoh.kelasSiswa,
          jenjang: contoh.jenjang,
          rataRataNilai: rataRata,
          jumlahUjianSelesai: daftar.length,
          totalPelanggaran: pelanggaran,
        ),
      );
    }

    sementara.sort((a, b) {
      final bandingNilai = b.rataRataNilai.compareTo(a.rataRataNilai);
      if (bandingNilai != 0) return bandingNilai;
      final bandingPelanggaran = a.totalPelanggaran.compareTo(b.totalPelanggaran);
      if (bandingPelanggaran != 0) return bandingPelanggaran;
      return a.namaSiswa.compareTo(b.namaSiswa);
    });

    return [
      for (var i = 0; i < sementara.length; i++)
        PeringkatSiswa(
          peringkat: i + 1,
          idSiswa: sementara[i].idSiswa,
          namaSiswa: sementara[i].namaSiswa,
          kelas: sementara[i].kelas,
          jenjang: sementara[i].jenjang,
          rataRataNilai: sementara[i].rataRataNilai,
          jumlahUjianSelesai: sementara[i].jumlahUjianSelesai,
          totalPelanggaran: sementara[i].totalPelanggaran,
        ),
    ];
  }

  static String tentukanPredikat(double nilai) {
    if (nilai >= 90) return 'Sangat Baik (A)';
    if (nilai >= 80) return 'Baik (B)';
    if (nilai >= 70) return 'Cukup (C)';
    return 'Perlu Bimbingan / Remedial';
  }
}
