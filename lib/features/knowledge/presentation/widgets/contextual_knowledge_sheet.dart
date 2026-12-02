import 'package:flutter/material.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/app_colors.dart';
import '../../../../art_core/widgets/app_button.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/knowledge_catalog.dart';
import 'knowledge_article_detail_view.dart';

/// Non-destructive contextual help modal sheet.
/// Opens over any screen or open form without navigating away or resetting form inputs.
class ContextualKnowledgeSheet extends StatefulWidget {
  const ContextualKnowledgeSheet({
    super.key,
    required this.initialArticle,
    required this.role,
    this.hasPermission,
    this.onOpenFullCatalog,
  });

  final KnowledgeArticle initialArticle;
  final UserRole role;
  final bool Function(String permissionKey)? hasPermission;
  final ValueChanged<KnowledgeArticle>? onOpenFullCatalog;

  static Future<void> show(
    BuildContext context, {
    required KnowledgeArticle article,
    UserRole role = UserRole.owner,
    bool Function(String permissionKey)? hasPermission,
    ValueChanged<KnowledgeArticle>? onOpenFullCatalog,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720, maxHeight: 760),
          child: ContextualKnowledgeSheet(
            initialArticle: article,
            role: role,
            hasPermission: hasPermission,
            onOpenFullCatalog: onOpenFullCatalog,
          ),
        ),
      ),
    );
  }

  @override
  State<ContextualKnowledgeSheet> createState() =>
      _ContextualKnowledgeSheetState();
}

class _ContextualKnowledgeSheetState extends State<ContextualKnowledgeSheet> {
  late KnowledgeArticle _currentArticle;

  @override
  void initState() {
    super.initState();
    _currentArticle = widget.initialArticle;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final primaryText = isDark ? AppColors.textPrimary : colorScheme.onSurface;
    final secondaryText = isDark
        ? AppColors.textSecondary
        : colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsetsDirectional.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.help_outline, color: colorScheme.primary, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  AppStrings.knowledgeText('knowledge_context_sheet_title'),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            AppStrings.knowledgeText(_currentArticle.titleKey),
            style: theme.textTheme.titleLarge?.copyWith(
              color: primaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.lock_clock_outlined,
                  size: 16,
                  color: AppColors.success,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    AppStrings.knowledgeText(
                      'knowledge_context_workflow_preserved',
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: secondaryText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Flexible(
            child: SingleChildScrollView(
              child: KnowledgeArticleDetailView(
                article: _currentArticle,
                role: widget.role,
                hasPermission: widget.hasPermission,
                onSelectRelatedArticle: (related) {
                  setState(() => _currentArticle = related);
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.end,
            children: [
              if (widget.onOpenFullCatalog != null)
                AppButton(
                  key: const ValueKey('contextual_sheet_open_full_button'),
                  text: AppStrings.knowledgeText('knowledge_context_open_full'),
                  variant: AppButtonVariant.outlined,
                  foregroundColor: primaryText,
                  icon: Icons.open_in_new,
                  onPressed: () {
                    final target = _currentArticle;
                    Navigator.of(context).pop();
                    widget.onOpenFullCatalog?.call(target);
                  },
                ),
              AppButton(
                key: const ValueKey('contextual_sheet_close_button'),
                text: AppStrings.knowledgeText('knowledge_context_close'),
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
