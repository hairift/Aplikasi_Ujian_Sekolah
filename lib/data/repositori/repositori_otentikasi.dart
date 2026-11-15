import 'package:jagaujian/domain/entitas/pengguna.dart';
import 'package:jagaujian/inti/layanan/basis_data_lokal.dart';
import 'package:jagaujian/inti/utilitas/format_indonesia.dart';

class RepositoriOtentikasi {
  RepositoriOtentikasi({required this._basisData});

  final BasisDataLokal _basisData;

  Future<Pengguna?> masuk({
    required String identitas,
    required String kataSandi,
    required String kodeSekolah,
  }) async {
    final db = await _basisData.dapatkanBasisData();
    final kunci = identitas.trim().toLowerCase();
    final hash = FormatIndonesia.hashKataSandi(kataSandi);

    final baris = await db.query(
      'pengguna',
      where: '(LOWER(email) = ? OR LOWER(nomor_induk) = ?) AND LOWER(kode_sekolah) = ? AND aktif = 1',
      whereArgs: [kunci, kunci, kodeSekolah.trim().toLowerCase()],
      limit: 1,
    );

    if (baris.isEmpty) return null;
    final pengguna = Pengguna.dariMap(baris.first);
    if (pengguna.kataSandiHash != hash) return null;
    return pengguna;
  }

  Future<List<Pengguna>> ambilDaftarAkunDemo() async {
    final db = await _basisData.dapatkanBasisData();
    final baris = await db.query(
      'pengguna',
      where: 'is_akun_demo = 1 AND aktif = 1',
      orderBy: 'peran ASC, jenjang DESC, nama_lengkap ASC',
    );
    return baris.map(Pengguna.dariMap).toList();
  }

  Future<List<Pengguna>> ambilSemuaPengguna() async {
    final db = await _basisData.dapatkanBasisData();
    final baris = await db.query(
      'pengguna',
      orderBy: 'peran ASC, jenjang ASC, nama_lengkap ASC',
    );
    return baris.map(Pengguna.dariMap).toList();
  }

  Future<void> simpanPengguna(Pengguna pengguna) async {
    final db = await _basisData.dapatkanBasisData();
    await db.insert('pengguna', pengguna.keMap());
  }

  Future<void> perbaruiPengguna(Pengguna pengguna) async {
    final db = await _basisData.dapatkanBasisData();
    await db.update(
      'pengguna',
      pengguna.keMap(),
      where: 'id = ?',
      whereArgs: [pengguna.id],
    );
  }

  Future<void> hapusPengguna(String idPengguna) async {
    final db = await _basisData.dapatkanBasisData();
    await db.delete('pengguna', where: 'id = ?', whereArgs: [idPengguna]);
  }
}
