/// Preserve a room's device when editing the activities it can host.
String roomResourceTypeForSave(String? existingType, Set<String> categories) {
  if (existingType != null && existingType.trim().isNotEmpty) {
    return existingType;
  }
  return categories.length == 1 ? categories.first : 'mixed';
}
