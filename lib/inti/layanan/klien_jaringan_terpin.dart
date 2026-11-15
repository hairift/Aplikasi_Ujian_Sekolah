import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

class HasilVerifikasiPinTls {
  const HasilVerifikasiPinTls({
    required this.berhasil,
    required this.pesan,
    this.sidikJariSha256Base64 = '',
    this.subjekSertifikat = '',
  });

  final bool berhasil;
  final String pesan;
  final String sidikJariSha256Base64;
  final String subjekSertifikat;
}

/// Klien jaringan dengan SSL/TLS Certificate Pinning berbasis SHA-256 X509
/// untuk mencegah penyadapan lalu lintas soal melalui proxy MitM (Charles/Wireshark).
class KlienJaringanTerpin {
  KlienJaringanTerpin({required this.daftarPinSha256Base64});

  final List<String> daftarPinSha256Base64;

  static String hitungSidikJariSertifikat(X509Certificate sertifikat) {
    final digest = sha256.convert(sertifikat.der);
    return base64Encode(digest.bytes);
  }

  static bool verifikasiSertifikat({
    required X509Certificate sertifikat,
    required List<String> daftarPinDiizinkan,
  }) {
    if (daftarPinDiizinkan.isEmpty) return false;
    final sidikJari = hitungSidikJariSertifikat(sertifikat);
    return daftarPinDiizinkan.any((pin) => pin.trim() == sidikJari);
  }

  HttpClient buatHttpClientTerpin({
    required void Function(X509Certificate cert, String sidikJari, bool cocok) padaSertifikatDiterima,
  }) {
    // SecurityContext kosong memaksa setiap koneksi TLS melalui badCertificateCallback agar pin SHA-256 diperiksa ketat.
    final konteksKeamanan = SecurityContext(withTrustedRoots: false);
    final klien = HttpClient(context: konteksKeamanan);
    klien.connectionTimeout = const Duration(seconds: 8);

    klien.badCertificateCallback = (X509Certificate sertifikat, String host, int port) {
      final sidikJari = hitungSidikJariSertifikat(sertifikat);
      final cocok = verifikasiSertifikat(
        sertifikat: sertifikat,
        daftarPinDiizinkan: daftarPinSha256Base64,
      );
      padaSertifikatDiterima(sertifikat, sidikJari, cocok);
      return cocok;
    };
    return klien;
  }

  Future<HasilVerifikasiPinTls> ujiKoneksiTerpin(Uri alamatHttps) async {
    if (alamatHttps.scheme != 'https') {
      return const HasilVerifikasiPinTls(
        berhasil: false,
        pesan: 'Koneksi HTTP biasa ditolak. Wajib menggunakan protokol HTTPS terenkripsi.',
      );
    }

    String sidikJariTerakhir = '';
    String subjekTerakhir = '';
    bool pinCocok = false;

    final klien = buatHttpClientTerpin(
      padaSertifikatDiterima: (cert, sidikJari, cocok) {
        sidikJariTerakhir = sidikJari;
        subjekTerakhir = cert.subject;
        pinCocok = cocok;
      },
    );

    try {
      final permintaan = await klien.headUrl(alamatHttps);
      final tanggapan = await permintaan.close();
      await tanggapan.drain<void>();
      return HasilVerifikasiPinTls(
        berhasil: pinCocok,
        pesan: pinCocok
            ? 'Sertifikat server cocok dengan pin SHA-256 sekolah. Koneksi aman dari penyadapan MitM.'
            : 'Sertifikat server tidak cocok dengan pin yang diizinkan.',
        sidikJariSha256Base64: sidikJariTerakhir,
        subjekSertifikat: subjekTerakhir,
      );
    } on HandshakeException catch (err) {
      return HasilVerifikasiPinTls(
        berhasil: false,
        pesan: sidikJariTerakhir.isNotEmpty
            ? 'Koneksi diblokir oleh Certificate Pinning: sidik jari server ($sidikJariTerakhir) tidak terdaftar.'
            : 'Jabat tangan TLS ditolak: ${err.message}',
        sidikJariSha256Base64: sidikJariTerakhir,
        subjekSertifikat: subjekTerakhir,
      );
    } catch (err) {
      return HasilVerifikasiPinTls(
        berhasil: false,
        pesan: 'Gagal menghubungi server ($err). Pastikan perangkat tidak sedang offline atau memakai proxy.',
        sidikJariSha256Base64: sidikJariTerakhir,
        subjekSertifikat: subjekTerakhir,
      );
    } finally {
      klien.close(force: true);
    }
  }
}
