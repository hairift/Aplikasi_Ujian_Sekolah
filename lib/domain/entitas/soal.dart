import 'dart:convert';

enum JenisSoal {
  pilihanGanda('pilihan_ganda', 'Pilihan Ganda'),
  esai('esai', 'Uraian Singkat');

  const JenisSoal(this.kode, this.label);

  final String kode;
  final String label;

  static JenisSoal dariKode(String kode) {
    return JenisSoal.values.firstWhere(
      (item) => item.kode == kode,
      orElse: () => JenisSoal.pilihanGanda,
    );
  }
}

class OpsiJawaban {
  const OpsiJawaban({
    required this.idAsli,
    required this.teks,
    this.labelTampil = '',
  });

  final String idAsli;
  final String teks;
  final String labelTampil;

  OpsiJawaban denganLabel(String labelBaru) {
    return OpsiJawaban(idAsli: idAsli, teks: teks, labelTampil: labelBaru);
  }

  Map<String, Object?> keJson() => {'id': idAsli, 'teks': teks};

  factory OpsiJawaban.dariJson(Map<String, Object?> json) {
    return OpsiJawaban(
      idAsli: json['id']! as String,
      teks: json['teks']! as String,
    );
  }
}

class Soal {
  const Soal({
    required this.id,
    required this.idUjian,
    required this.urutan,
    required this.jenis,
    required this.pertanyaan,
    required this.daftarOpsi,
    required this.kunciBenarId,
    required this.bobotNilai,
    this.pembahasanSingkat = '',
  });

  final String id;
  final String idUjian;
  final int urutan;
  final JenisSoal jenis;
  final String pertanyaan;
  final List<OpsiJawaban> daftarOpsi;
  final String kunciBenarId;
  final int bobotNilai;
  final String pembahasanSingkat;

  Soal denganOpsiTeracak(List<OpsiJawaban> opsiTeracak) {
    return Soal(
      id: id,
      idUjian: idUjian,
      urutan: urutan,
      jenis: jenis,
      pertanyaan: pertanyaan,
      daftarOpsi: opsiTeracak,
      kunciBenarId: kunciBenarId,
      bobotNilai: bobotNilai,
      pembahasanSingkat: pembahasanSingkat,
    );
  }

  Map<String, Object?> keMap() {
    return {
      'id': id,
      'id_ujian': idUjian,
      'urutan': urutan,
      'jenis': jenis.kode,
      'pertanyaan': pertanyaan,
      'opsi_json': jsonEncode(daftarOpsi.map((o) => o.keJson()).toList()),
      'kunci_benar_id': kunciBenarId,
      'bobot_nilai': bobotNilai,
      'pembahasan_singkat': pembahasanSingkat,
    };
  }

  factory Soal.dariMap(Map<String, Object?> map) {
    final mentah = jsonDecode((map['opsi_json'] as String?) ?? '[]') as List<dynamic>;
    final daftarOpsi = mentah
        .map((e) => OpsiJawaban.dariJson(Map<String, Object?>.from(e as Map)))
        .toList();

    return Soal(
      id: map['id']! as String,
      idUjian: map['id_ujian']! as String,
      urutan: map['urutan']! as int,
      jenis: JenisSoal.dariKode(map['jenis']! as String),
      pertanyaan: map['pertanyaan']! as String,
      daftarOpsi: daftarOpsi,
      kunciBenarId: (map['kunci_benar_id'] as String?) ?? '',
      bobotNilai: (map['bobot_nilai'] as int?) ?? 10,
      pembahasanSingkat: (map['pembahasan_singkat'] as String?) ?? '',
    );
  }
}
