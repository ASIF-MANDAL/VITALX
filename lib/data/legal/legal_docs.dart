/// Offline copies of VITALX's legal pages.
///
/// The same text is published as static HTML in `docs/privacy.html` and
/// `docs/terms.html` for the Play Store listing. Keep both in sync when
/// editing.
library;

class LegalSection {
  const LegalSection({
    required this.heading,
    this.paragraphs = const [],
    this.bullets = const [],
  });

  final String heading;
  final List<String> paragraphs;
  final List<String> bullets;
}

class LegalDocument {
  const LegalDocument({
    required this.id,
    required this.overline,
    required this.title,
    required this.summary,
    required this.updated,
    required this.sections,
  });

  final String id;
  final String overline;
  final String title;
  final String summary;
  final String updated;
  final List<LegalSection> sections;
}

const String legalLastUpdated = '29 December 2026';
const String legalContactEmail = 'asifmandal67@gmail.com';
const String legalDeveloperName = 'Asif Mandal';

final LegalDocument privacyPolicy = LegalDocument(
  id: 'privacy',
  overline: 'Legal',
  title: 'Privacy Policy',
  summary: 'VITALX is built to work offline. Your data stays on your device — we do not collect, sell or share it.',
  updated: legalLastUpdated,
  sections: [
    LegalSection(
      heading: '1. Who we are',
      paragraphs: [
        'VITALX is an offline-first fitness app developed by $legalDeveloperName ("we", "us", "our"). This policy explains what information the app handles, where it is stored, and the choices you have. It applies to the VITALX Android app and any future platform releases.',
      ],
    ),
    LegalSection(
      heading: '2. The short version',
      bullets: [
        'There is no account, sign-up, login or subscription.',
        'Your profile, workouts, body check-ins, personal records and settings are stored only in the app\'s private storage on your device.',
        'We do not operate a server that receives your data, and VITALX does not include advertising, analytics, tracking or crash-reporting SDKs.',
        'VITALX does not request access to your location, camera, microphone, contacts, photos, health platform or files.',
      ],
    ),
    LegalSection(
      heading: '3. Information you enter',
      paragraphs: [
        'To personalise the experience, you may choose to enter details such as your name, age, sex, height, weight, goals, experience level, available equipment, weekly schedule, preferred reminder time, body measurements, step counts and training results. Workout sessions, personal records, achievements, favourite exercises and app settings are generated as you use the app.',
        'All of this information is stored locally on your device in the app\'s private application data directory (using the Hive storage library). It is not uploaded to us or to any third party.',
      ],
    ),
    LegalSection(
      heading: '4. Information we collect automatically',
      paragraphs: [
        'None. VITALX does not connect to the internet to collect data about you. The Android build does not request the INTERNET permission for its own use; internet access is only used when you explicitly open an external link in your browser (see section 7).',
        'The "Usage analytics" switch in Settings controls whether local diagnostic information is shown inside the app. Even when enabled, that information never leaves your device.',
      ],
    ),
    LegalSection(
      heading: '5. Device permissions and features',
      bullets: [
        'Text-to-speech: if you use the coach voice, VITALX asks your device\'s built-in text-to-speech engine to read coaching cues aloud. No audio is recorded or sent anywhere by VITALX.',
        'Sharing: when you tap a share button, your device\'s share sheet lets you send text to another app you choose. Only the text shown in the preview is shared.',
        'System backup: Android cloud backup is disabled for VITALX, so your local training data stays on this device.',
      ],
    ),
    LegalSection(
      heading: '6. Data retention and deletion',
      paragraphs: [
        'Your data remains on your device for as long as you keep the app installed. You can remove demo/sample history at any time in Settings → Clear sample history, and erase everything (profile, history, saved items, check-ins, records and settings) using Settings → Reset all data. Uninstalling VITALX removes all locally stored data. Because we never receive a copy, there is nothing for us to delete or restore.',
      ],
    ),
    LegalSection(
      heading: '7. External links and third-party services',
      paragraphs: [
        'Some screens offer optional links that open outside the app: exercise tutorial videos on YouTube, written guides on trusted fitness sites found through a web search, the Play Store listing, and email to support. When you tap one of these links, your browser, YouTube, Google, or your email app handles the request under its own privacy policy. VITALX does not embed trackers in these links and does not share your local data with those services.',
      ],
    ),
    LegalSection(
      heading: '8. Children\'s privacy',
      paragraphs: [
        'VITALX is a general fitness app and is not directed to children under 13 (or the minimum age of digital consent in your country). Because the app does not collect personal information, it does not knowingly collect information from children. If you believe a child has entered information into the app, you can remove it with Settings → Reset all data.',
      ],
    ),
    LegalSection(
      heading: '9. Security',
      paragraphs: [
        'Your information is protected by the security of your device, including its screen lock and operating-system sandboxing. No method of storage is completely secure, so keep your device protected and back up anything important to you.',
      ],
    ),
    LegalSection(
      heading: '10. Changes to this policy',
      paragraphs: [
        'We may update this policy if the app changes (for example, if a future version adds an optional online feature). The updated date at the top of this page will change, and material changes will be described in the release notes. Continuing to use the app after an update means you accept the revised policy.',
      ],
    ),
    LegalSection(
      heading: '11. Contact',
      paragraphs: [
        'Questions about privacy in VITALX? Email $legalContactEmail and we will get back to you as soon as we can.',
      ],
    ),
  ],
);

final LegalDocument termsOfUse = LegalDocument(
  id: 'terms',
  overline: 'Legal',
  title: 'Terms of Use',
  summary: 'Please read these terms before using VITALX. They cover the health disclaimer, licence and limitations.',
  updated: legalLastUpdated,
  sections: [
    LegalSection(
      heading: '1. Acceptance of these terms',
      paragraphs: [
        'By downloading, installing or using VITALX ("the app"), you agree to these Terms of Use and to the Privacy Policy. If you do not agree, please do not use the app.',
      ],
    ),
    LegalSection(
      heading: '2. Fitness and health disclaimer',
      paragraphs: [
        'VITALX is a general fitness and workout-logging tool. It is not a medical device and does not provide medical advice, diagnosis or treatment. Exercise involves risk of injury; consult a qualified healthcare professional before starting, changing or stopping any exercise programme, especially if you are pregnant, recovering from illness or surgery, or have a heart, joint or other health condition.',
        'Stop immediately and seek medical advice if you experience chest pain, dizziness, shortness of breath, faintness or pain during exercise. You use the guided demonstrations, cues, programmes and recommendations at your own risk and are responsible for exercising within your ability with safe technique and equipment.',
      ],
    ),
    LegalSection(
      heading: '3. Estimates and progress data',
      paragraphs: [
        'Calorie burn is a model-based estimate calculated from activity intensity (MET), duration and body weight — it is never measured by a sensor. XP, levels, streaks, achievements and progress charts are motivational tools, not medical or scientific measurements. Body measurements, step counts and personal records are entered by you and stored only on your device.',
      ],
    ),
    LegalSection(
      heading: '4. Licence to use the app',
      paragraphs: [
        'We grant you a personal, non-exclusive, non-transferable, revocable licence to install and use VITALX for your own non-commercial fitness use, subject to these terms and the rules of the app store you downloaded it from. You may not copy, modify, reverse engineer, redistribute, resell or create derivative works from the app or its bundled artwork, trainer animations, fonts or content except as permitted by law.',
      ],
    ),
    LegalSection(
      heading: '5. Acceptable use',
      bullets: [
        'Do not use the app in any unlawful way or in a way that could harm you or others.',
        'Do not attempt to extract, scrape or redistribute the bundled exercise content, illustrations or trainer animations.',
        'Do not misrepresent the app as your own product or as providing medical advice.',
      ],
    ),
    LegalSection(
      heading: '6. Your data',
      paragraphs: [
        'Your profile, training history and check-ins live on your device and are under your control. You are responsible for keeping backups if you change devices: resetting the app, clearing its storage or uninstalling it erases your data permanently. See the Privacy Policy for details.',
      ],
    ),
    LegalSection(
      heading: '7. Third-party content and links',
      paragraphs: [
        'VITALX includes optional links to third-party video tutorials, written guides and the app store. Those services are not controlled by us, and we are not responsible for their content, accuracy, availability or privacy practices. Following third-party instruction is at your own risk.',
      ],
    ),
    LegalSection(
      heading: '8. Availability and changes',
      paragraphs: [
        'We aim to improve the app over time and may add, change or remove features, content or workout programmes. We do not guarantee that the app will always be available, uninterrupted or error-free, or that content from third-party links will remain available.',
      ],
    ),
    LegalSection(
      heading: '9. Disclaimer of warranties',
      paragraphs: [
        'To the maximum extent permitted by applicable law, VITALX is provided "as is" and "as available" without warranties of any kind, express or implied, including fitness for a particular purpose and accuracy of exercise content or estimates.',
      ],
    ),
    LegalSection(
      heading: '10. Limitation of liability',
      paragraphs: [
        'To the maximum extent permitted by applicable law, we will not be liable for any indirect, incidental, special or consequential damages, or for any personal injury, loss of data or lost profits arising from your use of the app. Nothing in these terms limits rights you have under mandatory consumer protection laws in your country.',
      ],
    ),
    LegalSection(
      heading: '11. Changes to these terms',
      paragraphs: [
        'We may update these terms together with the app. The updated date at the top of this page will change, and material changes will be noted in the release notes. If you continue to use the app after changes take effect, you accept the revised terms.',
      ],
    ),
    LegalSection(
      heading: '12. Governing law and contact',
      paragraphs: [
        'These terms are governed by the laws of India, without regard to conflict-of-law rules. Questions or concerns? Email $legalContactEmail.',
      ],
    ),
  ],
);

final List<LegalDocument> legalDocuments = [privacyPolicy, termsOfUse];

LegalDocument? legalDocumentById(String id) {
  for (final doc in legalDocuments) {
    if (doc.id == id) return doc;
  }
  return null;
}
