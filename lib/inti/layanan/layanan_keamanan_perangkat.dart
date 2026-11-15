import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:jagaujian/domain/entitas/status_perangkat.dart';

/// Mengelola komunikasi dengan lapisan keamanan native Android dan iOS
/// serta meneruskan peristiwa pelanggaran fokus, overlay, keluar aplikasi, dan periferal.
class LayananKeamananPerangkat {
  static const MethodChannel _kanalMetode = MethodChannel('id.jagaujian.app/keamanan');
  static const EventChannel _kanalPeristiwa = EventChannel('id.jagaujian.app/peristiwa_keamanan');

  final StreamController<PeristiwaKeamanan> _pengendaliSimulasi =
      StreamController<PeristiwaKeamanan>.broadcast();

  Stream<PeristiwaKeamanan>? _aliranGabungan;

  bool get isPerangkatMobile => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  Future<StatusKeamananPerangkat> periksaKeamananPerangkat() async {
    if (!isPerangkatMobile) {
      return StatusKeamananPerangkat.bawaanAman(
        platform: kIsWeb ? 'web' : Platform.operatingSystem,
      );
    }
    try {
      final hasil = await _kanalMetode.invokeMethod<Map<Object?, Object?>>(
        'periksaKeamananPerangkat',
      );
      if (hasil == null) {
        return StatusKeamananPerangkat.bawaanAman(platform: Platform.operatingSystem);
      }
      return StatusKeamananPerangkat.dariMap(hasil);
    } on MissingPluginException {
      return StatusKeamananPerangkat.bawaanAman(platform: Platform.operatingSystem);
    } catch (_) {
      return StatusKeamananPerangkat.bawaanAman(platform: Platform.operatingSystem);
    }
  }

  Stream<PeristiwaKeamanan> pantauPeristiwaKeamanan() {
    if (_aliranGabungan != null) return _aliranGabungan!;

    final pengendali = StreamController<PeristiwaKeamanan>.broadcast();
    StreamSubscription<dynamic>? subNative;

    if (isPerangkatMobile) {
      subNative = _kanalPeristiwa.receiveBroadcastStream().listen(
        (event) {
          if (event is Map) {
            pengendali.add(PeristiwaKeamanan.dariMap(event));
          }
        },
        onError: (_) {},
      );
    }

    final subSimulasi = _pengendaliSimulasi.stream.listen(pengendali.add);
    pengendali.onCancel = () {
      subNative?.cancel();
      subSimulasi.cancel();
    };

    _aliranGabungan = pengendali.stream;
    return _aliranGabungan!;
  }

  Future<bool> mulaiModeUjian({
    bool aktifkanLockTask = true,
    bool wajibFokusPenuh = true,
  }) async {
    if (!isPerangkatMobile) return true;
    try {
      final hasil = await _kanalMetode.invokeMethod<bool>('mulaiModeUjian', {
        'aktifkanLockTask': aktifkanLockTask,
        'wajibFokusPenuh': wajibFokusPenuh,
      });
      return hasil ?? true;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> akhiriModeUjian() async {
    if (!isPerangkatMobile) return;
    try {
      await _kanalMetode.invokeMethod<void>('akhiriModeUjian');
    } catch (_) {}
  }

  Future<bool> aktifkanLockTask() async {
    if (!isPerangkatMobile) return false;
    try {
      return await _kanalMetode.invokeMethod<bool>('aktifkanLockTask') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> nonaktifkanLockTask() async {
    if (!isPerangkatMobile) return;
    try {
      await _kanalMetode.invokeMethod<void>('nonaktifkanLockTask');
    } catch (_) {}
  }

  Future<void> bunyikanAlarmDarurat({
    required String pesanSuara,
    bool ulangiSirene = true,
  }) async {
    if (!isPerangkatMobile) return;
    try {
      await _kanalMetode.invokeMethod<void>('bunyikanAlarmDarurat', {
        'pesanSuara': pesanSuara,
        'ulangiSirene': ulangiSirene,
      });
    } catch (_) {}
  }

  Future<void> ucapkanPeringatan(String pesan) async {
    if (!isPerangkatMobile) return;
    try {
      await _kanalMetode.invokeMethod<void>('ucapkanPeringatan', {'pesan': pesan});
    } catch (_) {}
  }

  Future<void> hentikanAlarmDarurat() async {
    if (!isPerangkatMobile) return;
    try {
      await _kanalMetode.invokeMethod<void>('hentikanAlarmDarurat');
    } catch (_) {}
  }

  Future<void> bersihkanClipboard() async {
    try {
      await Clipboard.setData(const ClipboardData(text: ''));
      if (isPerangkatMobile) {
        await _kanalMetode.invokeMethod<void>('bersihkanClipboard');
      }
    } catch (_) {}
  }

  void picuSimulasiPelanggaran({
    required String jenis,
    required String pesan,
  }) {
    _pengendaliSimulasi.add(
      PeristiwaKeamanan(
        jenis: jenis,
        pesan: pesan,
        waktuMilidetik: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }
}
