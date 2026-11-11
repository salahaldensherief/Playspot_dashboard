/// Classification of how a knowledge article's accuracy was verified.
enum KnowledgeVerificationStatus {
  /// Verified against both current source code and local runtime/test behavior.
  verifiedCurrentBehavior,

  /// Verified directly from Dashboard and backend contract source code.
  sourceReviewedOnly,

  /// Behavior is implemented, but screenshot/visual check needs refresh after UI redesign.
  requiresVisualValidation,

  /// Feature is gated, partial, or disabled by default (e.g., manual refund writes).
  incompleteFeature,

  /// Content requires update to match a newer workflow contract.
  outdatedNeedsUpdate,
}
