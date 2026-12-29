import '../../data/models/achievement.dart';
import '../../data/models/saved_state.dart';
import '../../data/models/user_profile.dart';
import '../../data/models/workout_session.dart';
import '../../data/seed/seed_gamification.dart';
import 'stats.dart';

/// XP granted for completing onboarding.
const int kWelcomeXp = 120;

class LevelInfo {
  const LevelInfo({
    required this.level,
    required this.title,
    required this.totalXp,
    required this.xpIntoLevel,
    required this.xpForLevel,
  });

  final int level;
  final String title;
  final int totalXp;
  final int xpIntoLevel;
  final int xpForLevel;

  double get progress => xpForLevel <= 0 ? 1 : (xpIntoLevel / xpForLevel).clamp(0.0, 1.0);
  int get xpToNext => (xpForLevel - xpIntoLevel).clamp(0, xpForLevel);
}

/// Cumulative XP needed to *reach* [level]. Level 1 starts at 0.
int xpThresholdForLevel(int level) {
  final l = level < 1 ? 1 : level;
  return 300 * (l - 1) * l ~/ 2;
}

LevelInfo levelFromXp(int xp) {
  final safeXp = xp < 0 ? 0 : xp;
  var level = 1;
  while (xpThresholdForLevel(level + 1) <= safeXp && level < 99) {
    level++;
  }
  const titles = [
    'Rookie',
    'Contender',
    'Athlete',
    'Challenger',
    'Vanguard',
    'Elite',
    'Master',
    'Legend',
  ];
  final title = titles[(level - 1).clamp(0, titles.length - 1)];
  final base = xpThresholdForLevel(level);
  final next = xpThresholdForLevel(level + 1);
  return LevelInfo(
    level: level,
    title: title,
    totalXp: safeXp,
    xpIntoLevel: safeXp - base,
    xpForLevel: next - base,
  );
}

int totalXpFor({required List<WorkoutSession> sessions, required SavedState saved}) {
  var xp = saved.bonusXp;
  for (final s in sessions) {
    xp += s.xpEarned;
  }
  return xp;
}

String weekKeyFor(DateTime d) => dayKey(startOfWeek(d));

class MetricContext {
  const MetricContext({
    required this.stats,
    required this.saved,
    required this.profile,
    required this.sessions,
    required this.totalXp,
    required this.bodyEntryCount,
  });

  final FitnessStats stats;
  final SavedState saved;
  final UserProfile profile;
  final List<WorkoutSession> sessions;
  final int totalXp;
  final int bodyEntryCount;
}

double metricValue(AchievementMetric metric, MetricContext ctx) {
  switch (metric) {
    case AchievementMetric.totalWorkouts:
      return ctx.stats.totalWorkouts.toDouble();
    case AchievementMetric.currentStreak:
      return ctx.stats.currentStreak.toDouble();
    case AchievementMetric.totalCalories:
      return ctx.stats.totalCalories.toDouble();
    case AchievementMetric.totalMinutes:
      return ctx.stats.totalMinutes.toDouble();
    case AchievementMetric.totalXp:
      return ctx.totalXp.toDouble();
    case AchievementMetric.workoutsThisWeek:
      return ctx.stats.sessionsThisWeek.toDouble();
    case AchievementMetric.customWorkouts:
      return ctx.saved.customWorkouts.length.toDouble();
    case AchievementMetric.bodyCheckIns:
      return ctx.bodyEntryCount.toDouble();
    case AchievementMetric.earlyBirdSessions:
      return ctx.sessions.where((s) => s.completedAt.hour < 8).length.toDouble();
    case AchievementMetric.categoryVariety:
      return ctx.sessions.map((s) => s.category).toSet().length.toDouble();
    case AchievementMetric.personalRecords:
      return ctx.saved.prs.length.toDouble();
    case AchievementMetric.strengthSessions:
      return ctx.stats.weeklyStrengthSessions.toDouble();
    case AchievementMetric.activeDaysThisWeek:
      return ctx.stats.activeDaysThisWeek.toDouble();
    case AchievementMetric.weeklyMinutes:
      return ctx.stats.weeklyMinutes.toDouble();
    case AchievementMetric.weeklyCalories:
      return ctx.stats.weeklyCalories.toDouble();
  }
}

List<AchievementStatus> evaluateAchievements(MetricContext ctx) {
  return [
    for (final def in achievementDefs)
      AchievementStatus(
        def: def,
        current: metricValue(def.metric, ctx),
        unlockedAt: ctx.saved.unlockedAchievements[def.id],
      ),
  ];
}

List<WeeklyChallengeStatus> evaluateChallenges(MetricContext ctx, {DateTime? reference}) {
  final weekKey = weekKeyFor(reference ?? DateTime.now());
  return [
    for (final def in weeklyChallengeDefs)
      WeeklyChallengeStatus(
        def: def,
        current: metricValue(def.metric, ctx),
        claimed: ctx.saved.claimedChallenges.contains('$weekKey:${def.id}'),
        weekKey: weekKey,
      ),
  ];
}

/// Returns achievements that satisfy their threshold but have not been
/// recorded yet, along with the XP reward they grant.
({List<AchievementDef> newlyUnlocked, int bonusXp}) pendingUnlocks(MetricContext ctx) {
  final unlocked = <AchievementDef>[];
  var bonus = 0;
  for (final def in achievementDefs) {
    if (ctx.saved.unlockedAchievements.containsKey(def.id)) continue;
    if (metricValue(def.metric, ctx) >= def.threshold) {
      unlocked.add(def);
      bonus += def.xp;
    }
  }
  return (newlyUnlocked: unlocked, bonusXp: bonus);
}
