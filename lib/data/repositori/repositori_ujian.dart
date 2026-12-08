import 'package:jagaujian/domain/entitas/pengguna.dart';
import 'package:jagaujian/domain/entitas/soal.dart';
import 'package:jagaujian/domain/entitas/ujian.dart';
import 'package:jagaujian/inti/layanan/basis_data_lokal.dart';

class RepositoriUjian {
  RepositoriUjian({required this._basisData});

  final BasisDataLokal _basisData;

  Future<List<Ujian>> ambilSemuaUjian({JenjangSekolah? filterJenjang, String? kelasSiswa, bool hanyaAktif = false}) async {
    final db = await _basisData.dapatkanBasisData();
    final klausa = <String>[];
    final argumen = <Object?>[];

    if (filterJenjang != null) {
      klausa.add('u.jenjang = ?');
      argumen.add(filterJenjang.kode);
    }
    if (kelasSiswa != null) {
      klausa.add("LOWER(TRIM(u.kelas_target)) IN (?, 'semua', '')");
      argumen.add(kelasSiswa.trim().toLowerCase());
    }
    if (hanyaAktif) {
      klausa.add('u.status = ?');
      argumen.add(StatusUjian.aktif.kode);
    }

    final whereSql = klausa.isEmpty ? '' : 'WHERE ${klausa.join(' AND ')}';
    final baris = await db.rawQuery('''
      SELECT u.*, COUNT(s.id) AS jumlah_soal
      FROM ujian u
      LEFT JOIN soal s ON s.id_ujian = u.id
      $whereSql
      GROUP BY u.id
      ORDER BY u.dibuat_pada DESC
    ''', argumen);

    return baris.map(Ujian.dariMap).toList();
  }

  Future<void> simpanUjian(Ujian ujian) async {
    final db = await _basisData.dapatkanBasisData();
    await db.insert('ujian', ujian.keMap());
  }

  Future<void> perbaruiUjian(Ujian ujian) async {
    final db = await _basisData.dapatkanBasisData();
    await db.update('ujian', ujian.keMap(), where: 'id = ?', whereArgs: [ujian.id]);
  }

  Future<void> hapusUjian(String idUjian) async {
    final db = await _basisData.dapatkanBasisData();
    await db.transaction((txn) async {
      await txn.delete('soal', where: 'id_ujian = ?', whereArgs: [idUjian]);
      await txn.delete('ujian', where: 'id = ?', whereArgs: [idUjian]);
    });
  }

  Future<List<Soal>> ambilSoalUjian(String idUjian) async {
    final db = await _basisData.dapatkanBasisData();
    final baris = await db.query(
      'soal',
      where: 'id_ujian = ?',
      whereArgs: [idUjian],
      orderBy: 'urutan ASC',
    );
    return baris.map(Soal.dariMap).toList();
  }

  Future<void> simpanSoal(Soal soal) async {
    final db = await _basisData.dapatkanBasisData();
    await db.insert('soal', soal.keMap());
  }

  Future<void> perbaruiSoal(Soal soal) async {
    final db = await _basisData.dapatkanBasisData();
    await db.update('soal', soal.keMap(), where: 'id = ?', whereArgs: [soal.id]);
  }

  Future<void> hapusSoal(String idSoal) async {
    final db = await _basisData.dapatkanBasisData();
    await db.delete('soal', where: 'id = ?', whereArgs: [idSoal]);
  }
}
