import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

/// Menampilkan watermark identitas siswa (nama, nomor induk, kelas, dan kode sesi)
/// yang berpindah posisi secara berkala di atas layar soal tanpa menghalangi sentuhan.
class WatermarkDinamis extends StatefulWidget {
  const WatermarkDinamis({
    super.key,
    required this.teksIdentitas,
    required this.kodeSesi,
  });

  final String teksIdentitas;
  final String kodeSesi;

  @override
  State<WatermarkDinamis> createState() => _WatermarkDinamisState();
}

class _WatermarkDinamisState extends State<WatermarkDinamis> {
  final Random _acak = Random();
  Timer? _pengaturWaktu;
  double _geserX = 0.0;
  double _geserY = 0.0;

  @override
  void initState() {
    super.initState();
    _pengaturWaktu = Timer.periodic(const Duration(seconds: 6), (_) {
      if (!mounted) return;
      setState(() {
        _geserX = (_acak.nextDouble() * 36) - 18;
        _geserY = (_acak.nextDouble() * 44) - 22;
      });
    });
  }

  @override
  void dispose() {
    _pengaturWaktu?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final kurangiGerak = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final warnaWatermark = tema.colorScheme.onSurface.withValues(alpha: 0.085);
    final labelLengkap = '${widget.teksIdentitas} • ${widget.kodeSesi}';

    return IgnorePointer(
      child: ExcludeSemantics(
        child: ClipRect(
          child: AnimatedContainer(
            duration: kurangiGerak ? Duration.zero : const Duration(milliseconds: 900),
            curve: Curves.easeInOut,
            transform: Matrix4.translationValues(_geserX, _geserY, 0),
            child: LayoutBuilder(
              builder: (context, batasan) {
                final jumlahBaris = (batasan.maxHeight / 150).ceil().clamp(3, 8);
                return Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(jumlahBaris, (indeks) {
                    return Transform.rotate(
                      angle: -0.26,
                      child: Padding(
                        padding: EdgeInsets.only(left: (indeks.isEven ? 16 : 64)),
                        child: Text(
                          '$labelLengkap    $labelLengkap',
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          style: TextStyle(
                            fontFamily: 'JetBrainsMono',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: warnaWatermark,
                            letterSpacing: 0.6,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
