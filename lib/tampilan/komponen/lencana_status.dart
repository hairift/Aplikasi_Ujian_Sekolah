import 'package:flutter/material.dart';
import 'package:jagaujian/inti/konstanta/palet_warna.dart';

enum NadaLencana { netral, aman, peringatan, bahaya, aksen }

class LencanaStatus extends StatelessWidget {
  const LencanaStatus({
    super.key,
    required this.label,
    required this.ikon,
    this.nada = NadaLencana.netral,
  });

  final String label;
  final IconData ikon;
  final NadaLencana nada;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final gelap = tema.brightness == Brightness.dark;
    final skema = tema.colorScheme;

    final Color warnaTeks;
    final Color warnaLatar;
    final Color warnaBatas;

    switch (nada) {
      case NadaLencana.aman:
        warnaTeks = gelap ? PaletWarna.warnaSekunderGelap : PaletWarna.warnaSekunderTerang;
        warnaLatar = warnaTeks.withValues(alpha: 0.12);
        warnaBatas = warnaTeks.withValues(alpha: 0.45);
      case NadaLencana.peringatan:
        warnaTeks = gelap ? PaletWarna.warnaPeringatanGelap : PaletWarna.warnaPeringatanTerang;
        warnaLatar = warnaTeks.withValues(alpha: 0.12);
        warnaBatas = warnaTeks.withValues(alpha: 0.45);
      case NadaLencana.bahaya:
        warnaTeks = gelap ? PaletWarna.warnaBahayaGelap : PaletWarna.warnaBahayaTerang;
        warnaLatar = warnaTeks.withValues(alpha: 0.12);
        warnaBatas = warnaTeks.withValues(alpha: 0.5);
      case NadaLencana.aksen:
        warnaTeks = gelap ? PaletWarna.latarUtamaGelap : PaletWarna.warnaUtamaTerang;
        warnaLatar = gelap ? PaletWarna.warnaAksenGelap : PaletWarna.warnaAksenTerang;
        warnaBatas = warnaLatar;
      case NadaLencana.netral:
        warnaTeks = skema.onSurfaceVariant;
        warnaLatar = skema.surfaceContainerHighest;
        warnaBatas = skema.outlineVariant;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: warnaLatar,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: warnaBatas, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 15, color: warnaTeks),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: tema.textTheme.bodySmall?.copyWith(
                color: warnaTeks,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
