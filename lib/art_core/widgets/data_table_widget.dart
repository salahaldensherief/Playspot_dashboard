import 'package:flutter/material.dart';
import '../theme/play_spot_theme.dart';

class DataTableWidget extends StatelessWidget {
  final List<String> columns;
  final List<DataRow> rows;
  final Widget Function(BuildContext context, int index)? mobileCardBuilder;

  const DataTableWidget({
    super.key,
    required this.columns,
    required this.rows,
    this.mobileCardBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        if (availableWidth >= 1000 * scale || rows.isEmpty) {
          return _DesktopDataTable(columns: columns, rows: rows);
        }

        final twoColumns = availableWidth >= 680 * scale;
        final cardWidth = twoColumns
            ? (availableWidth - 12) / 2
            : availableWidth;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (var index = 0; index < rows.length; index++)
              SizedBox(
                width: cardWidth,
                child:
                    mobileCardBuilder?.call(context, index) ??
                    _buildDefaultCard(context, index),
              ),
          ],
        );
      },
    );
  }

  Widget _buildDefaultCard(BuildContext context, int index) {
    final colors = PlaySpotColors.of(context);
    final row = rows[index];
    final cellCount = row.cells.length < columns.length
        ? row.cells.length
        : columns.length;

    final card = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            columns.first,
            style: TextStyle(
              color: colors.inkMuted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          DefaultTextStyle.merge(
            style: TextStyle(
              color: colors.ink,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
            child: row.cells.first.child,
          ),
          if (cellCount > 1) ...[
            Divider(height: 24, color: colors.border),
            for (var cellIndex = 1; cellIndex < cellCount; cellIndex++)
              Padding(
                padding: EdgeInsets.only(
                  bottom: cellIndex == cellCount - 1 ? 0 : 12,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 104,
                      child: Text(
                        columns[cellIndex],
                        style: TextStyle(
                          color: colors.inkSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: row.cells[cellIndex].child,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );

    if (row.onSelectChanged == null) return card;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => row.onSelectChanged!(true),
        child: card,
      ),
    );
  }
}

class _DesktopDataTable extends StatefulWidget {
  final List<String> columns;
  final List<DataRow> rows;

  const _DesktopDataTable({required this.columns, required this.rows});

  @override
  State<_DesktopDataTable> createState() => _DesktopDataTableState();
}

class _DesktopDataTableState extends State<_DesktopDataTable> {
  final ScrollController _horizontalController = ScrollController();

  @override
  void dispose() {
    _horizontalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = PlaySpotColors.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;

        return Container(
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: colors.border),
          ),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: colors.border),
            child: Scrollbar(
              controller: _horizontalController,
              thumbVisibility: true,
              trackVisibility: true,
              interactive: true,
              child: SingleChildScrollView(
                controller: _horizontalController,
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: availableWidth),
                  child: DataTable(
                    showCheckboxColumn: false,
                    headingRowColor: WidgetStateProperty.all(
                      colors.surfaceSunken,
                    ),
                    dataRowColor: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.hovered)) {
                        return colors.surfaceSunken;
                      }
                      return Colors.transparent;
                    }),
                    dividerThickness: 0.7,
                    horizontalMargin: 20,
                    columnSpacing: 28,
                    headingRowHeight: 52,
                    dataRowMinHeight: 58,
                    dataRowMaxHeight: 84,
                    columns: widget.columns
                        .map(
                          (col) => DataColumn(
                            label: Text(
                              col,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colors.ink,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    rows: widget.rows,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
