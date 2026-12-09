/// fold_detail_sheet.dart – expandable per-fold or per-view ensemble details.
library;

import 'package:flutter/material.dart';

class FoldDetailSheet extends StatelessWidget {
  final String title;
  final List<double> foldVals;
  final List<double> foldProbs;
  final String unit;
  final String probLabel;

  const FoldDetailSheet({
    super.key,
    required this.title,
    required this.foldVals,
    required this.foldProbs,
    required this.unit,
    required this.probLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasValues = foldVals.isNotEmpty;
    final rowCount = hasValues ? foldVals.length : foldProbs.length;
    final rowPrefix = hasValues ? 'Fold' : 'View';

    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 8),
      title: Text(
        '${hasValues ? "Per-Fold" : "Per-View"} Details – $title',
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: Colors.grey[700],
        ),
      ),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: 24,
            headingRowHeight: 36,
            dataRowMinHeight: 32,
            dataRowMaxHeight: 40,
            columns: [
              DataColumn(label: Text(rowPrefix)),
              if (hasValues) DataColumn(label: Text('Value ($unit)')),
              DataColumn(label: Text('P($probLabel)')),
            ],
            rows: List.generate(rowCount, (i) {
              return DataRow(cells: [
                DataCell(Text('$rowPrefix ${i + 1}')),
                if (hasValues) DataCell(Text(foldVals[i].toStringAsFixed(3))),
                DataCell(Text('${(foldProbs[i] * 100).toStringAsFixed(1)}%')),
              ]);
            }),
          ),
        ),
      ],
    );
  }
}
