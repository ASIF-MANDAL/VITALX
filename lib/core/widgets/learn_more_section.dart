import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/guides/exercise_guides.dart';
import '../theme/app_colors.dart';
import '../utils/external_links.dart';
import 'glass_card.dart';
import 'pressable.dart';

/// "Watch & learn" section with a curated YouTube tutorial plus fallbacks to
/// more videos and written guides. All links open in the device browser.
class LearnMoreSection extends StatelessWidget {
  const LearnMoreSection({super.key, required this.guide});

  final ExerciseGuide guide;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final video = guide.video;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'WATCH & LEARN',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
            color: c.isDark ? Vx.lime : c.limeInk,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'See it in motion',
          style: TextStyle(fontFamily: 'Sora', fontSize: 18, fontWeight: FontWeight.w700, color: c.textPrimary, letterSpacing: -0.3),
        ),
        const SizedBox(height: 3),
        Text(
          'Curated tutorial links open in your browser — VITALX itself stays offline.',
          style: TextStyle(fontFamily: 'Manrope', fontSize: 12.5, color: c.textSecondary, height: 1.4),
        ),
        const SizedBox(height: 12),
        VxPanel(
          radius: 24,
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
          child: Column(
            children: [
              if (video != null) ...[
                _ResourceTile(
                  icon: Icons.play_circle_fill_rounded,
                  color: const Color(0xFFFF5A5F),
                  eyebrow: 'VIDEO TUTORIAL · YOUTUBE',
                  title: video.title,
                  subtitle: '${video.channel} · opens YouTube',
                  url: video.watchUrl,
                ),
                _TileDivider(color: c.stroke),
              ],
              _ResourceTile(
                icon: Icons.video_library_outlined,
                color: Vx.cyan,
                eyebrow: 'MORE VIDEOS',
                title: 'Find more ${guide.exerciseName} tutorials',
                subtitle: 'Search YouTube for proper-form videos',
                url: guide.moreVideosUrl,
              ),
              _TileDivider(color: c.stroke),
              _ResourceTile(
                icon: Icons.article_outlined,
                color: Vx.lime,
                eyebrow: 'WRITTEN GUIDES',
                title: 'Read a step-by-step guide',
                subtitle: 'Trusted sources: ACE, Healthline, Very Well Fit & Muscle & Strength',
                url: guide.writtenGuideUrl,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline_rounded, size: 14, color: c.textTertiary),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                'Exercise media is provided by third-party publishers. Follow instructions at your own pace and stop if anything hurts.',
                style: TextStyle(fontFamily: 'Manrope', fontSize: 11.3, height: 1.45, color: c.textTertiary),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TileDivider extends StatelessWidget {
  const _TileDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.only(left: 56), child: Container(height: 1, color: color));
  }
}

class _ResourceTile extends StatelessWidget {
  const _ResourceTile({
    required this.icon,
    required this.color,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.url,
  });

  final IconData icon;
  final Color color;
  final String eyebrow;
  final String title;
  final String subtitle;
  final String url;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onTap: () {
        HapticFeedback.selectionClick();
        openExternalUrl(context, url, failureMessage: 'Could not open that link. Check your browser and try again.');
      },
      scale: 0.985,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: c.isDark ? 0.15 : 0.18),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, size: 20, color: accentInk(c, color)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    eyebrow,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 9.2,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      color: accentInk(c, color),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontFamily: 'Sora', fontSize: 13.2, fontWeight: FontWeight.w700, color: c.textPrimary, height: 1.3),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontFamily: 'Manrope', fontSize: 11.5, color: c.textTertiary, height: 1.35),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Padding(
              padding: const EdgeInsets.only(top: 9),
              child: Icon(Icons.open_in_new_rounded, size: 17, color: c.textTertiary),
            ),
          ],
        ),
      ),
    );
  }
}
