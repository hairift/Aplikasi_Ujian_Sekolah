/// Konstanta konfigurasi aplikasi JagaUjian dan kontak pengembang resmi.
class KonstantaAplikasi {
  KonstantaAplikasi._();

  static const String namaAplikasi = 'JagaUjian';
  static const String sloganSingkat = 'Ujian Sekolah Terpadu SD, SMP, dan SMA';
  static const String versiAplikasi = '1.1.0';
  static const String emailUmpanBalik = 'hairift@gmail.com';
  static const String pemilikLisensi = 'hairift';
  static const String kodeSekolahBawaan = 'SMAN1-NUSANTARA';
  static const String pinPengawasBawaan = '202699';

  // Pin SHA-256 sertifikat TLS contoh untuk verifikasi pinning server sekolah lokal/HTTPS.
  static const List<String> pinSertifikatBawaan = <String>[
    '47DEQpj8HBSa+/TImW+5JCeuQeRkm5NMpJWZG3hSuFU=',
  ];
}
