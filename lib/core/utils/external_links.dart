import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/ui_helpers.dart';

/// Opens an external URL (YouTube, written guides, Play Store, mail) in the
/// device's browser or matching app. Shows a friendly toast if no handler is
/// available so the tap never fails silently.
Future<bool> openExternalUrl(
  BuildContext context,
  String url, {
  String failureMessage = 'Could not open that link on this device.',
  LaunchMode mode = LaunchMode.externalApplication,
}) async {
  final uri = Uri.tryParse(url);
  var opened = false;
  if (uri != null && uri.hasScheme) {
    try {
      opened = await launchUrl(uri, mode: mode);
    } catch (_) {
      opened = false;
    }
  }
  if (!opened && context.mounted) {
    showVxToast(context, failureMessage, icon: Icons.link_off_rounded, error: true);
  }
  return opened;
}

/// Opens the system share sheet with plain text. Returns true when the sheet
/// was shown.
Future<bool> sharePlainText(BuildContext context, String text, {String? subject}) async {
  try {
    await SharePlus.instance.share(ShareParams(text: text, subject: subject));
    return true;
  } catch (_) {
    if (context.mounted) {
      showVxToast(context, 'Sharing is not available on this device.', icon: Icons.ios_share_rounded, error: true);
    }
    return false;
  }
}
