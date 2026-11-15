import 'package:jagaujian/domain/entitas/log_keamanan.dart';
import 'package:jagaujian/domain/entitas/pengaturan_keamanan.dart';
import 'package:jagaujian/inti/layanan/basis_data_lokal.dart';
import 'package:jagaujian/inti/layanan/layanan_umpan_balik.dart';
import 'package:sqflite/sqflite.dart';

class RepositoriKeamanan {
  RepositoriKeamanan({required this._basisData});

  final BasisDataLokal _basisData;

  Future<KebijakanKeamananGlobal> ambilKebijakanGlobal() async {
    final db = await _basisData.dapatkanBasisData();
    final baris = await db.query('kebijakan_keamanan', where: 'id = 1', limit: 1);
    return KebijakanKeamananGlobal.dariMap(baris.first);
  }

  Future<void> simpanKebijakanGlobal(KebijakanKeamananGlobal kebijakan) async {
    final db = await _basisData.dapatkanBasisData();
    await db.insert(
      'kebijakan_keamanan',
      kebijakan.keMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> catatPelanggaran(LogPelanggaran log) async {
    final db = await _basisData.dapatkanBasisData();
    await db.insert('log_pelanggaran', log.keMap());
  }

  Future<List<LogPelanggaran>> ambilSemuaLogPelanggaran() async {
    final db = await _basisData.dapatkanBasisData();
    final baris = await db.query('log_pelanggaran', orderBy: 'waktu DESC');
    return baris.map(LogPelanggaran.dariMap).toList();
  }

  Future<void> tandaiLogDitinjau(String idLog) async {
    final db = await _basisData.dapatkanBasisData();
    await db.update(
      'log_pelanggaran',
      {'sudah_ditinjau': 1},
      where: 'id = ?',
      whereArgs: [idLog],
    );
  }

  Future<void> simpanBuktiFoto(BuktiFotoProctoring bukti) async {
    final db = await _basisData.dapatkanBasisData();
    await db.insert('bukti_foto', bukti.keMap());
  }

  Future<List<BuktiFotoProctoring>> ambilSemuaBuktiFoto() async {
    final db = await _basisData.dapatkanBasisData();
    final baris = await db.query('bukti_foto', orderBy: 'waktu DESC');
    return baris.map(BuktiFotoProctoring.dariMap).toList();
  }

  Future<void> simpanLaporanUmpanBalik(LaporanUmpanBalik laporan) async {
    final db = await _basisData.dapatkanBasisData();
    await db.insert('laporan_umpan_balik', laporan.keMap());
  }
}
