import 'package:jagaujian/domain/entitas/pengguna.dart';

class HasilUjian {
  const HasilUjian({
    required this.id,
    required this.idUjian,
    required this.judulUjian,
    required this.mataPelajaran,
    required this.idSiswa,
    required this.namaSiswa,
    required this.kelasSiswa,
    required this.jenjang,
    required this.nilaiOtomatis,
    required this.nilaiAkhir,
    required this.jumlahBenar,
    required this.totalSoal,
    required this.durasiDetikDipakai,
    required this.jumlahPelanggaran,
    required this.selesaiPadaIso,
    this.isRemedial = false,
    this.catatanGuru = '',
    this.jawabanEsaiRingkas = '',
    this.nilaiSudahDiedit = false,
  });

  final String id;
  final String idUjian;
  final String judulUjian;
  final String mataPelajaran;
  final String idSiswa;
  final String namaSiswa;
  final String kelasSiswa;
  final JenjangSekolah jenjang;
  final double nilaiOtomatis;
  final double nilaiAkhir;
  final int jumlahBenar;
  final int totalSoal;
  final int durasiDetikDipakai;
  final int jumlahPelanggaran;
  final String selesaiPadaIso;
  final bool isRemedial;
  final String catatanGuru;
  final String jawabanEsaiRingkas;
  final bool nilaiSudahDiedit;

  HasilUjian salinDengan({
    double? nilaiAkhir,
    bool? isRemedial,
    String? catatanGuru,
    bool? nilaiSudahDiedit,
  }) {
    return HasilUjian(
      id: id,
      idUjian: idUjian,
      judulUjian: judulUjian,
      mataPelajaran: mataPelajaran,
      idSiswa: idSiswa,
      namaSiswa: namaSiswa,
      kelasSiswa: kelasSiswa,
      jenjang: jenjang,
      nilaiOtomatis: nilaiOtomatis,
      nilaiAkhir: nilaiAkhir ?? this.nilaiAkhir,
      jumlahBenar: jumlahBenar,
      totalSoal: totalSoal,
      durasiDetikDipakai: durasiDetikDipakai,
      jumlahPelanggaran: jumlahPelanggaran,
      selesaiPadaIso: selesaiPadaIso,
      isRemedial: isRemedial ?? this.isRemedial,
      catatanGuru: catatanGuru ?? this.catatanGuru,
      jawabanEsaiRingkas: jawabanEsaiRingkas,
      nilaiSudahDiedit: nilaiSudahDiedit ?? this.nilaiSudahDiedit,
    );
  }

  Map<String, Object?> keMap() {
    return {
      'id': id,
      'id_ujian': idUjian,
      'judul_ujian': judulUjian,
      'mata_pelajaran': mataPelajaran,
      'id_siswa': idSiswa,
      'nama_siswa': namaSiswa,
      'kelas_siswa': kelasSiswa,
      'jenjang': jenjang.kode,
      'nilai_otomatis': nilaiOtomatis,
      'nilai_akhir': nilaiAkhir,
      'jumlah_benar': jumlahBenar,
      'total_soal': totalSoal,
      'durasi_detik_dipakai': durasiDetikDipakai,
      'jumlah_pelanggaran': jumlahPelanggaran,
      'selesai_pada': selesaiPadaIso,
      'is_remedial': isRemedial ? 1 : 0,
      'catatan_guru': catatanGuru,
      'jawaban_esai_ringkas': jawabanEsaiRingkas,
      'nilai_sudah_diedit': nilaiSudahDiedit ? 1 : 0,
    };
  }

  factory HasilUjian.dariMap(Map<String, Object?> map) {
    return HasilUjian(
      id: map['id']! as String,
      idUjian: map['id_ujian']! as String,
      judulUjian: map['judul_ujian']! as String,
      mataPelajaran: map['mata_pelajaran']! as String,
      idSiswa: map['id_siswa']! as String,
      namaSiswa: map['nama_siswa']! as String,
      kelasSiswa: map['kelas_siswa']! as String,
      jenjang: JenjangSekolah.dariKode(map['jenjang']! as String),
      nilaiOtomatis: (map['nilai_otomatis']! as num).toDouble(),
      nilaiAkhir: (map['nilai_akhir']! as num).toDouble(),
      jumlahBenar: map['jumlah_benar']! as int,
      totalSoal: map['total_soal']! as int,
      durasiDetikDipakai: map['durasi_detik_dipakai']! as int,
      jumlahPelanggaran: map['jumlah_pelanggaran']! as int,
      selesaiPadaIso: map['selesai_pada']! as String,
      isRemedial: (map['is_remedial'] as int? ?? 0) == 1,
      catatanGuru: (map['catatan_guru'] as String?) ?? '',
      jawabanEsaiRingkas: (map['jawaban_esai_ringkas'] as String?) ?? '',
      nilaiSudahDiedit: (map['nilai_sudah_diedit'] as int? ?? 0) == 1,
    );
  }
}

class PeringkatSiswa {
  const PeringkatSiswa({
    required this.peringkat,
    required this.idSiswa,
    required this.namaSiswa,
    required this.kelas,
    required this.jenjang,
    required this.rataRataNilai,
    required this.jumlahUjianSelesai,
    required this.totalPelanggaran,
  });

  final int peringkat;
  final String idSiswa;
  final String namaSiswa;
  final String kelas;
  final JenjangSekolah jenjang;
  final double rataRataNilai;
  final int jumlahUjianSelesai;
  final int totalPelanggaran;
}
