import '../../../core/router/router_keys.dart';
import '../../auth/domain/entities/user_entity.dart';
import 'entities/knowledge_tour_step.dart';

/// Catalog of safe, non-mutating interactive guided tours for Owners and Cashiers.
class KnowledgeToursCatalog {
  const KnowledgeToursCatalog._();

  static KnowledgeTourId tourIdForRole(UserRole role) {
    if (role == UserRole.owner ||
        role == UserRole.manager ||
        role == UserRole.superAdmin) {
      return KnowledgeTourId.ownerTour;
    }
    return KnowledgeTourId.cashierTour;
  }

  static List<KnowledgeTourStep> stepsForRole(UserRole role) {
    return switch (tourIdForRole(role)) {
      KnowledgeTourId.ownerTour => ownerTourSteps,
      KnowledgeTourId.cashierTour => cashierTourSteps,
    };
  }

  static const List<KnowledgeTourStep> ownerTourSteps = [
    KnowledgeTourStep(
      id: 'owner_navigation',
      tourId: KnowledgeTourId.ownerTour,
      stepNumber: 1,
      titleKey: 'knowledge_tour_owner_1_title',
      descriptionKey: 'knowledge_tour_owner_1_desc',
      safetyNoteKey: 'knowledge_tour_safety_notice',
      relatedArticleId: 'branches',
      targetRoute: RouterKeys.loungeAdminDashboard,
      anchorId: 'tour_anchor_sidebar_nav',
    ),
    KnowledgeTourStep(
      id: 'owner_branch_context',
      tourId: KnowledgeTourId.ownerTour,
      stepNumber: 2,
      titleKey: 'knowledge_tour_owner_2_title',
      descriptionKey: 'knowledge_tour_owner_2_desc',
      safetyNoteKey: 'knowledge_tour_safety_notice',
      relatedArticleId: 'branches',
      targetRoute: RouterKeys.loungeAdminDashboard,
      anchorId: 'tour_anchor_branch_switcher',
    ),
    KnowledgeTourStep(
      id: 'owner_rooms',
      tourId: KnowledgeTourId.ownerTour,
      stepNumber: 3,
      titleKey: 'knowledge_tour_owner_3_title',
      descriptionKey: 'knowledge_tour_owner_3_desc',
      safetyNoteKey: 'knowledge_tour_safety_notice',
      relatedArticleId: 'rooms',
      targetRoute: RouterKeys.loungeAdminRooms,
      anchorId: 'tour_anchor_rooms_section',
      requiredPermission: 'rooms_manage',
    ),
    KnowledgeTourStep(
      id: 'owner_activities',
      tourId: KnowledgeTourId.ownerTour,
      stepNumber: 4,
      titleKey: 'knowledge_tour_owner_4_title',
      descriptionKey: 'knowledge_tour_owner_4_desc',
      safetyNoteKey: 'knowledge_tour_safety_notice',
      relatedArticleId: 'pricing',
      targetRoute: RouterKeys.loungeAdminRooms,
      anchorId: 'tour_anchor_activities_section',
      requiredPermission: 'rooms_manage',
    ),
    KnowledgeTourStep(
      id: 'owner_pricing',
      tourId: KnowledgeTourId.ownerTour,
      stepNumber: 5,
      titleKey: 'knowledge_tour_owner_5_title',
      descriptionKey: 'knowledge_tour_owner_5_desc',
      safetyNoteKey: 'knowledge_tour_safety_notice',
      relatedArticleId: 'pricing',
      targetRoute: RouterKeys.loungeAdminPricing,
      anchorId: 'tour_anchor_pricing_section',
      requiredPermission: 'pricing_manage',
    ),
    KnowledgeTourStep(
      id: 'owner_employees',
      tourId: KnowledgeTourId.ownerTour,
      stepNumber: 6,
      titleKey: 'knowledge_tour_owner_6_title',
      descriptionKey: 'knowledge_tour_owner_6_desc',
      safetyNoteKey: 'knowledge_tour_safety_notice',
      relatedArticleId: 'permissions',
      targetRoute: RouterKeys.loungeAdminStaff,
      anchorId: 'tour_anchor_staff_section',
      requiredPermission: 'staff_management',
    ),
    KnowledgeTourStep(
      id: 'owner_reports',
      tourId: KnowledgeTourId.ownerTour,
      stepNumber: 7,
      titleKey: 'knowledge_tour_owner_7_title',
      descriptionKey: 'knowledge_tour_owner_7_desc',
      safetyNoteKey: 'knowledge_tour_safety_notice',
      relatedArticleId: 'bookings',
      targetRoute: RouterKeys.loungeAdminReports,
      anchorId: 'tour_anchor_reports_section',
      requiredPermission: 'reports_view',
    ),
    KnowledgeTourStep(
      id: 'owner_knowledge_catalog',
      tourId: KnowledgeTourId.ownerTour,
      stepNumber: 8,
      titleKey: 'knowledge_tour_owner_8_title',
      descriptionKey: 'knowledge_tour_owner_8_desc',
      safetyNoteKey: 'knowledge_tour_safety_notice',
      relatedArticleId: 'recovery',
      targetRoute: RouterKeys.loungeAdminKnowledge,
      anchorId: 'tour_anchor_knowledge_search',
    ),
  ];

  static const List<KnowledgeTourStep> cashierTourSteps = [
    KnowledgeTourStep(
      id: 'cashier_live_ops',
      tourId: KnowledgeTourId.cashierTour,
      stepNumber: 1,
      titleKey: 'knowledge_tour_cashier_1_title',
      descriptionKey: 'knowledge_tour_cashier_1_desc',
      safetyNoteKey: 'knowledge_tour_safety_notice',
      relatedArticleId: 'sessions',
      targetRoute: RouterKeys.loungeAdminLiveOps,
      anchorId: 'tour_anchor_live_ops',
      requiredPermission: 'bookings_view',
    ),
    KnowledgeTourStep(
      id: 'cashier_room_statuses',
      tourId: KnowledgeTourId.cashierTour,
      stepNumber: 2,
      titleKey: 'knowledge_tour_cashier_2_title',
      descriptionKey: 'knowledge_tour_cashier_2_desc',
      safetyNoteKey: 'knowledge_tour_safety_notice',
      relatedArticleId: 'sessions',
      targetRoute: RouterKeys.loungeAdminLiveOps,
      anchorId: 'tour_anchor_room_occupancy',
      requiredPermission: 'bookings_view',
    ),
    KnowledgeTourStep(
      id: 'cashier_manage_session',
      tourId: KnowledgeTourId.cashierTour,
      stepNumber: 3,
      titleKey: 'knowledge_tour_cashier_3_title',
      descriptionKey: 'knowledge_tour_cashier_3_desc',
      safetyNoteKey: 'knowledge_tour_safety_notice',
      relatedArticleId: 'sessions',
      targetRoute: RouterKeys.loungeAdminLiveOps,
      anchorId: 'tour_anchor_manage_session',
      requiredPermission: 'sessions_control',
    ),
    KnowledgeTourStep(
      id: 'cashier_manual_booking',
      tourId: KnowledgeTourId.cashierTour,
      stepNumber: 4,
      titleKey: 'knowledge_tour_cashier_4_title',
      descriptionKey: 'knowledge_tour_cashier_4_desc',
      safetyNoteKey: 'knowledge_tour_safety_notice',
      relatedArticleId: 'manual',
      targetRoute: RouterKeys.loungeAdminLiveOps,
      anchorId: 'tour_anchor_manual_booking',
      requiredPermission: 'bookings_manage',
    ),
    KnowledgeTourStep(
      id: 'cashier_active_shift',
      tourId: KnowledgeTourId.cashierTour,
      stepNumber: 5,
      titleKey: 'knowledge_tour_cashier_5_title',
      descriptionKey: 'knowledge_tour_cashier_5_desc',
      safetyNoteKey: 'knowledge_tour_safety_notice',
      relatedArticleId: 'shifts',
      targetRoute: RouterKeys.loungeAdminLiveOps,
      anchorId: 'tour_anchor_shift_indicator',
      requiredPermission: 'shift_start',
    ),
    KnowledgeTourStep(
      id: 'cashier_collection_entry',
      tourId: KnowledgeTourId.cashierTour,
      stepNumber: 6,
      titleKey: 'knowledge_tour_cashier_6_title',
      descriptionKey: 'knowledge_tour_cashier_6_desc',
      safetyNoteKey: 'knowledge_tour_safety_notice',
      relatedArticleId: 'collection',
      targetRoute: RouterKeys.loungeAdminLiveOps,
      anchorId: 'tour_anchor_collection_action',
      requiredPermission: 'pos_checkout',
    ),
    KnowledgeTourStep(
      id: 'cashier_receipts_and_proof',
      tourId: KnowledgeTourId.cashierTour,
      stepNumber: 7,
      titleKey: 'knowledge_tour_cashier_7_title',
      descriptionKey: 'knowledge_tour_cashier_7_desc',
      safetyNoteKey: 'knowledge_tour_safety_notice',
      relatedArticleId: 'proof',
      targetRoute: RouterKeys.loungeAdminLiveOps,
      anchorId: 'tour_anchor_receipts_verification',
      requiredPermission: 'pos_checkout',
    ),
    KnowledgeTourStep(
      id: 'cashier_knowledge_catalog',
      tourId: KnowledgeTourId.cashierTour,
      stepNumber: 8,
      titleKey: 'knowledge_tour_cashier_8_title',
      descriptionKey: 'knowledge_tour_cashier_8_desc',
      safetyNoteKey: 'knowledge_tour_safety_notice',
      relatedArticleId: 'recovery',
      targetRoute: RouterKeys.loungeAdminKnowledge,
      anchorId: 'tour_anchor_knowledge_search',
    ),
  ];
}
