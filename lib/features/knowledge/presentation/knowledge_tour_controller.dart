import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../auth/domain/entities/user_entity.dart';
import '../domain/entities/knowledge_tour_step.dart';
import '../domain/knowledge_tours_catalog.dart';
import 'knowledge_tour_state.dart';

/// Controller for optional, safe, non-mutating interactive onboarding tours.
class KnowledgeTourController extends ValueNotifier<KnowledgeTourState> {
  KnowledgeTourController({SharedPreferences? preferences})
    : _preferences = preferences,
      super(const KnowledgeTourState());

  SharedPreferences? _preferences;

  static String storageKeyForTour(KnowledgeTourId tourId) =>
      'playspot_knowledge_tour_completed_${tourId.name}';

  Future<void> initialize() async {
    try {
      final prefs = _preferences ?? await SharedPreferences.getInstance();
      _preferences = prefs;
      final completed = <KnowledgeTourId>{};
      for (final tourId in KnowledgeTourId.values) {
        if (prefs.getBool(storageKeyForTour(tourId)) == true) {
          completed.add(tourId);
        }
      }
      value = value.copyWith(completedTours: completed);
    } catch (_) {
      // Safe fallback when local storage is unavailable in constrained environments.
    }
  }

  void startForRole(UserRole role) {
    final tourId = KnowledgeToursCatalog.tourIdForRole(role);
    value = value.copyWith(
      activeTourId: tourId,
      currentStepIndex: 0,
      isActive: true,
    );
  }

  void replayForRole(UserRole role) => startForRole(role);

  void nextStep() {
    if (!value.isActive) return;
    final steps = value.activeSteps;
    if (steps.isEmpty) return;
    if (value.currentStepIndex + 1 < steps.length) {
      value = value.copyWith(currentStepIndex: value.currentStepIndex + 1);
    } else {
      completeTour();
    }
  }

  void previousStep() {
    if (!value.isActive) return;
    if (value.currentStepIndex > 0) {
      value = value.copyWith(currentStepIndex: value.currentStepIndex - 1);
    }
  }

  Future<void> completeTour() async {
    final activeId = value.activeTourId;
    final updatedCompleted = <KnowledgeTourId>{
      ...value.completedTours,
      ?activeId,
    };
    value = value.copyWith(
      isActive: false,
      currentStepIndex: 0,
      completedTours: updatedCompleted,
    );
    if (activeId != null) {
      await _persistCompleted(activeId);
    }
  }

  Future<void> skipTour() => completeTour();

  void exitTour() {
    if (!value.isActive) return;
    value = value.copyWith(isActive: false);
  }

  Future<void> _persistCompleted(KnowledgeTourId tourId) async {
    try {
      final prefs = _preferences ?? await SharedPreferences.getInstance();
      _preferences = prefs;
      await prefs.setBool(storageKeyForTour(tourId), true);
    } catch (_) {
      // Ignore storage persistence errors safely.
    }
  }
}
