import 'dart:convert';
import 'package:crypto/crypto.dart';

class FormatIndonesia {
  FormatIndonesia._();

  static String hashKataSandi(String teksPolos) {
    return sha256.convert(utf8.encode('jagaujian_salt::$teksPolos')).toString();
  }

  static String formatTimerDetik(int sisaDetik) {
    final aman = sisaDetik < 0 ? 0 : sisaDetik;
    final jam = aman ~/ 3600;
    final menit = (aman % 3600) ~/ 60;
    final detik = aman % 60;
    String duaDigit(int n) => n.toString().padLeft(2, '0');
    if (jam > 0) {
      return '${duaDigit(jam)}:${duaDigit(menit)}:${duaDigit(detik)}';
    }
    return '${duaDigit(menit)}:${duaDigit(detik)}';
  }

  static String formatDurasiSingkat(int detik) {
    final menit = detik ~/ 60;
    final sisa = detik % 60;
    if (menit == 0) return '$sisa dtk';
    return '$menit mnt $sisa dtk';
  }

  static String formatTanggalWaktuIso(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    const namaBulan = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final lokal = dt.toLocal();
    final jam = lokal.hour.toString().padLeft(2, '0');
    final menit = lokal.minute.toString().padLeft(2, '0');
    return '${lokal.day} ${namaBulan[lokal.month - 1]} ${lokal.year}, $jam:$menit';
  }

  static String formatNilai(double nilai) {
    return nilai == nilai.roundToDouble()
        ? nilai.toInt().toString()
        : nilai.toStringAsFixed(1);
  }
}
