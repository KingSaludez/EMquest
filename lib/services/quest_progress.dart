import '../data/quest_content.dart';
import '../models/models.dart';
import 'store.dart';

/// A student's best attempt at one campaign week.
class QuestProgress {
  const QuestProgress({
    required this.week,
    required this.bestScore,
    required this.bestTotal,
  });

  final QuestWeek week;
  final int bestScore;
  final int bestTotal;

  bool get attempted => bestTotal > 0;

  double get fraction => bestTotal == 0 ? 0 : bestScore / bestTotal;

  bool get mastered => fraction >= QuestWeek.masteryTarget;

  String get scoreLabel => attempted
      ? '$bestScore/$bestTotal · ${(fraction * 100).round()}%'
      : 'Not attempted yet';
}

/// Builds the campaign state for one student from their saved attempts.
List<QuestProgress> questProgressFor(String studentId) {
  final entries = AppStore.instance.progressFor(studentId);
  return [
    for (final week in kQuestWeeks)
      _bestForWeek(
        week,
        entries.where((entry) => entry.activityId == week.id).toList(),
      ),
  ];
}

QuestProgress progressForWeek(String studentId, String weekId) {
  final week = kQuestWeeks.firstWhere((w) => w.id == weekId);
  final entries = AppStore.instance
      .progressFor(studentId)
      .where((entry) => entry.activityId == weekId)
      .toList();
  return _bestForWeek(week, entries);
}

QuestProgress _bestForWeek(QuestWeek week, List<ProgressEntry> entries) {
  if (entries.isEmpty) {
    return QuestProgress(week: week, bestScore: 0, bestTotal: 0);
  }
  var best = entries.first;
  for (final entry in entries.skip(1)) {
    if (entry.fraction > best.fraction) best = entry;
  }
  return QuestProgress(
    week: week,
    bestScore: best.score,
    bestTotal: best.total,
  );
}

/// Week 1 is always open; every later week needs the previous week at 80%.
bool questWeekUnlocked(List<QuestProgress> progress, int index) {
  if (index <= 0) return true;
  if (index >= progress.length) return false;
  return progress[index - 1].mastered;
}
