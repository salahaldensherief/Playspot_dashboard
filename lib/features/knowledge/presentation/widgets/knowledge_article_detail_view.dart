import 'package:flutter/material.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/app_colors.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/entities/knowledge_verification_status.dart';
import '../../domain/knowledge_catalog.dart';

/// Structured, progressive-disclosure instructional view for a [KnowledgeArticle].
/// Never exposes internal source-code paths (`maintainerReferences`) to users.
class KnowledgeArticleDetailView extends StatelessWidget {
  const KnowledgeArticleDetailView({
    super.key,
    required this.article,
    required this.role,
    this.hasPermission,
    this.onSelectRelatedArticle,
  });

  final KnowledgeArticle article;
  final UserRole role;
  final bool Function(String permissionKey)? hasPermission;
  final ValueChanged<KnowledgeArticle>? onSelectRelatedArticle;

  String _safeText(String key) {
    final value = AppStrings.knowledgeText(key);
    return value == key ? '' : value;
  }

  String _verificationLabelKey(KnowledgeVerificationStatus status) {
    return switch (status) {
      KnowledgeVerificationStatus.verifiedCurrentBehavior =>
        'knowledge_status_verified',
      KnowledgeVerificationStatus.sourceReviewedOnly =>
        'knowledge_status_source_reviewed',
      KnowledgeVerificationStatus.requiresVisualValidation =>
        'knowledge_status_visual_pending',
      KnowledgeVerificationStatus.incompleteFeature =>
        'knowledge_status_incomplete',
      KnowledgeVerificationStatus.outdatedNeedsUpdate =>
        'knowledge_status_outdated',
    };
  }

  Color _verificationColor(
    KnowledgeVerificationStatus status,
    ColorScheme scheme,
  ) {
    return switch (status) {
      KnowledgeVerificationStatus.verifiedCurrentBehavior => AppColors.success,
      KnowledgeVerificationStatus.sourceReviewedOnly => scheme.primary,
      KnowledgeVerificationStatus.requiresVisualValidation => AppColors.warning,
      KnowledgeVerificationStatus.incompleteFeature => AppColors.warning,
      KnowledgeVerificationStatus.outdatedNeedsUpdate => AppColors.danger,
    };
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
    final sectionBg = isDark
        ? AppColors.mutedBackground.withValues(alpha: 0.65)
        : colorScheme.surfaceContainerLow;

    final whatCanIDo = _safeText(article.whatCanIDoKey);
    final prerequisites = _safeText(article.prerequisitesKey);
    final steps = _safeText(article.stepsKey);
    final expectedResult = _safeText(article.expectedResultKey);
    final warnings = _safeText(article.warningsKey);
    final commonErrors = _safeText(article.commonErrorsKey);
    final troubleshooting = _safeText(article.troubleshootingKey);

    final relatedArticles = article.relatedTopicIds
        .map(findKnowledgeArticleById)
        .whereType<KnowledgeArticle>()
        .where(
          (candidate) =>
              candidate.id != article.id &&
              candidate.relevantTo(role, hasPermission: hasPermission),
        )
        .toList(growable: false);

    final statusColor = _verificationColor(
      article.verificationStatus,
      colorScheme,
    );

    final permissionCheck = hasPermission;
    final bool? isGrantedInBranch =
        permissionCheck != null && article.applicablePermissions.isNotEmpty
        ? article.applicablePermissions.any(permissionCheck)
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Canonical summary paragraph (preserved for backward compatibility)
        Text(
          AppStrings.knowledgeText(article.bodyKey),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: primaryText,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 12),

        // Verification & Permission badges
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 10,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: statusColor.withValues(alpha: 0.4)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    article.verificationStatus ==
                            KnowledgeVerificationStatus.incompleteFeature
                        ? Icons.info_outline
                        : Icons.verified_outlined,
                    size: 14,
                    color: statusColor,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      AppStrings.knowledgeText(
                        _verificationLabelKey(article.verificationStatus),
                      ),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (isGrantedInBranch != null)
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color:
                      (isGrantedInBranch
                              ? AppColors.success
                              : AppColors.warning)
                          .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  AppStrings.knowledgeText(
                    isGrantedInBranch
                        ? 'knowledge_permission_granted'
                        : 'knowledge_permission_required',
                  ),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isGrantedInBranch
                        ? AppColors.success
                        : AppColors.warning,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),

        // 1. What can I do here? & Prerequisites
        if (whatCanIDo.isNotEmpty)
          _buildSectionBlock(
            context: context,
            icon: Icons.compass_calibration_outlined,
            accentColor: colorScheme.primary,
            backgroundColor: sectionBg,
            primaryText: primaryText,
            title: AppStrings.knowledgeText('knowledge_section_what_can_i_do'),
            body: whatCanIDo,
            subTitle: prerequisites.isNotEmpty
                ? AppStrings.knowledgeText('knowledge_section_prerequisites')
                : null,
            subBody: prerequisites.isNotEmpty ? prerequisites : null,
          ),

        // 2. How do I perform the action? + Expected Result + Warnings
        if (steps.isNotEmpty) ...[
          const SizedBox(height: 10),
          _buildSectionBlock(
            context: context,
            icon: Icons.checklist_rtl_outlined,
            accentColor: AppColors.success,
            backgroundColor: sectionBg,
            primaryText: primaryText,
            title: AppStrings.knowledgeText('knowledge_section_steps'),
            body: steps,
            subTitle: expectedResult.isNotEmpty
                ? AppStrings.knowledgeText('knowledge_section_expected')
                : null,
            subBody: expectedResult.isNotEmpty ? expectedResult : null,
          ),
        ],

        if (warnings.isNotEmpty) ...[
          const SizedBox(height: 10),
          _buildSectionBlock(
            context: context,
            icon: Icons.warning_amber_rounded,
            accentColor: AppColors.warning,
            backgroundColor: AppColors.warning.withValues(alpha: 0.08),
            primaryText: primaryText,
            title: AppStrings.knowledgeText('knowledge_section_warnings'),
            body: warnings,
          ),
        ],

        // 3. What if something goes wrong? (Common Errors & Safe Recovery)
        if (commonErrors.isNotEmpty || troubleshooting.isNotEmpty) ...[
          const SizedBox(height: 10),
          _buildSectionBlock(
            context: context,
            icon: Icons.build_circle_outlined,
            accentColor: AppColors.danger,
            backgroundColor: sectionBg,
            primaryText: primaryText,
            title: AppStrings.knowledgeText('knowledge_section_errors'),
            body: commonErrors,
            subTitle: troubleshooting.isNotEmpty
                ? AppStrings.knowledgeText('knowledge_section_troubleshooting')
                : null,
            subBody: troubleshooting.isNotEmpty ? troubleshooting : null,
          ),
        ],

        // Verified visual capture reference
        if (article.screenshots.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsetsDirectional.all(12),
            decoration: BoxDecoration(
              color: sectionBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: colorScheme.outlineVariant.withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.photo_library_outlined,
                      size: 16,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        AppStrings.knowledgeText('knowledge_section_visuals'),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: primaryText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                for (final shot in article.screenshots)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: 6),
                    child: Text(
                      '• ${_safeText(shot.captionKey)} (${shot.language.toUpperCase()} · ${shot.captureDate})',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: primaryText,
                        height: 1.4,
                      ),
                    ),
                  ),
                Text(
                  AppStrings.knowledgeText(
                    article.screenshots.any(
                          (s) => s.requiresRecaptureAfterRedesign,
                        )
                        ? 'knowledge_visual_recapture_notice'
                        : 'knowledge_visual_current_notice',
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: secondaryText,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],

        // Related topics chips (prefixed with arrow to avoid duplicate exact title matches in tests)
        if (relatedArticles.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            AppStrings.knowledgeText('knowledge_section_related'),
            style: theme.textTheme.labelLarge?.copyWith(
              color: secondaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final related in relatedArticles)
                ActionChip(
                  key: ValueKey(
                    'knowledge_related_${article.id}_${related.id}',
                  ),
                  label: Text(
                    '→ ${AppStrings.knowledgeText(related.titleKey)}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: primaryText,
                    ),
                  ),
                  onPressed: onSelectRelatedArticle == null
                      ? null
                      : () => onSelectRelatedArticle?.call(related),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildSectionBlock({
    required BuildContext context,
    required IconData icon,
    required Color accentColor,
    required Color backgroundColor,
    required Color primaryText,
    required String title,
    required String body,
    String? subTitle,
    String? subBody,
  }) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.all(12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accentColor.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: accentColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: primaryText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (body.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              body,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: primaryText,
                height: 1.45,
              ),
            ),
          ],
          if (subTitle != null && subBody != null && subBody.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              subTitle,
              style: theme.textTheme.labelLarge?.copyWith(
                color: accentColor,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subBody,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: primaryText,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
