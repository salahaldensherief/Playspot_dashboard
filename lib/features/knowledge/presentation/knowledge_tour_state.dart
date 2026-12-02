import 'package:equatable/equatable.dart';
import '../domain/entities/knowledge_tour_step.dart';
import '../domain/knowledge_tours_catalog.dart';

/// Immutable state for the interactive non-mutating onboarding tour.
class KnowledgeTourState extends Equatable {
  const KnowledgeTourState({
    this.activeTourId,
    this.currentStepIndex = 0,
    this.completedTours = const {},
    this.isActive = false,
  });

  final KnowledgeTourId? activeTourId;
  final int currentStepIndex;
  final Set<KnowledgeTourId> completedTours;
  final bool isActive;

  List<KnowledgeTourStep> get activeSteps {
    final id = activeTourId;
    if (id == null) return const [];
    return switch (id) {
      KnowledgeTourId.ownerTour => KnowledgeToursCatalog.ownerTourSteps,
      KnowledgeTourId.cashierTour => KnowledgeToursCatalog.cashierTourSteps,
    };
  }

  KnowledgeTourStep? get currentStep {
    final steps = activeSteps;
    if (!isActive ||
        steps.isEmpty ||
        currentStepIndex < 0 ||
        currentStepIndex >= steps.length) {
      return null;
    }
    return steps[currentStepIndex];
  }

  bool get isFirstStep => currentStepIndex <= 0;

  bool get isLastStep {
    final steps = activeSteps;
    return steps.isEmpty || currentStepIndex >= steps.length - 1;
  }

  bool isCompleted(KnowledgeTourId tourId) => completedTours.contains(tourId);

  KnowledgeTourState copyWith({
    KnowledgeTourId? activeTourId,
    int? currentStepIndex,
    Set<KnowledgeTourId>? completedTours,
    bool? isActive,
  }) {
    return KnowledgeTourState(
      activeTourId: activeTourId ?? this.activeTourId,
      currentStepIndex: currentStepIndex ?? this.currentStepIndex,
      completedTours: completedTours ?? this.completedTours,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [
    activeTourId,
    currentStepIndex,
    completedTours,
    isActive,
  ];
}
