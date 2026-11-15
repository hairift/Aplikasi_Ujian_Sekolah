class LogPelanggaran {
  const LogPelanggaran({
    required this.id,
    required this.idUjian,
    required this.judulUjian,
    required this.idSiswa,
    required this.namaSiswa,
    required this.jenisPelanggaran,
    required this.deskripsi,
    required this.waktuIso,
    required this.tingkat,
    this.sudahDitinjau = false,
  });

  final String id;
  final String idUjian;
  final String judulUjian;
  final String idSiswa;
  final String namaSiswa;
  final String jenisPelanggaran;
  final String deskripsi;
  final String waktuIso;
  final String tingkat;
  final bool sudahDitinjau;

  Map<String, Object?> keMap() {
    return {
      'id': id,
      'id_ujian': idUjian,
      'judul_ujian': judulUjian,
      'id_siswa': idSiswa,
      'nama_siswa': namaSiswa,
      'jenis_pelanggaran': jenisPelanggaran,
      'deskripsi': deskripsi,
      'waktu': waktuIso,
      'tingkat': tingkat,
      'sudah_ditinjau': sudahDitinjau ? 1 : 0,
    };
  }

  factory LogPelanggaran.dariMap(Map<String, Object?> map) {
    return LogPelanggaran(
      id: map['id']! as String,
      idUjian: map['id_ujian']! as String,
      judulUjian: map['judul_ujian']! as String,
      idSiswa: map['id_siswa']! as String,
      namaSiswa: map['nama_siswa']! as String,
      jenisPelanggaran: map['jenis_pelanggaran']! as String,
      deskripsi: map['deskripsi']! as String,
      waktuIso: map['waktu']! as String,
      tingkat: map['tingkat']! as String,
      sudahDitinjau: (map['sudah_ditinjau'] as int? ?? 0) == 1,
    );
  }
}

class BuktiFotoProctoring {
  const BuktiFotoProctoring({
    required this.id,
    required this.idUjian,
    required this.idSiswa,
    required this.namaSiswa,
    required this.jalurBerkas,
    required this.jumlahWajahTerdeteksi,
    required this.statusKeterangan,
    required this.waktuIso,
  });

  final String id;
  final String idUjian;
  final String idSiswa;
  final String namaSiswa;
  final String jalurBerkas;
  final int jumlahWajahTerdeteksi;
  final String statusKeterangan;
  final String waktuIso;

  Map<String, Object?> keMap() {
    return {
      'id': id,
      'id_ujian': idUjian,
      'id_siswa': idSiswa,
      'nama_siswa': namaSiswa,
      'jalur_berkas': jalurBerkas,
      'jumlah_wajah': jumlahWajahTerdeteksi,
      'status_keterangan': statusKeterangan,
      'waktu': waktuIso,
    };
  }

  factory BuktiFotoProctoring.dariMap(Map<String, Object?> map) {
    return BuktiFotoProctoring(
      id: map['id']! as String,
      idUjian: map['id_ujian']! as String,
      idSiswa: map['id_siswa']! as String,
      namaSiswa: map['nama_siswa']! as String,
      jalurBerkas: map['jalur_berkas']! as String,
      jumlahWajahTerdeteksi: map['jumlah_wajah']! as int,
      statusKeterangan: map['status_keterangan']! as String,
      waktuIso: map['waktu']! as String,
    );
  }
}
