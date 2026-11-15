import 'package:flutter/material.dart';
import 'package:jagaujian/tampilan/komponen/kartu_editorial.dart';

enum JenisStatusData { memuat, kosong, galat }

class PanelStatusData extends StatelessWidget {
  const PanelStatusData({
    super.key,
    required this.jenis,
    required this.judul,
    required this.penjelasan,
    this.labelAksi,
    this.aksi,
  });

  final JenisStatusData jenis;
  final String judul;
  final String penjelasan;
  final String? labelAksi;
  final VoidCallback? aksi;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final skema = tema.colorScheme;

    final IconData ikon;
    final Color warnaIkon;
    switch (jenis) {
      case JenisStatusData.memuat:
        ikon = Icons.hourglass_top_rounded;
        warnaIkon = skema.primary;
      case JenisStatusData.kosong:
        ikon = Icons.inbox_outlined;
        warnaIkon = skema.onSurfaceVariant;
      case JenisStatusData.galat:
        ikon = Icons.error_outline_rounded;
        warnaIkon = skema.error;
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: KartuEditorial(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (jenis == JenisStatusData.memuat)
                const SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(strokeWidth: 3),
                )
              else
                Icon(ikon, size: 36, color: warnaIkon),
              const SizedBox(height: 14),
              Text(
                judul,
                textAlign: TextAlign.center,
                style: tema.textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                penjelasan,
                textAlign: TextAlign.center,
                style: tema.textTheme.bodyMedium?.copyWith(color: skema.onSurfaceVariant),
              ),
              if (labelAksi != null && aksi != null) ...[
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: aksi,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(labelAksi!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
