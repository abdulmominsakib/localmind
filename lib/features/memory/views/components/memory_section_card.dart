import 'package:flutter/material.dart';

/// Rounded, outlined container shared by the memory screen sections.
class MemorySectionCard extends StatelessWidget {
  const MemorySectionCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Material(type: MaterialType.transparency, child: child),
      ),
    );
  }
}
