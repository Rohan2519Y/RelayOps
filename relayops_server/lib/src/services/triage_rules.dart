import '../generated/protocol.dart';
import '../seed/keywords.dart';

typedef TriageResult = ({
  String categoryKey,
  Priority priority,
  List<String> requiredSkills,
  String summary,
});

const fallbackCategory = 'general';
const summaryLength = 120;

/// Sorts a report by fixed rules, so every decision can be explained.
///
/// The category with the most whole-word matches wins, a tie goes to the
/// higher default priority, and no match means general. The priority is the
/// category's default, raised to critical by any life-safety word.
TriageResult triageText(String text, List<Category> categories) {
  Category? best;
  var bestHits = 0;
  for (final category in categories) {
    final hits = _countMatches(text, categoryKeywords[category.key] ?? []);
    if (hits == 0) continue;
    if (hits > bestHits ||
        (hits == bestHits &&
            category.defaultPriority.index > best!.defaultPriority.index)) {
      best = category;
      bestHits = hits;
    }
  }
  best ??= categories.where((c) => c.key == fallbackCategory).firstOrNull;

  final oneLine = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  return (
    categoryKey: best?.key ?? fallbackCategory,
    priority: _countMatches(text, lifeSafetyWords) > 0
        ? Priority.critical
        : best?.defaultPriority ?? Priority.low,
    requiredSkills: best?.defaultSkills ?? [],
    summary: oneLine.length > summaryLength
        ? '${oneLine.substring(0, summaryLength - 1)}…'
        : oneLine,
  );
}

int _countMatches(String text, List<String> words) {
  if (words.isEmpty) return 0;
  final pattern = words.map(RegExp.escape).join('|');
  return RegExp(
    '\\b(?:$pattern)\\b',
    caseSensitive: false,
  ).allMatches(text).length;
}
