import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../art_core/app_strings.dart';
import '../../../core/router/router_keys.dart';

String knowledgeTopicForPath(String path) {
  if (path.startsWith(RouterKeys.loungeAdminRooms)) return 'rooms';
  if (path.startsWith(RouterKeys.loungeAdminPricing)) return 'pricing';
  if (path.startsWith(RouterKeys.loungeAdminStaff)) return 'permissions';
  if (path.startsWith(RouterKeys.loungeAdminShifts)) return 'shifts';
  if (path.startsWith(RouterKeys.loungeAdminDashboard) ||
      path.startsWith(RouterKeys.loungeAdminLiveOps)) {
    return 'sessions';
  }
  return 'bookings';
}

class ContextualKnowledgeButton extends StatelessWidget {
  const ContextualKnowledgeButton({super.key});
  @override
  Widget build(BuildContext context) {
    final path = GoRouterState.of(context).uri.path;
    if (!path.startsWith('/lounge-admin/') ||
        path == RouterKeys.loungeAdminKnowledge) {
      return const SizedBox.shrink();
    }
    return IconButton(
      tooltip: AppStrings.knowledgeText('knowledge_context'),
      icon: const Icon(Icons.help_outline),
      onPressed: () => context.go(
        Uri(
          path: RouterKeys.loungeAdminKnowledge,
          queryParameters: {'topic': knowledgeTopicForPath(path)},
        ).toString(),
      ),
    );
  }
}
