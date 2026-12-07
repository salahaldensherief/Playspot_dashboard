import 'package:equatable/equatable.dart';

/// Identifier for role-specific interactive guided tours.
enum KnowledgeTourId { ownerTour, cashierTour }

/// Single step in an optional, non-mutating interactive guided tour.
class KnowledgeTourStep extends Equatable {
  const KnowledgeTourStep({
    required this.id,
    required this.tourId,
    required this.stepNumber,
    required this.titleKey,
    required this.descriptionKey,
    required this.safetyNoteKey,
    required this.relatedArticleId,
    required this.targetRoute,
    this.anchorId,
    this.requiredPermission,
  });

  final String id;
  final KnowledgeTourId tourId;
  final int stepNumber;
  final String titleKey;
  final String descriptionKey;
  final String safetyNoteKey;
  final String relatedArticleId;
  final String targetRoute;
  final String? anchorId;
  final String? requiredPermission;

  @override
  List<Object?> get props => [
    id,
    tourId,
    stepNumber,
    titleKey,
    descriptionKey,
    safetyNoteKey,
    relatedArticleId,
    targetRoute,
    anchorId,
    requiredPermission,
  ];
}
