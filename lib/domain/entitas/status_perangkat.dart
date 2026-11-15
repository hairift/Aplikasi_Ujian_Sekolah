class StatusKeamananPerangkat {
  const StatusKeamananPerangkat({
    required this.platform,
    required this.isRooted,
    required this.isEmulator,
    required this.isAdbAktif,
    required this.isVpnAktif,
    required this.isProxyAktif,
    required this.isCustomDnsAktif,
    required this.infoDns,
    required this.layananAksesibilitasBerbahaya,
    required this.isIzinOverlayAktif,
    required this.isSplitScreenAtauPip,
    required this.layarEksternalTerdeteksi,
    required this.periferalEksternalTerdeteksi,
    required this.isLockTaskAktif,
  });

  final String platform;
  final bool isRooted;
  final bool isEmulator;
  final bool isAdbAktif;
  final bool isVpnAktif;
  final bool isProxyAktif;
  final bool isCustomDnsAktif;
  final String infoDns;
  final List<String> layananAksesibilitasBerbahaya;
  final bool isIzinOverlayAktif;
  final bool isSplitScreenAtauPip;
  final List<String> layarEksternalTerdeteksi;
  final List<String> periferalEksternalTerdeteksi;
  final bool isLockTaskAktif;

  bool get adaPelanggaranKritis =>
      isRooted ||
      isVpnAktif ||
      isProxyAktif ||
      layananAksesibilitasBerbahaya.isNotEmpty ||
      isSplitScreenAtauPip ||
      layarEksternalTerdeteksi.isNotEmpty ||
      periferalEksternalTerdeteksi.isNotEmpty;

  bool get adaPeringatanTambahan => isCustomDnsAktif || isIzinOverlayAktif || isAdbAktif;

  factory StatusKeamananPerangkat.dariMap(Map<Object?, Object?> map) {
    List<String> bacaDaftar(String kunci) {
      final nilai = map[kunci];
      if (nilai is List) {
        return nilai.map((e) => e.toString()).toList();
      }
      return const [];
    }

    return StatusKeamananPerangkat(
      platform: (map['platform'] as String?) ?? 'unknown',
      isRooted: map['isRooted'] == true,
      isEmulator: map['isEmulator'] == true,
      isAdbAktif: map['isAdbAktif'] == true,
      isVpnAktif: map['isVpnAktif'] == true,
      isProxyAktif: map['isProxyAktif'] == true,
      isCustomDnsAktif: map['isCustomDnsAktif'] == true,
      infoDns: (map['infoDns'] as String?) ?? 'Normal',
      layananAksesibilitasBerbahaya: bacaDaftar('layananAksesibilitasBerbahaya'),
      isIzinOverlayAktif: map['isIzinOverlayAktif'] == true,
      isSplitScreenAtauPip: map['isSplitScreenAtauPip'] == true,
      layarEksternalTerdeteksi: bacaDaftar('layarEksternalTerdeteksi'),
      periferalEksternalTerdeteksi: bacaDaftar('periferalEksternalTerdeteksi'),
      isLockTaskAktif: map['isLockTaskAktif'] == true,
    );
  }

  factory StatusKeamananPerangkat.bawaanAman({String platform = 'desktop'}) {
    return StatusKeamananPerangkat(
      platform: platform,
      isRooted: false,
      isEmulator: false,
      isAdbAktif: false,
      isVpnAktif: false,
      isProxyAktif: false,
      isCustomDnsAktif: false,
      infoDns: 'Otomatis',
      layananAksesibilitasBerbahaya: const [],
      isIzinOverlayAktif: false,
      isSplitScreenAtauPip: false,
      layarEksternalTerdeteksi: const [],
      periferalEksternalTerdeteksi: const [],
      isLockTaskAktif: false,
    );
  }
}

class PeristiwaKeamanan {
  const PeristiwaKeamanan({
    required this.jenis,
    required this.pesan,
    required this.waktuMilidetik,
  });

  final String jenis;
  final String pesan;
  final int waktuMilidetik;

  factory PeristiwaKeamanan.dariMap(Map<Object?, Object?> map) {
    return PeristiwaKeamanan(
      jenis: (map['jenis'] as String?) ?? 'peringatan_umum',
      pesan: (map['pesan'] as String?) ?? 'Anomali keamanan terdeteksi.',
      waktuMilidetik: (map['waktu'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
    );
  }
}
