import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/play_spot_theme.dart';

class CustomDropdown<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T?>? onChanged;
  final String? Function(T?)? validator;

  const CustomDropdown({
    super.key,
    required this.label,
    this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final colors = PlaySpotColors.of(context);
    final textStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: colors.ink,
      fontSize: 14,
    );
    final effectiveItems = items.toSet().toList();
    if (value != null && !effectiveItems.contains(value)) {
      effectiveItems.add(value as T);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textStyle?.copyWith(fontWeight: FontWeight.w500)),
        SizedBox(height: 8.h),
        DropdownButtonFormField<T>(
          initialValue: value,
          isExpanded: true,
          dropdownColor: colors.surface,
          style: textStyle,
          decoration: InputDecoration(
            filled: true,
            fillColor: colors.surfaceSunken,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: 12.h,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(color: colors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(color: colors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(color: colors.accent),
            ),
          ),
          items: effectiveItems
              .map(
                (e) => DropdownMenuItem<T>(value: e, child: Text(itemLabel(e))),
              )
              .toList(),
          onChanged: onChanged,
          validator: validator,
          icon: Icon(
            Icons.arrow_drop_down,
            color: colors.inkSecondary,
            size: 24.r,
          ),
        ),
      ],
    );
  }
}
