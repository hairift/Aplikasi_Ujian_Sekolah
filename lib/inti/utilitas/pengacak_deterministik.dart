import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:jagaujian/domain/entitas/soal.dart';

/// Mengacak urutan soal dan opsi jawaban secara deterministik per kombinasi siswa dan ujian
/// agar siswa yang duduk berdekatan mendapat urutan berbeda tetapi konsisten bila sesi dibuka ulang.
class PengacakDeterministik {
  PengacakDeterministik._();

  static const List<String> labelAbjad = <String>['A', 'B', 'C', 'D', 'E'];

  static int buatBenih(String teksBenih) {
    final digest = sha256.convert(utf8.encode(teksBenih)).bytes;
    var hasil = 0;
    for (var i = 0; i < 4; i++) {
      hasil = (hasil << 8) | digest[i];
    }
    return hasil & 0x7FFFFFFF;
  }

  static List<Soal> siapkanPaketSoalSiswa({
    required List<Soal> daftarSoalAsli,
    required String idSiswa,
    required String idUjian,
    required bool acakSoal,
    required bool acakOpsi,
  }) {
    final salinan = List<Soal>.from(daftarSoalAsli);
    if (acakSoal && salinan.length > 1) {
      final acak = Random(buatBenih('$idSiswa::$idUjian::soal'));
      salinan.shuffle(acak);
    }

    return salinan.map((soal) {
      if (soal.jenis != JenisSoal.pilihanGanda || soal.daftarOpsi.isEmpty) {
        return soal;
      }
      final opsiSalinan = List<OpsiJawaban>.from(soal.daftarOpsi);
      if (acakOpsi && opsiSalinan.length > 1) {
        final acakOpsiUrut = Random(buatBenih('$idSiswa::$idUjian::${soal.id}::opsi'));
        opsiSalinan.shuffle(acakOpsiUrut);
      }

      final berlabel = <OpsiJawaban>[];
      for (var indeks = 0; indeks < opsiSalinan.length; indeks++) {
        final huruf = indeks < labelAbjad.length ? labelAbjad[indeks] : '${indeks + 1}';
        berlabel.add(opsiSalinan[indeks].denganLabel(huruf));
      }
      return soal.denganOpsiTeracak(berlabel);
    }).toList();
  }
}
