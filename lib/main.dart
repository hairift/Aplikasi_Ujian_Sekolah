import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:jagaujian/inti/konstanta/konstanta_aplikasi.dart';
import 'package:jagaujian/inti/tema/tema_aplikasi.dart';
import 'package:jagaujian/inti/wadah_ketergantungan.dart';
import 'package:jagaujian/tampilan/fitur/beranda/kerangka_utama.dart';
import 'package:jagaujian/tampilan/fitur/masuk/portal_sekolah.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  final wadah = WadahKetergantungan();
  await wadah.basisData.dapatkanBasisData();
  runApp(AplikasiJagaUjian(wadah: wadah));
}

/// Widget akar JagaUjian yang mengikat tema editorial, mode terang/gelap, dan sesi peran pengguna.
class AplikasiJagaUjian extends StatefulWidget {
  const AplikasiJagaUjian({
    super.key,
    required this.wadah,
  });

  final WadahKetergantungan wadah;

  @override
  State<AplikasiJagaUjian> createState() => _AplikasiJagaUjianState();
}

class _AplikasiJagaUjianState extends State<AplikasiJagaUjian> {
  @override
  Widget build(BuildContext context) {
    return PenyediaWadah(
      wadah: widget.wadah,
      child: ListenableBuilder(
        listenable: widget.wadah,
        builder: (context, _) {
          final penggunaAktif = widget.wadah.penggunaAktif;
          return MaterialApp(
            title: KonstantaAplikasi.namaAplikasi,
            debugShowCheckedModeBanner: false,
            theme: TemaAplikasi.buatTemaTerang(),
            darkTheme: TemaAplikasi.buatTemaGelap(),
            themeMode: widget.wadah.modeTema,
            home: penggunaAktif == null
                ? const PortalSekolah()
                : KerangkaUtama(pengguna: penggunaAktif),
          );
        },
      ),
    );
  }
}
