class KebijakanKeamananGlobal {
  const KebijakanKeamananGlobal({
    required this.namaSekolah,
    required this.kodeSekolah,
    required this.pinPengawasUtama,
    required this.wajibLockTask,
    required this.wajibBlokirVpnDanDns,
    required this.wajibCekAksesibilitas,
    required this.wajibDeteksiPeriferal,
    required this.intervalProctoringDetik,
    required this.batasPelanggaranMaks,
    required this.pinSertifikatTls,
    required this.modeUjiEmulatorDiizinkan,
  });

  final String namaSekolah;
  final String kodeSekolah;
  final String pinPengawasUtama;
  final bool wajibLockTask;
  final bool wajibBlokirVpnDanDns;
  final bool wajibCekAksesibilitas;
  final bool wajibDeteksiPeriferal;
  final int intervalProctoringDetik;
  final int batasPelanggaranMaks;
  final String pinSertifikatTls;
  final bool modeUjiEmulatorDiizinkan;

  KebijakanKeamananGlobal salinDengan({
    String? namaSekolah,
    String? kodeSekolah,
    String? pinPengawasUtama,
    bool? wajibLockTask,
    bool? wajibBlokirVpnDanDns,
    bool? wajibCekAksesibilitas,
    bool? wajibDeteksiPeriferal,
    int? intervalProctoringDetik,
    int? batasPelanggaranMaks,
    String? pinSertifikatTls,
    bool? modeUjiEmulatorDiizinkan,
  }) {
    return KebijakanKeamananGlobal(
      namaSekolah: namaSekolah ?? this.namaSekolah,
      kodeSekolah: kodeSekolah ?? this.kodeSekolah,
      pinPengawasUtama: pinPengawasUtama ?? this.pinPengawasUtama,
      wajibLockTask: wajibLockTask ?? this.wajibLockTask,
      wajibBlokirVpnDanDns: wajibBlokirVpnDanDns ?? this.wajibBlokirVpnDanDns,
      wajibCekAksesibilitas: wajibCekAksesibilitas ?? this.wajibCekAksesibilitas,
      wajibDeteksiPeriferal: wajibDeteksiPeriferal ?? this.wajibDeteksiPeriferal,
      intervalProctoringDetik: intervalProctoringDetik ?? this.intervalProctoringDetik,
      batasPelanggaranMaks: batasPelanggaranMaks ?? this.batasPelanggaranMaks,
      pinSertifikatTls: pinSertifikatTls ?? this.pinSertifikatTls,
      modeUjiEmulatorDiizinkan: modeUjiEmulatorDiizinkan ?? this.modeUjiEmulatorDiizinkan,
    );
  }

  Map<String, Object?> keMap() {
    return {
      'id': 1,
      'nama_sekolah': namaSekolah,
      'kode_sekolah': kodeSekolah,
      'pin_pengawas_utama': pinPengawasUtama,
      'wajib_lock_task': wajibLockTask ? 1 : 0,
      'wajib_blokir_vpn_dns': wajibBlokirVpnDanDns ? 1 : 0,
      'wajib_cek_aksesibilitas': wajibCekAksesibilitas ? 1 : 0,
      'wajib_deteksi_periferal': wajibDeteksiPeriferal ? 1 : 0,
      'interval_proctoring_detik': intervalProctoringDetik,
      'batas_pelanggaran_maks': batasPelanggaranMaks,
      'pin_sertifikat_tls': pinSertifikatTls,
      'mode_uji_emulator': modeUjiEmulatorDiizinkan ? 1 : 0,
    };
  }

  factory KebijakanKeamananGlobal.dariMap(Map<String, Object?> map) {
    return KebijakanKeamananGlobal(
      namaSekolah: map['nama_sekolah']! as String,
      kodeSekolah: map['kode_sekolah']! as String,
      pinPengawasUtama: map['pin_pengawas_utama']! as String,
      wajibLockTask: (map['wajib_lock_task'] as int? ?? 1) == 1,
      wajibBlokirVpnDanDns: (map['wajib_blokir_vpn_dns'] as int? ?? 1) == 1,
      wajibCekAksesibilitas: (map['wajib_cek_aksesibilitas'] as int? ?? 1) == 1,
      wajibDeteksiPeriferal: (map['wajib_deteksi_periferal'] as int? ?? 1) == 1,
      intervalProctoringDetik: map['interval_proctoring_detik'] as int? ?? 45,
      batasPelanggaranMaks: map['batas_pelanggaran_maks'] as int? ?? 3,
      pinSertifikatTls: (map['pin_sertifikat_tls'] as String?) ?? '',
      modeUjiEmulatorDiizinkan: (map['mode_uji_emulator'] as int? ?? 1) == 1,
    );
  }
}
