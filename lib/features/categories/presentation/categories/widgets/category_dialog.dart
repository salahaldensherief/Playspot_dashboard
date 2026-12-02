import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_colors.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_dialog.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text_field.dart';
import 'package:play_spot_dashboard/core/utils/app_validator.dart';
import '../../../domain/entities/category_entity.dart';

class CategoryDialog extends StatefulWidget {
  final CategoryEntity? category;
  final Function(CategoryEntity)? onSave;

  const CategoryDialog({super.key, this.category, this.onSave});

  @override
  State<CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<CategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameAr;
  late TextEditingController _nameEn;
  late TextEditingController _imageUrlController;
  String _selectedIcon = 'sports_esports';

  final List<Map<String, dynamic>> _availableIcons = [
    {'key': 'sports_esports', 'icon': Icons.sports_esports},
    {'key': 'videogame_asset', 'icon': Icons.videogame_asset},
    {'key': 'local_cafe', 'icon': Icons.local_cafe},
    {'key': 'fastfood', 'icon': Icons.fastfood},
    {'key': 'games', 'icon': Icons.games},
    {'key': 'tv', 'icon': Icons.tv},
    {'key': 'personal_video', 'icon': Icons.personal_video},
    {'key': 'headset', 'icon': Icons.headset},
    {'key': 'mouse', 'icon': Icons.mouse},
    {'key': 'groups', 'icon': Icons.groups},
    {'key': 'star', 'icon': Icons.star},
    {'key': 'celebration', 'icon': Icons.celebration},
  ];

  @override
  void initState() {
    super.initState();
    _nameAr = TextEditingController(text: widget.category?.nameAr);
    _nameEn = TextEditingController(text: widget.category?.nameEn);
    _imageUrlController = TextEditingController(
      text: widget.category?.imageUrl ?? '',
    );
    _selectedIcon = widget.category?.iconKey ?? 'sports_esports';
  }

  @override
  void dispose() {
    _nameAr.dispose();
    _nameEn.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final rawUrl = _imageUrlController.text.trim();
      final category = CategoryEntity(
        id: widget.category?.id ?? '',
        nameAr: _nameAr.text,
        nameEn: _nameEn.text,
        iconKey: _selectedIcon,
        imageUrl: rawUrl.isEmpty ? null : rawUrl,
      );

      widget.onSave?.call(category);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return AppDialog(
      title: widget.category == null
          ? AppStrings.addCategory
          : AppStrings.editCategory,
      width: 500.w,
      actions: [
        AppButton(
          text: AppStrings.cancel,
          variant: AppButtonVariant.outlined,
          onPressed: () => Navigator.pop(context),
        ),
        SizedBox(width: 16.w),
        AppButton(text: AppStrings.saveCategory, onPressed: _submit),
      ],
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              textLanguage: TextFieldLanguage.arabic,
              label: AppStrings.nameAr,
              controller: _nameAr,
              hintText: AppStrings.nameAr,
              validator: AppValidator.validateRequired,
            ),
            SizedBox(height: 16.h),
            AppTextField(
              textLanguage: TextFieldLanguage.english,
              label: AppStrings.nameEn,
              controller: _nameEn,
              hintText: AppStrings.nameEn,
              validator: AppValidator.validateRequired,
            ),
            SizedBox(height: 16.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: AppTextField(
                    textLanguage: TextFieldLanguage.english,
                    label: AppStrings.mainImage,
                    controller: _imageUrlController,
                    hintText: 'https://...',
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                SizedBox(width: 12.w),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: _imageUrlController.text.trim().isNotEmpty
                      ? Image.network(
                          _imageUrlController.text.trim(),
                          width: 48.r,
                          height: 48.r,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            width: 48.r,
                            height: 48.r,
                            color: AppColors.mutedBackground,
                            child: const Icon(
                              Icons.image_not_supported_outlined,
                              color: AppColors.textMuted,
                            ),
                          ),
                        )
                      : Container(
                          width: 48.r,
                          height: 48.r,
                          color: AppColors.mutedBackground,
                          child: const Icon(
                            Icons.image_outlined,
                            color: AppColors.textMuted,
                          ),
                        ),
                ),
              ],
            ),
            SizedBox(height: 20.h),
            Text(
              AppStrings.promoIcon,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: AppColors.mutedBackground,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: AppColors.borderDefault),
              ),
              child: Wrap(
                spacing: 16.r,
                runSpacing: 16.r,
                children: _availableIcons.map((item) {
                  final bool isSelected = _selectedIcon == item['key'];
                  return GestureDetector(
                    onTap: () => setState(() => _selectedIcon = item['key']),
                    child: Container(
                      padding: EdgeInsets.all(10.r),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.neonBlue.withValues(alpha: 0.1)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.neonBlue
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        item['icon'],
                        color: isSelected
                            ? AppColors.neonBlue
                            : AppColors.textSecondary,
                        size: 24.r,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
