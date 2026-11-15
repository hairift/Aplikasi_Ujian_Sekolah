import 'package:flutter/material.dart';

class LogoJagaUjian extends StatelessWidget {
  const LogoJagaUjian({
    super.key,
    this.ukuranIkon = 44,
    this.tampilkanTeks = true,
    this.tampilkanSubjudul = true,
  });

  final double ukuranIkon;
  final bool tampilkanTeks;
  final bool tampilkanSubjudul;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/logo_jagaujian.png',
          width: ukuranIkon,
          height: ukuranIkon,
          semanticLabel: 'Logo aplikasi JagaUjian',
        ),
        if (tampilkanTeks) ...[
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'JagaUjian',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.titleLarge?.copyWith(
                    fontFamily: 'SourceSerif4',
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
                if (tampilkanSubjudul)
                  Text(
                    'Ujian Sekolah SD, SMP, SMA',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
