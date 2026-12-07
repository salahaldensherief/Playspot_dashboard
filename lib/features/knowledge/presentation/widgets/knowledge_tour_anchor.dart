import 'package:flutter/material.dart';

/// Semantic, layout-safe anchor wrapper for guided onboarding tour targets.
/// Uses stable semantic identifiers instead of fragile pixel coordinates.
class KnowledgeTourAnchor extends StatelessWidget {
  const KnowledgeTourAnchor({
    super.key,
    required this.anchorId,
    required this.child,
    this.activeAnchorId,
    this.borderRadius = 8,
  });

  final String anchorId;
  final Widget child;
  final String? activeAnchorId;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final isHighlighted = activeAnchorId != null && activeAnchorId == anchorId;
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      identifier: anchorId,
      container: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: isHighlighted
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(borderRadius),
                border: Border.all(color: colorScheme.primary, width: 2),
              )
            : null,
        child: child,
      ),
    );
  }
}
