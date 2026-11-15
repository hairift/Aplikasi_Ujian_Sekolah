import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:jagaujian/inti/layanan/layanan_keamanan_perangkat.dart';

/// Mengelola dua jalur audio: umpan balik antarmuka yang lembut (dapat dimatikan pengguna)
/// serta alarm darurat anti-mute pada STREAM_ALARM saat terjadi kecurangan ujian.
class LayananAudioUjian extends ChangeNotifier {
  LayananAudioUjian({required this._keamananPerangkat});

  final LayananKeamananPerangkat _keamananPerangkat;
  AudioPlayer? _pemutarUi;
  AudioPlayer? _pemutarAlarmCadangan;
  bool _driverAudioTersedia = true;

  bool _suaraInteraktifAktif = true;
  bool get suaraInteraktifAktif => _suaraInteraktifAktif;

  bool _alarmSedangAktif = false;
  bool get alarmSedangAktif => _alarmSedangAktif;

  void aturSuaraInteraktif(bool aktif) {
    _suaraInteraktifAktif = aktif;
    notifyListeners();
  }

  Future<void> bunyikanKlikHalus() async {
    if (!_suaraInteraktifAktif) return;
    await _putarAsetAman(jalurAset: 'audio/klik_halus.wav', volume: 0.35);
  }

  Future<void> bunyikanPeringatanWaktu() async {
    await _putarAsetAman(jalurAset: 'audio/timer_kritis.wav', volume: 0.75);
    await _keamananPerangkat.ucapkanPeringatan(
      'Perhatian, sisa waktu pengerjaan ujian tinggal lima menit.',
    );
  }

  Future<void> bunyikanUjianSelesai() async {
    if (!_suaraInteraktifAktif) return;
    await _putarAsetAman(jalurAset: 'audio/ujian_selesai.wav', volume: 0.65);
  }

  Future<void> bunyikanAlarmPelanggaran({required String pesanSuara}) async {
    _alarmSedangAktif = true;
    notifyListeners();
    await _keamananPerangkat.bunyikanAlarmDarurat(
      pesanSuara: pesanSuara,
      ulangiSirene: true,
    );
    if (!_keamananPerangkat.isPerangkatMobile) {
      await _putarAsetAman(
        isAlarmCadangan: true,
        jalurAset: 'audio/alarm_darurat.wav',
        volume: 1.0,
        ulangi: true,
      );
    }
  }

  Future<void> hentikanAlarmPelanggaran() async {
    _alarmSedangAktif = false;
    notifyListeners();
    await _keamananPerangkat.hentikanAlarmDarurat();
    if (_driverAudioTersedia && _pemutarAlarmCadangan != null) {
      try {
        await _pemutarAlarmCadangan?.stop();
      } catch (_) {}
    }
  }

  Future<void> ujiSuaraAlarmSingkat() async {
    await _keamananPerangkat.bunyikanAlarmDarurat(
      pesanSuara: 'Uji suara pengawas JagaUjian. Alarm darurat berfungsi normal.',
      ulangiSirene: false,
    );
    if (!_keamananPerangkat.isPerangkatMobile) {
      await _putarAsetAman(
        isAlarmCadangan: true,
        jalurAset: 'audio/peringatan_fokus.wav',
        volume: 0.9,
      );
    }
  }

  Future<void> _putarAsetAman({
    required String jalurAset,
    bool isAlarmCadangan = false,
    double volume = 0.6,
    bool ulangi = false,
  }) async {
    if (!_driverAudioTersedia) return;
    try {
      final pemutar = isAlarmCadangan
          ? (_pemutarAlarmCadangan ??= AudioPlayer())
          : (_pemutarUi ??= AudioPlayer());
      await pemutar.stop();
      await pemutar.setReleaseMode(ulangi ? ReleaseMode.loop : ReleaseMode.stop);
      await pemutar.setVolume(volume);
      await pemutar.play(AssetSource(jalurAset));
    } on MissingPluginException {
      _driverAudioTersedia = false;
      if (isAlarmCadangan) {
        _pemutarAlarmCadangan = null;
      } else {
        _pemutarUi = null;
      }
    } catch (_) {
      // Abaikan kegagalan driver audio pada lingkungan headless atau widget test.
    }
  }

  @override
  void dispose() {
    _pemutarUi?.dispose();
    _pemutarAlarmCadangan?.dispose();
    super.dispose();
  }
}
