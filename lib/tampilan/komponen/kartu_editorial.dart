import 'package:flutter/material.dart';

class KartuEditorial extends StatelessWidget {
  const KartuEditorial({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.warnaLatar,
    this.warnaBatas,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? warnaLatar;
  final Color? warnaBatas;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    final bentuk = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: warnaBatas ?? skema.outlineVariant, width: 1),
    );

    return Material(
      color: warnaLatar ?? skema.surface,
      shape: bentuk,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : InkWell(
              onTap: onTap,
              child: Padding(padding: padding, child: child),
            ),
    );
  }
}
