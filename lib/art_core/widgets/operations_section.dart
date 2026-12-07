import 'package:flutter/material.dart';
import '../theme/operations_tokens.dart';
import '../theme/play_spot_theme.dart';

class OperationsSection extends StatelessWidget {
  final String title;
  final Widget child;
  const OperationsSection({
    super.key,
    required this.title,
    required this.child,
  });
  @override
  Widget build(BuildContext context) {
    final colors = PlaySpotColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: OperationsTokens.gap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: TextStyle(
              color: colors.ink,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: 1.35,
            ),
          ),
          const SizedBox(height: OperationsTokens.gap),
          child,
        ],
      ),
    );
  }
}
