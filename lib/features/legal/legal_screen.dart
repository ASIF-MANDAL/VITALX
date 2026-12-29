import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_info.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/external_links.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/vx_background.dart';
import '../../data/legal/legal_docs.dart';

/// Offline viewer for the bundled legal documents (privacy policy, terms).
class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.document});

  final LegalDocument document;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final onlineUrl = document.id == 'privacy' ? AppInfo.privacyPolicyUrl : AppInfo.termsUrl;
    return Scaffold(
      backgroundColor: c.bg,
      body: VxBackground(
        ambient: true,
        limeOpacity: c.isDark ? 0.07 : 0.14,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              VxSubHeader(
                overline: document.overline,
                title: document.title,
                subtitle: 'Last updated ${document.updated}',
                onBack: () => context.canPop() ? context.pop() : context.go('/profile/settings'),
              ),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 36 + MediaQuery.paddingOf(context).bottom),
                  children: [
                    // Summary banner.
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            c.lime.withValues(alpha: c.isDark ? 0.13 : 0.2),
                            c.surface,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: c.lime.withValues(alpha: 0.32)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: c.lime.withValues(alpha: c.isDark ? 0.16 : 0.24),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              document.id == 'privacy' ? Icons.shield_outlined : Icons.gavel_rounded,
                              size: 19,
                              color: c.isDark ? Vx.lime : c.limeInk,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              document.summary,
                              style: TextStyle(fontFamily: 'Manrope', fontSize: 13.2, height: 1.5, fontWeight: FontWeight.w600, color: c.textPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    for (final section in document.sections) ...[
                      _SectionCard(section: section),
                      const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      '${AppInfo.name} · version ${AppInfo.version} · $legalDeveloperName',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontFamily: 'Manrope', fontSize: 11.5, fontWeight: FontWeight.w700, color: c.textTertiary),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _FooterAction(
                            icon: Icons.public_rounded,
                            label: 'View online',
                            onTap: () => openExternalUrl(context, onlineUrl, failureMessage: 'Could not open the web version.'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _FooterAction(
                            icon: Icons.mail_outline_rounded,
                            label: 'Email us',
                            onTap: () => openExternalUrl(
                              context,
                              AppInfo.mailtoSupport,
                              failureMessage: 'No email app found on this device.',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.section});

  final LegalSection section;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return VxPanel(
      radius: 22,
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            section.heading,
            style: TextStyle(fontFamily: 'Sora', fontSize: 14.5, fontWeight: FontWeight.w700, color: c.textPrimary, height: 1.3),
          ),
          const SizedBox(height: 8),
          for (final paragraph in section.paragraphs)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                paragraph,
                style: TextStyle(fontFamily: 'Manrope', fontSize: 13, height: 1.55, color: c.textSecondary),
              ),
            ),
          for (final bullet in section.bullets)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: c.isDark ? Vx.lime : c.limeInk,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      bullet,
                      style: TextStyle(fontFamily: 'Manrope', fontSize: 13, height: 1.5, color: c.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _FooterAction extends StatelessWidget {
  const _FooterAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onTap: onTap,
      scale: 0.96,
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: c.strokeStrong),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 17, color: c.isDark ? Vx.lime : c.limeInk),
            const SizedBox(width: 7),
            Text(label, style: TextStyle(fontFamily: 'Manrope', fontSize: 12.8, fontWeight: FontWeight.w800, color: c.textPrimary)),
          ],
        ),
      ),
    );
  }
}
