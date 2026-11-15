import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:jagaujian/domain/entitas/status_perangkat.dart';
import 'package:jagaujian/inti/konstanta/konstanta_aplikasi.dart';
import 'package:url_launcher/url_launcher.dart';

class LaporanUmpanBalik {
  const LaporanUmpanBalik({
    required this.id,
    required this.pengirimEmail,
    required this.kategori,
    required this.tingkat,
    required this.deskripsi,
    required this.diagnostik,
    required this.waktuIso,
  });

  final String id;
  final String pengirimEmail;
  final String kategori;
  final String tingkat;
  final String deskripsi;
  final String diagnostik;
  final String waktuIso;

  Map<String, Object?> keMap() {
    return {
      'id': id,
      'pengirim_email': pengirimEmail,
      'kategori': kategori,
      'tingkat': tingkat,
      'deskripsi': deskripsi,
      'diagnostik': diagnostik,
      'waktu': waktuIso,
    };
  }
}

/// Mengompilasi laporan bug beserta konteks diagnostik perangkat
/// dan mengirimkannya melalui aplikasi surat ke email resmi pengembang.
class LayananUmpanBalik {
  String susunRingkasanDiagnostik({
    required String namaPengguna,
    required String peranPengguna,
    StatusKeamananPerangkat? statusPerangkat,
  }) {
    final platform = kIsWeb ? 'web' : Platform.operatingSystem;
    final versiOs = kIsWeb ? 'browser' : Platform.operatingSystemVersion;
    final buffer = StringBuffer()
      ..writeln('Aplikasi: ${KonstantaAplikasi.namaAplikasi} v${KonstantaAplikasi.versiAplikasi}')
      ..writeln('Platform: $platform ($versiOs)')
      ..writeln('Pelapor: $namaPengguna ($peranPengguna)');

    if (statusPerangkat != null) {
      buffer
        ..writeln('Root/Jailbreak: ${statusPerangkat.isRooted}')
        ..writeln('VPN/Proxy: ${statusPerangkat.isVpnAktif || statusPerangkat.isProxyAktif}')
        ..writeln('Aksesibilitas Pihak Ketiga: ${statusPerangkat.layananAksesibilitasBerbahaya.length}')
        ..writeln('Layar Eksternal: ${statusPerangkat.layarEksternalTerdeteksi.length}');
    }
    return buffer.toString().trim();
  }

  Future<bool> bukaKirimEmailBug({
    required String kategori,
    required String tingkat,
    required String deskripsi,
    required String diagnostik,
  }) async {
    final subjek = '[Bug JagaUjian - $tingkat] $kategori';
    final isi = StringBuffer()
      ..writeln('Kategori: $kategori')
      ..writeln('Tingkat Dampak: $tingkat')
      ..writeln('')
      ..writeln('Deskripsi Masalah:')
      ..writeln(deskripsi)
      ..writeln('')
      ..writeln('--- Ringkasan Diagnostik Perangkat ---')
      ..writeln(diagnostik);

    final query = [
      'subject=${Uri.encodeComponent(subjek)}',
      'body=${Uri.encodeComponent(isi.toString())}',
    ].join('&');

    final uriEmail = Uri.parse('mailto:${KonstantaAplikasi.emailUmpanBalik}?$query');
    try {
      if (await canLaunchUrl(uriEmail)) {
        return await launchUrl(uriEmail, mode: LaunchMode.externalApplication);
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> salinKePapanKlip(String isi) async {
    await Clipboard.setData(ClipboardData(text: isi));
  }
}
