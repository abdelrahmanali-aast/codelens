import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../utils/formatters.dart';

/// Donut chart of languages with a percentage legend.
class LanguageChart extends StatelessWidget {
  const LanguageChart({super.key, required this.bytes, this.height = 220});

  final Map<String, int> bytes;
  final double height;

  @override
  Widget build(BuildContext context) {
    final slices = languagePercentages(bytes);
    return Column(
      children: [
        SizedBox(
          height: height,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: height * 0.27,
              sections: [
                for (final slice in slices)
                  PieChartSectionData(
                    value: slice.value,
                    color: languageColor(slice.key),
                    radius: height * 0.18,
                    showTitle: false,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        LanguageLegend(bytes: bytes),
      ],
    );
  }
}

class LanguageLegend extends StatelessWidget {
  const LanguageLegend({super.key, required this.bytes});

  final Map<String, int> bytes;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [
        for (final slice in languagePercentages(bytes))
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 5,
                backgroundColor: languageColor(slice.key),
              ),
              const SizedBox(width: 6),
              Text('${slice.key}  ${slice.value.toStringAsFixed(1)}%'),
            ],
          ),
      ],
    );
  }
}
