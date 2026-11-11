import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/app_colors.dart';
import '../../../../art_core/widgets/app_button.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/entities/knowledge_tour_step.dart';
import '../../domain/knowledge_tours_catalog.dart';
import '../knowledge_tour_controller.dart';
import '../knowledge_tour_state.dart';

/// Interactive role-aware onboarding tour banner and step-by-step walkthrough card.
/// Strictly educational: never submits bookings, starts/ends sessions, or collects payments.
class KnowledgeGuidedTourBanner extends StatelessWidget {
  const KnowledgeGuidedTourBanner({
    super.key,
    required this.role,
    required this.controller,
    this.onOpenRelatedArticle,
  });

  final UserRole role;
  final KnowledgeTourController controller;
  final ValueChanged<String>? onOpenRelatedArticle;

  @override
  Widget build(BuildContext context) {
    final tourId = KnowledgeToursCatalog.tourIdForRole(role);
    final isOwnerTour = tourId == KnowledgeTourId.ownerTour;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final bannerBg = isDark
        ? AppColors.mutedBackground
        : colorScheme.surfaceContainerHighest;
    final primaryTextColor = isDark
        ? AppColors.textPrimary
        : colorScheme.onSurface;
    final secondaryTextColor = isDark
        ? AppColors.textSecondary
        : colorScheme.onSurfaceVariant;
    final accentColor = isDark ? AppColors.primary : colorScheme.primary;
    final onAccentColor = isDark ? AppColors.onPrimary : colorScheme.onPrimary;

    return ValueListenableBuilder<KnowledgeTourState>(
      valueListenable: controller,
      builder: (context, state, _) {
        final isCompleted = state.isCompleted(tourId);
        final currentStep = state.currentStep;

        if (!state.isActive || currentStep == null) {
          return Container(
            key: const ValueKey('knowledge_tour_launcher_card'),
            padding: const EdgeInsetsDirectional.all(16),
            decoration: BoxDecoration(
              color: bannerBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: accentColor.withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Icon(Icons.school_outlined, color: accentColor, size: 22),
                    Text(
                      AppStrings.knowledgeText(
                        isOwnerTour
                            ? 'knowledge_tour_banner_owner_title'
                            : 'knowledge_tour_banner_cashier_title',
                      ),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: primaryTextColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (isCompleted)
                      Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          AppStrings.knowledgeText(
                            'knowledge_tour_completed_badge',
                          ),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.success,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  AppStrings.knowledgeText('knowledge_tour_banner_subtitle'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: secondaryTextColor,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    AppButton(
                      key: const ValueKey('knowledge_tour_start_button'),
                      text: AppStrings.knowledgeText(
                        isCompleted
                            ? 'knowledge_tour_replay'
                            : 'knowledge_tour_start',
                      ),
                      icon: isCompleted
                          ? Icons.replay_outlined
                          : Icons.play_circle_outline,
                      backgroundColor: accentColor,
                      foregroundColor: onAccentColor,
                      onPressed: () => controller.startForRole(role),
                    ),
                  ],
                ),
              ],
            ),
          );
        }

        final totalSteps = state.activeSteps.length;
        final stepProgressLabel =
            AppStrings.knowledgeText('knowledge_tour_step_progress')
                .replaceAll('{current}', '${currentStep.stepNumber}')
                .replaceAll('{total}', '$totalSteps');

        return Focus(
          autofocus: true,
          onKeyEvent: (node, event) {
            if (event is! KeyDownEvent) return KeyEventResult.ignored;
            if (event.logicalKey == LogicalKeyboardKey.escape) {
              controller.exitTour();
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: Container(
            key: ValueKey('knowledge_tour_active_step_${currentStep.id}'),
            padding: const EdgeInsetsDirectional.all(16),
            decoration: BoxDecoration(
              color: bannerBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: accentColor, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        stepProgressLabel,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      AppStrings.knowledgeText(currentStep.safetyNoteKey),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: secondaryTextColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: totalSteps > 0
                      ? currentStep.stepNumber / totalSteps
                      : 1,
                  backgroundColor: accentColor.withValues(alpha: 0.15),
                  color: accentColor,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 12),
                Text(
                  AppStrings.knowledgeText(currentStep.titleKey),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: primaryTextColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  AppStrings.knowledgeText(currentStep.descriptionKey),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: primaryTextColor,
                    height: 1.45,
                  ),
                ),
                if (currentStep.requiredPermission != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        size: 16,
                        color: secondaryTextColor,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          AppStrings.knowledgeText(
                            'knowledge_tour_permission_note',
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: secondaryTextColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (!state.isFirstStep)
                      AppButton(
                        key: const ValueKey('knowledge_tour_prev_button'),
                        text: AppStrings.knowledgeText(
                          'knowledge_tour_previous',
                        ),
                        variant: AppButtonVariant.outlined,
                        foregroundColor: primaryTextColor,
                        onPressed: controller.previousStep,
                      ),
                    AppButton(
                      key: const ValueKey('knowledge_tour_next_button'),
                      text: AppStrings.knowledgeText(
                        state.isLastStep
                            ? 'knowledge_tour_finish'
                            : 'knowledge_tour_next',
                      ),
                      backgroundColor: accentColor,
                      foregroundColor: onAccentColor,
                      onPressed: controller.nextStep,
                    ),
                    if (onOpenRelatedArticle != null)
                      AppButton(
                        key: const ValueKey('knowledge_tour_open_topic_button'),
                        text: AppStrings.knowledgeText(
                          'knowledge_tour_open_topic',
                        ),
                        variant: AppButtonVariant.outlined,
                        foregroundColor: primaryTextColor,
                        icon: Icons.menu_book_outlined,
                        onPressed: () => onOpenRelatedArticle?.call(
                          currentStep.relatedArticleId,
                        ),
                      ),
                    AppButton(
                      key: const ValueKey('knowledge_tour_skip_button'),
                      text: AppStrings.knowledgeText('knowledge_tour_skip'),
                      variant: AppButtonVariant.text,
                      foregroundColor: secondaryTextColor,
                      onPressed: controller.skipTour,
                    ),
                    AppButton(
                      key: const ValueKey('knowledge_tour_exit_button'),
                      text: AppStrings.knowledgeText('knowledge_tour_exit'),
                      variant: AppButtonVariant.text,
                      foregroundColor: secondaryTextColor,
                      onPressed: controller.exitTour,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
