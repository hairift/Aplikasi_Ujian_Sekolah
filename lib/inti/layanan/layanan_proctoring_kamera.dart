import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class HasilJepretProctoring {
  const HasilJepretProctoring({
    required this.berhasil,
    required this.jalurBerkas,
    required this.jumlahWajah,
    required this.keterangan,
  });

  final bool berhasil;
  final String jalurBerkas;
  final int jumlahWajah;
  final String keterangan;

  bool get adaAnomaliWajah => berhasil && jumlahWajah != 1;
}

/// Mengambil foto wajah berkala melalui kamera depan dan menghitung jumlah wajah
/// secara lokal di perangkat (tanpa mengunggah gambar ke server berbayar).
class LayananProctoringKamera {
  CameraController? _pengendaliKamera;
  FaceDetector? _pendeteksiWajah;
  bool _sedangSiap = false;
  String _pesanStatus = 'Kamera pengawas belum diinisialisasi.';

  CameraController? get pengendaliKamera => _pengendaliKamera;
  bool get sedangSiap => _sedangSiap;
  String get pesanStatus => _pesanStatus;

  Future<bool> periksaDanSiapkanKamera() async {
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) {
      _sedangSiap = false;
      _pesanStatus = 'Proctoring kamera langsung aktif pada perangkat Android dan iOS.';
      return false;
    }

    try {
      final izin = await Permission.camera.request();
      if (!izin.isGranted) {
        _sedangSiap = false;
        _pesanStatus = 'Izin kamera belum diberikan. Mohon izinkan akses kamera di pengaturan.';
        return false;
      }

      final daftarKamera = await availableCameras();
      if (daftarKamera.isEmpty) {
        _sedangSiap = false;
        _pesanStatus = 'Perangkat tidak memiliki kamera yang tersedia.';
        return false;
      }

      final kameraDepan = daftarKamera.firstWhere(
        (k) => k.lensDirection == CameraLensDirection.front,
        orElse: () => daftarKamera.first,
      );

      await _pengendaliKamera?.dispose();
      _pengendaliKamera = CameraController(
        kameraDepan,
        ResolutionPreset.low,
        enableAudio: false,
      );
      await _pengendaliKamera!.initialize();

      _pendeteksiWajah ??= FaceDetector(
        options: FaceDetectorOptions(
          performanceMode: FaceDetectorMode.fast,
          enableClassification: false,
          enableLandmarks: false,
        ),
      );

      _sedangSiap = true;
      _pesanStatus = 'Kamera depan proctoring siap mengawasi.';
      return true;
    } catch (err) {
      _sedangSiap = false;
      _pesanStatus = 'Kamera proctoring tidak dapat dijalankan ($err).';
      return false;
    }
  }

  Future<HasilJepretProctoring> ambilDanAnalisisWajah({
    required String idUjian,
    required String idSiswa,
  }) async {
    if (!_sedangSiap || _pengendaliKamera == null || !_pengendaliKamera!.value.isInitialized) {
      return const HasilJepretProctoring(
        berhasil: false,
        jalurBerkas: '',
        jumlahWajah: -1,
        keterangan: 'Kamera proctoring tidak aktif pada sesi ini.',
      );
    }

    try {
      final berkasSementara = await _pengendaliKamera!.takePicture();
      final direktoriDokumen = await getApplicationDocumentsDirectory();
      final folderProctoring = Directory(p.join(direktoriDokumen.path, 'proctoring_bukti'));
      if (!await folderProctoring.exists()) {
        await folderProctoring.create(recursive: true);
      }

      final namaBerkas = '${idUjian}_${idSiswa}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final tujuan = p.join(folderProctoring.path, namaBerkas);
      await File(berkasSementara.path).copy(tujuan);

      final gambarInput = InputImage.fromFilePath(tujuan);
      final daftarWajah = await _pendeteksiWajah?.processImage(gambarInput) ?? <Face>[];
      final jumlah = daftarWajah.length;

      final String keterangan;
      if (jumlah == 0) {
        keterangan = 'Wajah peserta tidak terlihat di depan kamera.';
      } else if (jumlah == 1) {
        keterangan = 'Terverifikasi 1 wajah peserta sesuai aturan.';
      } else {
        keterangan = 'Terdeteksi $jumlah wajah di depan layar (potensi pendampingan tidak sah).';
      }

      return HasilJepretProctoring(
        berhasil: true,
        jalurBerkas: tujuan,
        jumlahWajah: jumlah,
        keterangan: keterangan,
      );
    } catch (err) {
      return HasilJepretProctoring(
        berhasil: false,
        jalurBerkas: '',
        jumlahWajah: -1,
        keterangan: 'Gagal mengambil foto proctoring: $err',
      );
    }
  }

  Future<void> lepaskan() async {
    _sedangSiap = false;
    final kamera = _pengendaliKamera;
    final detektor = _pendeteksiWajah;
    _pengendaliKamera = null;
    _pendeteksiWajah = null;
    await kamera?.dispose();
    await detektor?.close();
  }
}
