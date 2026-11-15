import 'package:flutter/material.dart';
import 'package:jagaujian/data/repositori/repositori_hasil.dart';
import 'package:jagaujian/data/repositori/repositori_keamanan.dart';
import 'package:jagaujian/data/repositori/repositori_otentikasi.dart';
import 'package:jagaujian/data/repositori/repositori_ujian.dart';
import 'package:jagaujian/domain/entitas/pengguna.dart';
import 'package:jagaujian/inti/layanan/basis_data_lokal.dart';
import 'package:jagaujian/inti/layanan/layanan_audio_ujian.dart';
import 'package:jagaujian/inti/layanan/layanan_keamanan_perangkat.dart';
import 'package:jagaujian/inti/layanan/layanan_proctoring_kamera.dart';
import 'package:jagaujian/inti/layanan/layanan_umpan_balik.dart';

/// Menyimpan dependensi inti aplikasi, sesi pengguna aktif, dan preferensi tema terang/gelap.
class WadahKetergantungan extends ChangeNotifier {
  WadahKetergantungan({BasisDataLokal? basisData})
      : basisData = basisData ?? BasisDataLokal() {
    repoOtentikasi = RepositoriOtentikasi(basisData: this.basisData);
    repoUjian = RepositoriUjian(basisData: this.basisData);
    repoHasil = RepositoriHasil(basisData: this.basisData);
    repoKeamanan = RepositoriKeamanan(basisData: this.basisData);
    layananKeamanan = LayananKeamananPerangkat();
    layananAudio = LayananAudioUjian(keamananPerangkat: layananKeamanan);
    layananKamera = LayananProctoringKamera();
    layananUmpanBalik = LayananUmpanBalik();
  }

  final BasisDataLokal basisData;
  late final RepositoriOtentikasi repoOtentikasi;
  late final RepositoriUjian repoUjian;
  late final RepositoriHasil repoHasil;
  late final RepositoriKeamanan repoKeamanan;
  late final LayananKeamananPerangkat layananKeamanan;
  late final LayananAudioUjian layananAudio;
  late final LayananProctoringKamera layananKamera;
  late final LayananUmpanBalik layananUmpanBalik;

  Pengguna? _penggunaAktif;
  Pengguna? get penggunaAktif => _penggunaAktif;

  ThemeMode _modeTema = ThemeMode.light;
  ThemeMode get modeTema => _modeTema;
  bool get isModeGelap => _modeTema == ThemeMode.dark;

  void aturPenggunaAktif(Pengguna? pengguna) {
    _penggunaAktif = pengguna;
    notifyListeners();
  }

  void keluarSesi() {
    _penggunaAktif = null;
    notifyListeners();
  }

  void gantiModeTema(bool gelap) {
    _modeTema = gelap ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  @override
  void dispose() {
    layananAudio.dispose();
    layananKamera.lepaskan();
    super.dispose();
  }
}

class PenyediaWadah extends InheritedNotifier<WadahKetergantungan> {
  const PenyediaWadah({
    super.key,
    required WadahKetergantungan wadah,
    required super.child,
  }) : super(notifier: wadah);

  static WadahKetergantungan dari(BuildContext context) {
    final penyedia = context.dependOnInheritedWidgetOfExactType<PenyediaWadah>();
    assert(penyedia != null, 'PenyediaWadah tidak ditemukan di pohon widget.');
    return penyedia!.notifier!;
  }
}
