import 'package:material_ui/material_ui.dart';
import 'package:number_recall/core/constants/app_constants.dart';
import 'package:url_launcher/url_launcher.dart';

enum LegalPageType {
  privacyPolicy,
  termsAndConditions,
  about,
}

class LegalScreen extends StatelessWidget {
  final LegalPageType type;
  final String appVersion;

  const LegalScreen({
    super.key,
    required this.type,
    this.appVersion = '1.0.0',
  });

  String get _title {
    switch (type) {
      case LegalPageType.privacyPolicy:
        return 'Privacy Policy';
      case LegalPageType.termsAndConditions:
        return 'Terms & Conditions';
      case LegalPageType.about:
        return 'About ${AppConstants.appName}';
    }
  }

  Future<void> _openExternalUrl(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open browser. Check your internet connection.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: switch (type) {
                LegalPageType.privacyPolicy => _buildPrivacyPolicy(context),
                LegalPageType.termsAndConditions => _buildTerms(context),
                LegalPageType.about => _buildAbout(context),
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPrivacyPolicy(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _LegalSection(
          title: '1. Overview & Offline Gameplay',
          body:
              '${AppConstants.appName} is an offline brain-training and number memorization game. All core gameplay, random 10-digit number generation, scoring, virtual coins, achievements, and statistics operate locally on your device without requiring user accounts, logins, or cloud databases.',
        ),
        _LegalSection(
          title: '2. Local Data Storage',
          body:
              'Your game progress, round records, virtual coin balance, achievements, and app preferences (sound, haptics, theme) are stored locally on your device using Android SharedPreferences. This local game data is never uploaded to our servers.',
        ),
        _LegalSection(
          title: '3. Advertising & Third-Party SDKs (Google AdMob)',
          body:
              '${AppConstants.appName} uses Google AdMob to display adaptive banner advertisements and optional rewarded advertisements. Internet connectivity is used exclusively for loading and serving advertisements. While we do not collect personal information directly, the Google Mobile Ads SDK may automatically collect and process certain device and advertising data—such as Advertising ID (AAID), IP address, device model, OS version, and ad interaction diagnostics—to serve, measure, and prevent fraud in advertisements in accordance with Google\'s Privacy Policy.',
        ),
        _LegalSection(
          title: '4. Data Sharing',
          body:
              'We do not sell your personal data. Advertising-related technical identifiers processed by Google AdMob are governed by Google\'s data practices. You can review or reset your Advertising ID and ad personalization preferences in your Android device settings.',
        ),
        _LegalSection(
          title: '5. Children\'s Privacy',
          body:
              '${AppConstants.appName} is designed for a general audience and is not directed to children under the age of 13 (or the applicable age of digital consent in your jurisdiction). We do not knowingly collect personal information from children.',
        ),
        _LegalSection(
          title: '6. Policy Updates & Contact',
          body:
              'We may update this Privacy Policy from time to time. Changes will be reflected in app updates and on our published policy page. For questions or privacy requests, contact: ${AppConstants.supportEmail}.',
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () =>
              _openExternalUrl(context, AppConstants.privacyPolicyUrl),
          icon: const Icon(Icons.open_in_new_rounded),
          label: const Text('Open Online Privacy Policy'),
        ),
      ],
    );
  }

  Widget _buildTerms(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _LegalSection(
          title: '1. Acceptance of Terms',
          body:
              'By downloading or playing ${AppConstants.appName}, you agree to these Terms and Conditions.',
        ),
        _LegalSection(
          title: '2. Virtual Coins (Entertainment Only)',
          body:
              'Virtual coins in ${AppConstants.appName} are strictly for in-game entertainment. They have no real-world monetary value and cannot be transferred, redeemed, withdrawn, sold, or exchanged for real money or prizes.',
        ),
        _LegalSection(
          title: '3. Advertisements',
          body:
              'Watching rewarded advertisements is completely optional. Rewarded coins (+250) are granted only upon verified completion of a rewarded advertisement.',
        ),
        _LegalSection(
          title: '4. Fair Use',
          body:
              'You agree not to tamper with, reverse engineer, or automate gameplay or advertisement callbacks.',
        ),
        _LegalSection(
          title: '5. Contact',
          body:
              'For support or inquiries regarding these terms, please contact ${AppConstants.supportEmail}.',
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () =>
              _openExternalUrl(context, AppConstants.termsConditionsUrl),
          icon: const Icon(Icons.open_in_new_rounded),
          label: const Text('Open Online Terms & Conditions'),
        ),
      ],
    );
  }

  Widget _buildAbout(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    'assets/images/app_logo.png',
                    width: 76,
                    height: 76,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  AppConstants.appName,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Version $appVersion',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const _LegalSection(
          title: 'How to Play',
          body:
              'Each round costs 50 virtual coins and displays a randomly generated 10-digit number. Memorize the digits before the countdown timer reaches zero, then enter them using the in-app keypad. Correct recall earns +100 coins and advances you to the next round.',
        ),
        const _LegalSection(
          title: 'Progressive Difficulty',
          body:
              'Rounds 1–5 give you 8.0 seconds. Every 5 rounds through Round 35, the timer tightens by 0.5 seconds (down to 5.0s). From Round 36 onward, it sharpens by 0.1 seconds every 5 rounds with no artificial limit.',
        ),
        _LegalSection(
          title: 'Support',
          body: 'Questions or feedback? Reach us at ${AppConstants.supportEmail}.',
        ),
      ],
    );
  }
}

class _LegalSection extends StatelessWidget {
  final String title;
  final String body;

  const _LegalSection({
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                body,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.5,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
