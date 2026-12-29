import '../app_info.dart';
import 'formatters.dart';

/// Builds the plain-text summary shared from the workout-complete screen.
///
/// Respects the profile privacy switches:
/// * [includeStats] (Settings → Include stats in shares) adds time, calories
///   and XP to the message.
/// * [privateProfile] (Settings → Private profile) keeps the user's name off
///   any shared surface.
String buildWorkoutShareText({
  required String workoutTitle,
  required bool finishedAll,
  required int durationSeconds,
  required int setsCompleted,
  required int totalSets,
  required int xpEarned,
  required int caloriesEstimate,
  required bool includeStats,
  required bool privateProfile,
  required String displayName,
}) {
  final lines = <String>[];
  if (finishedAll) {
    lines.add('Just finished $workoutTitle on ${AppInfo.name}');
  } else {
    lines.add('Banked $setsCompleted of $totalSets sets of $workoutTitle on ${AppInfo.name}');
  }
  if (includeStats) {
    lines.add('${formatClock(durationSeconds)} trained · ~$caloriesEstimate kcal · +$xpEarned XP');
  }
  if (!privateProfile && displayName.trim().isNotEmpty) {
    lines.add('— ${displayName.trim()}');
  }
  lines.add('Train with me on ${AppInfo.name}: ${AppInfo.playStoreUrl}');
  return lines.join('\n');
}

/// Builds a short progress summary shared from the Profile screen.
String buildProfileShareText({
  required int level,
  required String levelTitle,
  required int totalWorkouts,
  required int currentStreak,
  required int totalMinutes,
  required bool includeStats,
  required bool privateProfile,
  required String displayName,
}) {
  final lines = <String>['I\'m Level $level ($levelTitle) on ${AppInfo.name}'];
  if (includeStats) {
    lines.add('$totalWorkouts workouts · $currentStreak-day streak · ${formatNumber(totalMinutes)} active minutes');
  }
  if (!privateProfile && displayName.trim().isNotEmpty) {
    lines.add('— ${displayName.trim()}');
  }
  lines.add('Train with me on ${AppInfo.name}: ${AppInfo.playStoreUrl}');
  return lines.join('\n');
}
