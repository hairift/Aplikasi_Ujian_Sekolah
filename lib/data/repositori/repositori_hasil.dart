import 'package:jagaujian/domain/entitas/hasil_ujian.dart';
import 'package:jagaujian/domain/entitas/pengguna.dart';
import 'package:jagaujian/inti/layanan/basis_data_lokal.dart';
import 'package:jagaujian/inti/utilitas/penghitung_nilai.dart';

class RepositoriHasil {
  RepositoriHasil({required this._basisData});

  final BasisDataLokal _basisData;

  Future<void> simpanHasil(HasilUjian hasil) async {
    final db = await _basisData.dapatkanBasisData();
    await db.insert('hasil_ujian', hasil.keMap());
  }

  Future<void> perbaruiNilaiGuru({
    required String idHasil,
    required double nilaiBaru,
    required bool isRemedial,
    required String catatanGuru,
  }) async {
    final db = await _basisData.dapatkanBasisData();
    await db.update(
      'hasil_ujian',
      {
        'nilai_akhir': nilaiBaru,
        'is_remedial': isRemedial ? 1 : 0,
        'catatan_guru': catatanGuru,
        'nilai_sudah_diedit': 1,
      },
      where: 'id = ?',
      whereArgs: [idHasil],
    );
  }

  Future<List<HasilUjian>> ambilHasilSiswa(String idSiswa) async {
    final db = await _basisData.dapatkanBasisData();
    final baris = await db.query(
      'hasil_ujian',
      where: 'id_siswa = ?',
      whereArgs: [idSiswa],
      orderBy: 'selesai_pada DESC',
    );
    return baris.map(HasilUjian.dariMap).toList();
  }

  Future<List<HasilUjian>> ambilSemuaHasil({JenjangSekolah? filterJenjang}) async {
    final db = await _basisData.dapatkanBasisData();
    final baris = await db.query(
      'hasil_ujian',
      where: filterJenjang == null ? null : 'jenjang = ?',
      whereArgs: filterJenjang == null ? null : [filterJenjang.kode],
      orderBy: 'selesai_pada DESC',
    );
    return baris.map(HasilUjian.dariMap).toList();
  }

  Future<List<PeringkatSiswa>> ambilPeringkat({JenjangSekolah? filterJenjang}) async {
    final semua = await ambilSemuaHasil(filterJenjang: filterJenjang);
    return PenghitungNilai.susunPeringkat(
      semuaHasil: semua,
      filterJenjang: filterJenjang,
    );
  }

  Future<double> hitungRataRataSiswa(String idSiswa) async {
    final hasil = await ambilHasilSiswa(idSiswa);
    if (hasil.isEmpty) return 0;
    final total = hasil.fold<double>(0, (a, b) => a + b.nilaiAkhir);
    return double.parse((total / hasil.length).toStringAsFixed(1));
  }

  String buatCsvRekapNilai(List<HasilUjian> daftarHasil) {
    final baris = <String>[
      'ID Hasil,Judul Ujian,Mata Pelajaran,Jenjang,Kelas,Nama Siswa,Nilai Otomatis,Nilai Akhir,Benar,Total Soal,Pelanggaran,Remedial,Catatan Guru,Waktu Selesai',
    ];
    for (final h in daftarHasil) {
      String amanCsv(String teks) => '"${teks.replaceAll('"', '""')}"';
      baris.add([
        amanCsv(h.id),
        amanCsv(h.judulUjian),
        amanCsv(h.mataPelajaran),
        amanCsv(h.jenjang.label),
        amanCsv(h.kelasSiswa),
        amanCsv(h.namaSiswa),
        h.nilaiOtomatis.toStringAsFixed(1),
        h.nilaiAkhir.toStringAsFixed(1),
        '${h.jumlahBenar}',
        '${h.totalSoal}',
        '${h.jumlahPelanggaran}',
        h.isRemedial ? 'Ya' : 'Tidak',
        amanCsv(h.catatanGuru),
        amanCsv(h.selesaiPadaIso),
      ].join(','));
    }
    return baris.join('\n');
  }
}
