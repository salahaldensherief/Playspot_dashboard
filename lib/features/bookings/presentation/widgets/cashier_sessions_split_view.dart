import 'package:flutter/material.dart';
import '../../../../core/responsive/app_breakpoints.dart';
import '../../../../art_core/theme/operations_tokens.dart';
import '../../../../art_core/theme/play_spot_theme.dart';

class CashierSessionsSplitView extends StatelessWidget {
  final Widget rail;
  final Widget details;
  final String sessionId;
  const CashierSessionsSplitView({
    super.key,
    required this.rail,
    required this.details,
    required this.sessionId,
  });
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = MediaQuery.sizeOf(context);
      final width = constraints.hasBoundedWidth
          ? constraints.maxWidth
          : size.width;
      final height = constraints.hasBoundedHeight
          ? constraints.maxHeight
          : (size.height * OperationsTokens.panelViewportFraction).clamp(
              OperationsTokens.panelHeight,
              double.infinity,
            );
      if (width <= 0 || height <= 0) return const SizedBox.shrink();
      final railWidth = AppBreakpoints.isDesktopWidth(width)
          ? OperationsTokens.railWidth
          : (width * 0.36).clamp(240.0, 300.0);
      return SizedBox(
        height: height,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: railWidth,
              child: Container(
                decoration: BoxDecoration(
                  color: PlaySpotColors.of(context).surface,
                  borderRadius: BorderRadius.circular(OperationsTokens.radius),
                  border: Border.all(
                    color: PlaySpotColors.of(context).border,
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: rail,
              ),
            ),
            const SizedBox(width: OperationsTokens.gap),
            Expanded(
              child: RepaintBoundary(
                child: SingleChildScrollView(
                  key: ValueKey(sessionId),
                  child: details,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
