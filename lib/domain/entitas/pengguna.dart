enum PeranPengguna {
  admin('admin', 'Admin Sekolah'),
  guru('guru', 'Guru Pengampu'),
  siswa('siswa', 'Siswa');

  const PeranPengguna(this.kode, this.label);

  final String kode;
  final String label;

  static PeranPengguna dariKode(String kode) {
    return PeranPengguna.values.firstWhere(
      (item) => item.kode == kode,
      orElse: () => PeranPengguna.siswa,
    );
  }
}

enum JenjangSekolah {
  sd('sd', 'SD', 4),
  smp('smp', 'SMP', 4),
  sma('sma', 'SMA', 5);

  const JenjangSekolah(this.kode, this.label, this.jumlahOpsiBawaan);

  final String kode;
  final String label;
  final int jumlahOpsiBawaan;

  static JenjangSekolah dariKode(String kode) {
    return JenjangSekolah.values.firstWhere(
      (item) => item.kode == kode,
      orElse: () => JenjangSekolah.sma,
    );
  }
}

class Pengguna {
  const Pengguna({
    required this.id,
    required this.namaLengkap,
    required this.email,
    required this.nomorInduk,
    required this.peran,
    required this.jenjang,
    required this.kelas,
    required this.kodeSekolah,
    required this.kataSandiHash,
    this.isAkunDemo = false,
    this.aktif = true,
  });

  final String id;
  final String namaLengkap;
  final String email;
  final String nomorInduk;
  final PeranPengguna peran;
  final JenjangSekolah jenjang;
  final String kelas;
  final String kodeSekolah;
  final String kataSandiHash;
  final bool isAkunDemo;
  final bool aktif;

  Pengguna salinDengan({
    String? namaLengkap,
    String? email,
    String? nomorInduk,
    PeranPengguna? peran,
    JenjangSekolah? jenjang,
    String? kelas,
    String? kataSandiHash,
    bool? aktif,
  }) {
    return Pengguna(
      id: id,
      namaLengkap: namaLengkap ?? this.namaLengkap,
      email: email ?? this.email,
      nomorInduk: nomorInduk ?? this.nomorInduk,
      peran: peran ?? this.peran,
      jenjang: jenjang ?? this.jenjang,
      kelas: kelas ?? this.kelas,
      kodeSekolah: kodeSekolah,
      kataSandiHash: kataSandiHash ?? this.kataSandiHash,
      isAkunDemo: isAkunDemo,
      aktif: aktif ?? this.aktif,
    );
  }

  Map<String, Object?> keMap() {
    return {
      'id': id,
      'nama_lengkap': namaLengkap,
      'email': email,
      'nomor_induk': nomorInduk,
      'peran': peran.kode,
      'jenjang': jenjang.kode,
      'kelas': kelas,
      'kode_sekolah': kodeSekolah,
      'kata_sandi_hash': kataSandiHash,
      'is_akun_demo': isAkunDemo ? 1 : 0,
      'aktif': aktif ? 1 : 0,
    };
  }

  factory Pengguna.dariMap(Map<String, Object?> map) {
    return Pengguna(
      id: map['id']! as String,
      namaLengkap: map['nama_lengkap']! as String,
      email: map['email']! as String,
      nomorInduk: map['nomor_induk']! as String,
      peran: PeranPengguna.dariKode(map['peran']! as String),
      jenjang: JenjangSekolah.dariKode(map['jenjang']! as String),
      kelas: (map['kelas'] as String?) ?? '-',
      kodeSekolah: map['kode_sekolah']! as String,
      kataSandiHash: map['kata_sandi_hash']! as String,
      isAkunDemo: (map['is_akun_demo'] as int? ?? 0) == 1,
      aktif: (map['aktif'] as int? ?? 1) == 1,
    );
  }
}
