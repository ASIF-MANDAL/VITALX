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

const String legalLastUpdated = '30 December 2026';
const String legalContactEmail = 'asifmandal67@gmail.com';
const String legalDeveloperName = 'Asif Mandal';

final LegalDocument privacyPolicy = LegalDocument(
  id: 'privacy',
  overline: 'Legal',
  title: 'Privacy Policy',
  summary:
      'VITALX works offline and keeps your training data on your device. Limited ads are served by Google AdMob and can be removed forever.',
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
        'Your profile, workouts, body check-ins, personal records and settings are stored only in the app\'s private storage on your device. We never receive a copy of your training data.',
        'VITALX is free and supported by optional ads from Google AdMob. Ads need an internet connection; without one, every training feature still works and ads simply do not load.',
        'You can remove ads forever with a one-time Google Play purchase, or watch an optional rewarded video to unlock 24 hours ad-free. While ads are removed or a pass is active, VITALX does not request banner or interstitial ads (a rewarded video is only requested when you choose to watch one).',
        'Where required, Google\'s User Messaging Platform (UMP) asks for your ad consent, and an "Ad privacy options" control is available in Settings.',
        'We do not include our own analytics, tracking or crash-reporting SDKs, and VITALX does not request access to your location, camera, microphone, contacts, photos, health platform or files.',
      ],
    ),
    LegalSection(
      heading: '3. Information you enter',
      paragraphs: [
        'To personalise the experience, you may choose to enter details such as your name, age, sex, height, weight, goals, experience level, available equipment, weekly schedule, preferred reminder time, body measurements, step counts and training results. Workout sessions, personal records, achievements, favourite exercises and app settings are generated as you use the app.',
        'All of this information is stored locally on your device in the app\'s private application data directory (using the Hive storage library). It is not uploaded to us or to any third party, and it is not shared with ad or payment providers.',
      ],
    ),
    LegalSection(
      heading: '4. Ads, Google AdMob and information collected automatically',
      paragraphs: [
        'VITALX itself does not operate a server that collects your data. However, the app includes the Google Mobile Ads (AdMob) SDK to show a limited banner on the Workout Library, a capped post-workout interstitial, and an optional rewarded video you start yourself.',
        'When the app requests an ad (which never happens during onboarding, during an active workout, or while ads are removed or a 24-hour ad-free pass is active), the Google Mobile Ads SDK may collect and process information such as your device\'s IP address, advertising identifier (Android AD_ID), device and app details, approximate location derived from IP address, ad interactions (impressions, clicks, video views) and diagnostic information. Google uses this to deliver and measure ads, prevent fraud and comply with law, under its own privacy policy (https://policies.google.com/privacy) and advertising technologies page (https://policies.google.com/technologies/ads). We do not receive your training data from Google, and we do not combine ad data with your local training data.',
        'When you buy "Remove ads forever", Google Play Billing processes the payment. We do not receive or store your card or payment details. The app stores only a local flag that ads are removed, which is re-checked with Google Play on this device so your purchase can be restored.',
        'The "Usage analytics" switch in Settings controls local information inside the app only; even when enabled, that information never leaves your device.',
      ],
    ),
    LegalSection(
      heading: '5. Ad consent, rewarded videos and purchases',
      bullets: [
        'Consent: where required by law (for example the EEA, UK, Switzerland and applicable US state privacy laws), Google\'s UMP consent form is shown before ads are requested. Your choices can be changed later from Settings → Ads & support → Ad privacy options when available.',
        'Rewarded video: watching a rewarded video is entirely optional and started by you. If you finish it, a 24-hour ad-free pass is recorded locally on this device. Deleting app data or uninstalling clears the pass.',
        'Remove ads forever: this is a one-time, non-consumable purchase through Google Play. The price (₹99 in India, or the local equivalent shown by Google Play) is displayed before you confirm. It is not a subscription, and it does not unlock any training content that is otherwise unavailable.',
        'Restore Purchases: the app can query Google Play for your past purchase of "Remove ads forever" and re-apply the entitlement on a new install or device signed in to the same Google account.',
      ],
    ),
    LegalSection(
      heading: '6. Device permissions and features',
      bullets: [
        'Internet and advertising ID: VITALX requests the INTERNET permission and com.google.android.gms.permission.AD_ID so Google AdMob can serve ads and Google Play Billing can confirm purchases. Training features work without a connection.',
        'Text-to-speech: if you use the coach voice, VITALX asks your device\'s built-in text-to-speech engine to read coaching cues aloud. No audio is recorded or sent anywhere by VITALX.',
        'Sharing: when you tap a share button, your device\'s share sheet lets you send text to another app you choose. Only the text shown in the preview is shared.',
        'System backup: Android cloud backup is disabled for VITALX, so your local training data stays on this device.',
      ],
    ),
    LegalSection(
      heading: '7. Data retention and deletion',
      paragraphs: [
        'Your training data remains on your device for as long as you keep the app installed. You can remove demo/sample history at any time in Settings → Clear sample history, and erase everything (profile, history, saved items, check-ins, records and settings) using Settings → Reset all data. Uninstalling VITALX removes all locally stored training data and any temporary ad-free pass.',
        'Your "Remove ads forever" purchase is held by Google Play under your Google account and is not deleted by resetting app data or uninstalling. Because we do not keep a server copy of your training data, there is nothing for us to delete or restore on our side. For Google\'s handling of ad or purchase data, see Google\'s privacy policy linked above.',
      ],
    ),
    LegalSection(
      heading: '8. External links and third-party services',
      paragraphs: [
        'Some screens offer optional links that open outside the app: exercise tutorial videos on YouTube, written guides on trusted fitness sites found through a web search, the Play Store listing, and email to support. When you tap one of these links, your browser, YouTube, Google, or your email app handles the request under its own privacy policy. VITALX does not embed trackers in these links and does not share your local training data with those services.',
      ],
    ),
    LegalSection(
      heading: '9. Children\'s privacy',
      paragraphs: [
        'VITALX is a general fitness app and is not directed to children under 13 (or the minimum age of digital consent in your country). We do not knowingly collect personal information from children, and the app does not ask for your age for ad targeting. If you are below the minimum age, please use VITALX only with a parent or guardian and do not make purchases without their permission. If you believe a child has entered information into the app, you can remove it with Settings → Reset all data.',
      ],
    ),
    LegalSection(
      heading: '10. Security',
      paragraphs: [
        'Your information is protected by the security of your device, including its screen lock and operating-system sandboxing. No method of storage is completely secure, so keep your device protected and back up anything important to you.',
      ],
    ),
    LegalSection(
      heading: '11. Changes to this policy',
      paragraphs: [
        'We may update this policy if the app changes (for example, if a future version adds a new online feature or ad format). The updated date at the top of this page will change, and material changes will be described in the release notes. Continuing to use the app after an update means you accept the revised policy.',
      ],
    ),
    LegalSection(
      heading: '12. Contact',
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
  summary:
      'Please read these terms before using VITALX. They cover the health disclaimer, licence, optional ads, purchases and limitations.',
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
        'Do not attempt to bypass, defraud or interfere with ads, rewarded videos or Google Play purchases.',
      ],
    ),
    LegalSection(
      heading: '6. Ads, rewarded videos and in-app purchases',
      paragraphs: [
        'VITALX is free to use and supported by optional advertising supplied by Google AdMob. Ads are never shown during onboarding, during an active workout, on cold start, or while ads are removed or a 24-hour ad-free pass is active. Ad availability depends on your connection and Google\'s ad fill — we do not guarantee that an ad or rewarded video will always be available.',
        '"Remove ads forever" is a one-time, non-consumable purchase made through Google Play. The price is shown by Google Play before you confirm (₹99 in India, or the local equivalent Google sets). It is not a subscription and does not unlock any additional training features. Purchases are tied to your Google account, can be restored on another install or device using Restore Purchases in Settings, and are subject to Google Play\'s terms. Refunds are handled by Google Play in accordance with its policies and applicable law.',
        'Rewarded videos are started only by you. Finishing one grants a temporary 24-hour ad-free pass stored on this device. The pass is a promotional reward with no cash value, cannot be transferred or exchanged for money, and may be withdrawn or changed if the app\'s ad services change. We do not receive or store your payment card details.',
      ],
    ),
    LegalSection(
      heading: '7. Your data',
      paragraphs: [
        'Your profile, training history and check-ins live on your device and are under your control. You are responsible for keeping backups if you change devices: resetting the app, clearing its storage or uninstalling it erases your training data permanently. A "Remove ads forever" purchase remains with your Google account and can be restored from Google Play. See the Privacy Policy for details.',
      ],
    ),
    LegalSection(
      heading: '8. Third-party content and links',
      paragraphs: [
        'VITALX includes ads served by Google and optional links to third-party video tutorials, written guides and the app store. Those services are not controlled by us, and we are not responsible for their content, accuracy, availability or privacy practices. Following third-party instruction or interacting with a third-party ad is at your own risk.',
      ],
    ),
    LegalSection(
      heading: '9. Availability and changes',
      paragraphs: [
        'We aim to improve the app over time and may add, change or remove features, content, ad placements, reward durations or workout programmes. We do not guarantee that the app will always be available, uninterrupted or error-free, or that content from third-party links will remain available.',
      ],
    ),
    LegalSection(
      heading: '10. Disclaimer of warranties',
      paragraphs: [
        'To the maximum extent permitted by applicable law, VITALX is provided "as is" and "as available" without warranties of any kind, express or implied, including fitness for a particular purpose and accuracy of exercise content or estimates.',
      ],
    ),
    LegalSection(
      heading: '11. Limitation of liability',
      paragraphs: [
        'To the maximum extent permitted by applicable law, we will not be liable for any indirect, incidental, special or consequential damages, or for any personal injury, loss of data or lost profits arising from your use of the app. Nothing in these terms limits rights you have under mandatory consumer protection laws in your country.',
      ],
    ),
    LegalSection(
      heading: '12. Changes to these terms',
      paragraphs: [
        'We may update these terms together with the app. The updated date at the top of this page will change, and material changes will be noted in the release notes. If you continue to use the app after changes take effect, you accept the revised terms.',
      ],
    ),
    LegalSection(
      heading: '13. Governing law and contact',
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
