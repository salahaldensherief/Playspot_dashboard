import 'package:flutter/material.dart';
import '../../../../art_core/app_strings.dart';
import '../../../categories/domain/entities/activity_type_entity.dart';

/// Filters the catalogue without removing assignments hidden by the search.
class RoomActivitySelector extends StatefulWidget {
  final List<ActivityTypeEntity> activities;
  final List<String> selectedIds;
  final void Function(String id, bool selected) onChanged;
  final void Function(ActivityTypeEntity)? onEdit;

  const RoomActivitySelector({
    super.key,
    required this.activities,
    required this.selectedIds,
    required this.onChanged,
    this.onEdit,
  });

  @override
  State<RoomActivitySelector> createState() => _RoomActivitySelectorState();
}

class _RoomActivitySelectorState extends State<RoomActivitySelector> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final visible = widget.activities.where(
      (activity) => '${activity.label} ${activity.name} ${activity.category}'
          .toLowerCase()
          .contains(_query),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          decoration: InputDecoration(
            labelText: AppStrings.searchHint,
            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: (value) =>
              setState(() => _query = value.trim().toLowerCase()),
        ),
        const SizedBox(height: 8),
        if (visible.isEmpty)
          Text(AppStrings.noResultsMatching.replaceFirst('{}', _query))
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: visible
                .map(
                  (activity) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FilterChip(
                        label: Text(activity.label),
                        selected: widget.selectedIds.contains(activity.id),
                        onSelected: (value) =>
                            widget.onChanged(activity.id, value),
                      ),
                      if (activity.loungeId != null && widget.onEdit != null)
                        IconButton(
                          tooltip: AppStrings.editActivity,
                          onPressed: () => widget.onEdit!(activity),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                        ),
                    ],
                  ),
                )
                .toList(),
          ),
      ],
    );
  }
}
