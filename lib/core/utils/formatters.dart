import 'package:flutter/material.dart';

/// 950 -> "950", 1500 -> "1.5k", 2300000 -> "2.3M".
String compactNumber(int n) {
  String short(double v) => v.toStringAsFixed(1).replaceAll('.0', '');
  if (n >= 1000000) return '${short(n / 1000000)}M';
  if (n >= 1000) return '${short(n / 1000)}k';
  return '$n';
}

/// The colors GitHub uses for popular languages.
const _languageColors = <String, Color>{
  'Dart': Color(0xFF00B4AB),
  'JavaScript': Color(0xFFF1E05A),
  'TypeScript': Color(0xFF3178C6),
  'Python': Color(0xFF3572A5),
  'Java': Color(0xFFB07219),
  'Kotlin': Color(0xFFA97BFF),
  'Swift': Color(0xFFF05138),
  'C': Color(0xFF8A8F98),
  'C++': Color(0xFFF34B7D),
  'C#': Color(0xFF178600),
  'Go': Color(0xFF00ADD8),
  'Rust': Color(0xFFDEA584),
  'PHP': Color(0xFF7A86B8),
  'Ruby': Color(0xFFCC342D),
  'HTML': Color(0xFFE34C26),
  'CSS': Color(0xFF8A63D2),
  'Shell': Color(0xFF89E051),
  'Other': Color(0xFF8B949E),
};

Color languageColor(String language) =>
    _languageColors[language] ??
    HSLColor.fromAHSL(
      1,
      (language.hashCode % 360).toDouble(),
      0.55,
      0.55,
    ).toColor();

/// Turns byte counts into percentages, largest first. Small languages are
/// grouped into "Other" so the chart stays readable.
List<MapEntry<String, double>> languagePercentages(
  Map<String, int> bytes, {
  int maxSlices = 6,
}) {
  final total = bytes.values.fold<int>(0, (sum, v) => sum + v);
  if (total == 0) return const [];
  final sorted = bytes.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final result = [
    for (final e in sorted.take(maxSlices))
      MapEntry(e.key, e.value * 100 / total),
  ];
  final rest = sorted.skip(maxSlices).fold<int>(0, (sum, e) => sum + e.value);
  if (rest > 0) result.add(MapEntry('Other', rest * 100 / total));
  return result;
}

/// GitHub usernames: letters, digits and hyphens, up to 39 characters.
bool isValidGitHubUsername(String name) =>
    RegExp(r'^[A-Za-z0-9](?:[A-Za-z0-9-]{0,38})$').hasMatch(name);
