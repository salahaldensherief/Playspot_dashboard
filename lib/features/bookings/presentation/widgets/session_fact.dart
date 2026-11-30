import 'package:flutter/material.dart';
import '../../../../art_core/theme/operations_tokens.dart';
import '../../../../art_core/theme/play_spot_theme.dart';

class SessionFact extends StatelessWidget {
  final String label;
  final String value;
  const SessionFact({super.key, required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    final colors = PlaySpotColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: OperationsTokens.gap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: colors.inkSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              height: 1.35,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: colors.ink,
              fontSize: OperationsTokens.valueFontSize,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
