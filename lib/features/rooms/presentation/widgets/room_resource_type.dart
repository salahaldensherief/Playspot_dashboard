/// Preserve a room's device when editing the activities it can host.
String roomResourceTypeForSave(String? existingType, Set<String> categories) {
  if (existingType != null && existingType.trim().isNotEmpty) {
    return existingType;
  }
  if (categories.isEmpty) return 'other';
  return categories.length == 1 ? categories.first : 'mixed';
}

/// Existing equipment requirements must not be removed by activity selection.
bool roomRequiresEquipment(bool? existingRequirement, bool activityRequires) {
  return existingRequirement == true || activityRequires;
}

/// Existing pricing choices must not be rewritten by activity selection.
bool roomUsesMultiRate(
  String? existingPricingModel,
  bool activityUsesMultiRate,
) {
  return existingPricingModel == 'single_multi_hour' || activityUsesMultiRate;
}

String roomPricingModelForSave(String? existingModel, String inferredModel) {
  return existingModel != null && existingModel.trim().isNotEmpty
      ? existingModel
      : inferredModel;
}
