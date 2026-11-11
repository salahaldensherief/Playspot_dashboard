import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../art_core/app_strings.dart';
import '../../../core/router/router_keys.dart';
import '../../auth/domain/entities/user_entity.dart';
import '../domain/entities/knowledge_workflow_context.dart';
import '../domain/knowledge_catalog.dart';
import 'widgets/contextual_knowledge_sheet.dart';

String knowledgeTopicForPath(String path) {
  if (path.startsWith(RouterKeys.loungeAdminRooms)) return 'rooms';
  if (path.startsWith(RouterKeys.loungeAdminPricing)) return 'pricing';
  if (path.startsWith(RouterKeys.loungeAdminStaff)) return 'permissions';
  if (path.startsWith(RouterKeys.loungeAdminShifts)) return 'shifts';
  if (path.startsWith(RouterKeys.loungeAdminPayouts)) return 'payments';
  if (path.startsWith(RouterKeys.loungeAdminOffline) ||
      path.startsWith(RouterKeys.loungeAdminSupport)) {
    return 'recovery';
  }
  if (path.startsWith(RouterKeys.loungeAdminDashboard) ||
      path.startsWith(RouterKeys.loungeAdminLiveOps)) {
    return 'sessions';
  }
  return 'bookings';
}

KnowledgeArticle knowledgeArticleForWorkflow(
  KnowledgeWorkflowContext workflow, {
  UserRole role = UserRole.owner,
}) {
  final targetId = switch (workflow) {
    KnowledgeWorkflowContext.liveOperations => 'sessions',
    KnowledgeWorkflowContext.manageSession => 'sessions',
    KnowledgeWorkflowContext.manualBooking => 'manual',
    KnowledgeWorkflowContext.cashCollection => 'collection',
    KnowledgeWorkflowContext.transferProof => 'proof',
    KnowledgeWorkflowContext.refunds => 'refunds',
    KnowledgeWorkflowContext.roomEditor => 'rooms',
    KnowledgeWorkflowContext.branchSwitching => 'branches',
    KnowledgeWorkflowContext.activityPricing => 'pricing',
    KnowledgeWorkflowContext.employeePermissions => 'permissions',
    KnowledgeWorkflowContext.shiftManagement => 'shifts',
    KnowledgeWorkflowContext.errorRecovery => 'recovery',
    KnowledgeWorkflowContext.reportsOverview => 'bookings',
  };

  final candidate = findKnowledgeArticleById(targetId);
  if (candidate != null && candidate.relevantTo(role)) {
    return candidate;
  }
  // Safe fallback if a cashier triggers an owner-only workflow context
  return switch (workflow) {
    KnowledgeWorkflowContext.roomEditor =>
      findKnowledgeArticleById('branches') ?? knowledgeArticles.first,
    KnowledgeWorkflowContext.activityPricing =>
      findKnowledgeArticleById('bookings') ?? knowledgeArticles.first,
    KnowledgeWorkflowContext.employeePermissions =>
      findKnowledgeArticleById('recovery') ?? knowledgeArticles.first,
    _ => findKnowledgeArticleById('sessions') ?? knowledgeArticles.first,
  };
}

KnowledgeArticle knowledgeArticleForPath(
  String path, {
  UserRole role = UserRole.owner,
}) {
  if (path.startsWith(RouterKeys.loungeAdminRooms)) {
    return knowledgeArticleForWorkflow(
      KnowledgeWorkflowContext.roomEditor,
      role: role,
    );
  }
  if (path.startsWith(RouterKeys.loungeAdminPricing)) {
    return knowledgeArticleForWorkflow(
      KnowledgeWorkflowContext.activityPricing,
      role: role,
    );
  }
  if (path.startsWith(RouterKeys.loungeAdminStaff)) {
    return knowledgeArticleForWorkflow(
      KnowledgeWorkflowContext.employeePermissions,
      role: role,
    );
  }
  if (path.startsWith(RouterKeys.loungeAdminShifts)) {
    return knowledgeArticleForWorkflow(
      KnowledgeWorkflowContext.shiftManagement,
      role: role,
    );
  }
  if (path.startsWith(RouterKeys.loungeAdminPayouts)) {
    return knowledgeArticleForWorkflow(
      KnowledgeWorkflowContext.cashCollection,
      role: role,
    );
  }
  if (path.startsWith(RouterKeys.loungeAdminOffline) ||
      path.startsWith(RouterKeys.loungeAdminSupport)) {
    return knowledgeArticleForWorkflow(
      KnowledgeWorkflowContext.errorRecovery,
      role: role,
    );
  }
  if (path.startsWith(RouterKeys.loungeAdminDashboard) ||
      path.startsWith(RouterKeys.loungeAdminLiveOps)) {
    return knowledgeArticleForWorkflow(
      KnowledgeWorkflowContext.liveOperations,
      role: role,
    );
  }
  return knowledgeArticleForWorkflow(
    KnowledgeWorkflowContext.reportsOverview,
    role: role,
  );
}

class ContextualKnowledgeButton extends StatelessWidget {
  const ContextualKnowledgeButton({
    super.key,
    this.workflow,
    this.role = UserRole.owner,
    this.openInSheet = false,
  });

  final KnowledgeWorkflowContext? workflow;
  final UserRole role;
  final bool openInSheet;

  String? _tryReadRouterPath(BuildContext context) {
    try {
      return GoRouterState.of(context).uri.path;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeWorkflow = workflow;
    if (activeWorkflow != null) {
      final article = knowledgeArticleForWorkflow(activeWorkflow, role: role);
      return IconButton(
        tooltip: AppStrings.knowledgeText('knowledge_context'),
        icon: const Icon(Icons.help_outline),
        onPressed: () => ContextualKnowledgeSheet.show(
          context,
          article: article,
          role: role,
        ),
      );
    }

    final path = _tryReadRouterPath(context);
    if (path == null ||
        !path.startsWith('/lounge-admin/') ||
        path == RouterKeys.loungeAdminKnowledge) {
      return const SizedBox.shrink();
    }

    return IconButton(
      tooltip: AppStrings.knowledgeText('knowledge_context'),
      icon: const Icon(Icons.help_outline),
      onPressed: () {
        if (openInSheet) {
          final article = knowledgeArticleForPath(path, role: role);
          ContextualKnowledgeSheet.show(
            context,
            article: article,
            role: role,
            onOpenFullCatalog: (selected) {
              context.go(
                Uri(
                  path: RouterKeys.loungeAdminKnowledge,
                  queryParameters: {
                    'topic': selected.topic,
                    'article': selected.id,
                  },
                ).toString(),
              );
            },
          );
          return;
        }
        context.go(
          Uri(
            path: RouterKeys.loungeAdminKnowledge,
            queryParameters: {'topic': knowledgeTopicForPath(path)},
          ).toString(),
        );
      },
    );
  }
}
