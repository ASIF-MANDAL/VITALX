import 'package:flutter_test/flutter_test.dart';
import 'package:vitalx/core/app_info.dart';
import 'package:vitalx/core/utils/share.dart';
import 'package:vitalx/data/guides/exercise_guides.dart';
import 'package:vitalx/data/legal/legal_docs.dart';
import 'package:vitalx/data/seed/seed_exercises.dart';

final RegExp _youtubeId = RegExp(r'^[A-Za-z0-9_-]{11}$');

void main() {
  group('exercise learning resources', () {
    test('every seed exercise has a curated YouTube tutorial', () {
      expect(seedExercises, hasLength(62));
      expect(curatedExerciseVideos, hasLength(seedExercises.length));
      for (final exercise in seedExercises) {
        final video = curatedExerciseVideos[exercise.id];
        expect(video, isNotNull, reason: '${exercise.id} is missing a curated video');
        expect(video!.videoId, matches(_youtubeId), reason: exercise.id);
        expect(video.title.trim(), isNotEmpty, reason: exercise.id);
        expect(video.channel.trim(), isNotEmpty, reason: exercise.id);
        expect(video.watchUrl, 'https://www.youtube.com/watch?v=${video.videoId}');
      }
      expect(curatedExerciseVideos.keys.toSet(), seedExercises.map((e) => e.id).toSet());
    });

    test('guideForExercise exposes video, more-videos and written-guide links', () {
      final guide = guideForExercise('gobletSquat', 'Goblet Squat');
      expect(guide.exerciseId, 'gobletSquat');
      expect(guide.exerciseName, 'Goblet Squat');
      expect(guide.video, isNotNull);

      for (final url in [guide.video!.watchUrl, guide.moreVideosUrl, guide.writtenGuideUrl]) {
        final uri = Uri.parse(url);
        expect(uri.scheme, 'https', reason: url);
        expect(uri.host, isNotEmpty, reason: url);
      }
      expect(guide.moreVideosUrl, startsWith('https://www.youtube.com/results?search_query='));
      expect(guide.moreVideosUrl, contains('Goblet+Squat'));
      expect(guide.writtenGuideUrl, startsWith('https://www.google.com/search?q='));
    });

    test('unknown exercises still get search links but no curated video', () {
      final guide = guideForExercise('notAnExercise', 'Mystery Move');
      expect(guide.video, isNull);
      expect(guide.moreVideosUrl, contains('Mystery+Move'));
      expect(guide.writtenGuideUrl, contains('Mystery+Move'));
    });
  });

  group('app info and share messages', () {
    test('store and legal links use the release app identity', () {
      expect(AppInfo.packageId, 'com.asifmandal.vitalx');
      expect(AppInfo.playStoreUrl, 'https://play.google.com/store/apps/details?id=com.asifmandal.vitalx');
      expect(AppInfo.privacyPolicyUrl, startsWith('https://'));
      expect(AppInfo.termsUrl, startsWith('https://'));
      expect(AppInfo.supportEmail, contains('@'));
      expect(AppInfo.shareAppText, contains(AppInfo.playStoreUrl));
    });

    test('workout share text honours stats and private-profile switches', () {
      final full = buildWorkoutShareText(
        workoutTitle: 'Core Forge',
        finishedAll: true,
        durationSeconds: 754,
        setsCompleted: 12,
        totalSets: 12,
        xpEarned: 120,
        caloriesEstimate: 86,
        includeStats: true,
        privateProfile: false,
        displayName: 'Asif',
      );
      expect(full, contains('Just finished Core Forge on VITALX'));
      expect(full, contains('12:34 trained · ~86 kcal · +120 XP'));
      expect(full, contains('— Asif'));
      expect(full, contains(AppInfo.playStoreUrl));

      final partial = buildWorkoutShareText(
        workoutTitle: 'Core Forge',
        finishedAll: false,
        durationSeconds: 300,
        setsCompleted: 4,
        totalSets: 12,
        xpEarned: 30,
        caloriesEstimate: 20,
        includeStats: false,
        privateProfile: true,
        displayName: 'Asif',
      );
      expect(partial, contains('Banked 4 of 12 sets of Core Forge on VITALX'));
      expect(partial, isNot(contains('kcal')));
      expect(partial, isNot(contains('Asif')));
      expect(partial, contains(AppInfo.playStoreUrl));
    });

    test('profile share text honours stats and private-profile switches', () {
      final text = buildProfileShareText(
        level: 4,
        levelTitle: 'Challenger',
        totalWorkouts: 27,
        currentStreak: 5,
        totalMinutes: 420,
        includeStats: true,
        privateProfile: false,
        displayName: 'Asif',
      );
      expect(text, contains('Level 4 (Challenger) on VITALX'));
      expect(text, contains('27 workouts · 5-day streak · 420 active minutes'));
      expect(text, contains('— Asif'));
      expect(text, contains(AppInfo.playStoreUrl));

      final privateText = buildProfileShareText(
        level: 1,
        levelTitle: 'Rookie',
        totalWorkouts: 1,
        currentStreak: 1,
        totalMinutes: 10,
        includeStats: false,
        privateProfile: true,
        displayName: 'Asif',
      );
      expect(privateText, isNot(contains('active minutes')));
      expect(privateText, isNot(contains('Asif')));
    });
  });

  group('legal documents', () {
    test('privacy policy and terms are bundled offline and complete', () {
      expect(legalDocuments, hasLength(2));
      expect(legalDocumentById('privacy'), same(privacyPolicy));
      expect(legalDocumentById('terms'), same(termsOfUse));
      expect(legalDocumentById('missing'), isNull);

      for (final doc in legalDocuments) {
        expect(doc.title.trim(), isNotEmpty);
        expect(doc.summary.trim(), isNotEmpty);
        expect(doc.updated, isNotEmpty);
        expect(doc.sections.length, greaterThanOrEqualTo(10), reason: doc.id);
        for (final section in doc.sections) {
          expect(section.heading.trim(), isNotEmpty, reason: doc.id);
          expect(section.paragraphs.isNotEmpty || section.bullets.isNotEmpty, isTrue, reason: '${doc.id}: ${section.heading}');
        }
      }
    });

    test('privacy policy states the offline, no-collection stance', () {
      final text = privacyPolicy.sections
          .expand((s) => [...s.paragraphs, ...s.bullets])
          .join(' ')
          .toLowerCase();
      expect(text, contains('stored locally'));
      expect(text, contains('does not request'));
      expect(text, contains(legalContactEmail));
    });

    test('terms include the health disclaimer and contact details', () {
      final text = termsOfUse.sections
          .expand((s) => [...s.paragraphs, ...s.bullets])
          .join(' ')
          .toLowerCase();
      expect(text, contains('not a medical device'));
      expect(text, contains('consult a qualified healthcare professional'));
      expect(text, contains(legalContactEmail));
    });
  });
}
