import 'package:jagaujian/domain/entitas/pengguna.dart';

enum StatusUjian {
  draf('draf', 'Draf'),
  aktif('aktif', 'Aktif'),
  selesai('selesai', 'Selesai');

  const StatusUjian(this.kode, this.label);

  final String kode;
  final String label;

  static StatusUjian dariKode(String kode) {
    return StatusUjian.values.firstWhere(
      (item) => item.kode == kode,
      orElse: () => StatusUjian.aktif,
    );
  }
}

class Ujian {
  const Ujian({
    required this.id,
    required this.judul,
    required this.mataPelajaran,
    required this.jenjang,
    required this.kelasTarget,
    required this.durasiMenit,
    required this.idGuruPembuat,
    required this.namaGuruPembuat,
    required this.pinPengawas,
    required this.status,
    required this.acakSoal,
    required this.acakOpsi,
    required this.wajibKameraProctoring,
    required this.wajibModeKetat,
    required this.maksPelanggaran,
    required this.dibuatPadaIso,
    this.jumlahSoal = 0,
  });

  final String id;
  final String judul;
  final String mataPelajaran;
  final JenjangSekolah jenjang;
  final String kelasTarget;
  final int durasiMenit;
  final String idGuruPembuat;
  final String namaGuruPembuat;
  final String pinPengawas;
  final StatusUjian status;
  final bool acakSoal;
  final bool acakOpsi;
  final bool wajibKameraProctoring;
  final bool wajibModeKetat;
  final int maksPelanggaran;
  final String dibuatPadaIso;
  final int jumlahSoal;

  Ujian salinDengan({
    String? judul,
    String? mataPelajaran,
    JenjangSekolah? jenjang,
    String? kelasTarget,
    int? durasiMenit,
    String? pinPengawas,
    StatusUjian? status,
    bool? acakSoal,
    bool? acakOpsi,
    bool? wajibKameraProctoring,
    bool? wajibModeKetat,
    int? maksPelanggaran,
    int? jumlahSoal,
  }) {
    return Ujian(
      id: id,
      judul: judul ?? this.judul,
      mataPelajaran: mataPelajaran ?? this.mataPelajaran,
      jenjang: jenjang ?? this.jenjang,
      kelasTarget: kelasTarget ?? this.kelasTarget,
      durasiMenit: durasiMenit ?? this.durasiMenit,
      idGuruPembuat: idGuruPembuat,
      namaGuruPembuat: namaGuruPembuat,
      pinPengawas: pinPengawas ?? this.pinPengawas,
      status: status ?? this.status,
      acakSoal: acakSoal ?? this.acakSoal,
      acakOpsi: acakOpsi ?? this.acakOpsi,
      wajibKameraProctoring: wajibKameraProctoring ?? this.wajibKameraProctoring,
      wajibModeKetat: wajibModeKetat ?? this.wajibModeKetat,
      maksPelanggaran: maksPelanggaran ?? this.maksPelanggaran,
      dibuatPadaIso: dibuatPadaIso,
      jumlahSoal: jumlahSoal ?? this.jumlahSoal,
    );
  }

  Map<String, Object?> keMap() {
    return {
      'id': id,
      'judul': judul,
      'mata_pelajaran': mataPelajaran,
      'jenjang': jenjang.kode,
      'kelas_target': kelasTarget,
      'durasi_menit': durasiMenit,
      'id_guru_pembuat': idGuruPembuat,
      'nama_guru_pembuat': namaGuruPembuat,
      'pin_pengawas': pinPengawas,
      'status': status.kode,
      'acak_soal': acakSoal ? 1 : 0,
      'acak_opsi': acakOpsi ? 1 : 0,
      'wajib_kamera_proctoring': wajibKameraProctoring ? 1 : 0,
      'wajib_mode_ketat': wajibModeKetat ? 1 : 0,
      'maks_pelanggaran': maksPelanggaran,
      'dibuat_pada': dibuatPadaIso,
    };
  }

  factory Ujian.dariMap(Map<String, Object?> map) {
    return Ujian(
      id: map['id']! as String,
      judul: map['judul']! as String,
      mataPelajaran: map['mata_pelajaran']! as String,
      jenjang: JenjangSekolah.dariKode(map['jenjang']! as String),
      kelasTarget: map['kelas_target']! as String,
      durasiMenit: map['durasi_menit']! as int,
      idGuruPembuat: map['id_guru_pembuat']! as String,
      namaGuruPembuat: map['nama_guru_pembuat']! as String,
      pinPengawas: map['pin_pengawas']! as String,
      status: StatusUjian.dariKode(map['status']! as String),
      acakSoal: (map['acak_soal'] as int? ?? 1) == 1,
      acakOpsi: (map['acak_opsi'] as int? ?? 1) == 1,
      wajibKameraProctoring: (map['wajib_kamera_proctoring'] as int? ?? 1) == 1,
      wajibModeKetat: (map['wajib_mode_ketat'] as int? ?? 1) == 1,
      maksPelanggaran: map['maks_pelanggaran'] as int? ?? 3,
      dibuatPadaIso: map['dibuat_pada']! as String,
      jumlahSoal: (map['jumlah_soal'] as int?) ?? 0,
    );
  }
}
