import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';

class ChartCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget chart;
  final IconData actionIcon;
  final Color actionIconColor;
  final bool expandChart;

  const ChartCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.chart,
    required this.actionIcon,
    required this.actionIconColor,
    this.expandChart = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = PlaySpotColors.of(context);
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: colors.border),
        boxShadow: colors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: colors.ink,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: colors.inkSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(actionIcon, color: actionIconColor, size: 20.r),
            ],
          ),
          const SizedBox(height: 16),
          if (expandChart)
            Expanded(child: chart)
          else
            SizedBox(
              height:
                  160 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.6),
              child: chart,
            ),
        ],
      ),
    );
  }
}
