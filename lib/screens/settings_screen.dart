import 'package:material_ui/material_ui.dart';
import 'package:number_recall/core/theme/app_theme.dart';
import 'package:number_recall/screens/legal_screen.dart';
import 'package:number_recall/services/audio_haptic_service.dart';
import 'package:number_recall/services/game_controller.dart';
import 'package:number_recall/widgets/banner_ad_widget.dart';
import 'package:package_info_plus/package_info_plus.dart';

class SettingsScreen extends StatefulWidget {
  final GameController controller;
  final AudioHapticService audioHaptic;

  const SettingsScreen({
    super.key,
    required this.controller,
    required this.audioHaptic,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _appVersion = '1.0.0';

  @override
  void initState() {
    super.initState();
    _loadPackageInfo();
  }

  Future<void> _loadPackageInfo() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted) {
        setState(() {
          _appVersion = '${info.version} (${info.buildNumber})';
        });
      }
    } catch (_) {
      // Keep fallback version
    }
  }

  Future<void> _confirmResetProgress() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Game Progress?'),
        content: const Text(
          'This will reset your round progress, statistics, streaks, achievements, and coin balance back to 250 starting coins. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Reset Everything'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await widget.controller.resetProgress();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Game progress has been reset.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final settings = widget.controller.settings;

        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                        children: [
                          _sectionTitle(context, 'Gameplay & Feedback'),
                          const SizedBox(height: 8),
                          Card(
                            child: Column(
                              children: [
                                SwitchListTile(
                                  secondary: const Icon(
                                    Icons.volume_up_rounded,
                                    color: AppColors.cyanBright,
                                  ),
                                  title: const Text('Sound Effects'),
                                  subtitle: const Text(
                                      'Audio cues for taps, timer, and results'),
                                  value: settings.soundEnabled,
                                  onChanged: (val) {
                                    widget.controller.updateSettings(
                                      settings.copyWith(soundEnabled: val),
                                    );
                                    if (val) widget.audioHaptic.playTap();
                                  },
                                ),
                                const Divider(height: 1),
                                SwitchListTile(
                                  secondary: const Icon(
                                    Icons.vibration_rounded,
                                    color: AppColors.purpleLight,
                                  ),
                                  title: const Text('Haptic Feedback'),
                                  subtitle: const Text(
                                      'Subtle vibration on keypad & outcomes'),
                                  value: settings.hapticsEnabled,
                                  onChanged: (val) {
                                    widget.controller.updateSettings(
                                      settings.copyWith(hapticsEnabled: val),
                                    );
                                    if (val) widget.audioHaptic.playTap();
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          _sectionTitle(context, 'Appearance'),
                          const SizedBox(height: 8),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Theme',
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 10),
                                  SizedBox(
                                    width: double.infinity,
                                    child: SegmentedButton<ThemeMode>(
                                      segments: const [
                                        ButtonSegment(
                                          value: ThemeMode.dark,
                                          icon: Icon(Icons.dark_mode_rounded),
                                          label: Text('Dark'),
                                        ),
                                        ButtonSegment(
                                          value: ThemeMode.light,
                                          icon: Icon(Icons.light_mode_rounded),
                                          label: Text('Light'),
                                        ),
                                        ButtonSegment(
                                          value: ThemeMode.system,
                                          icon: Icon(Icons.brightness_auto_rounded),
                                          label: Text('System'),
                                        ),
                                      ],
                                      selected: {settings.themeMode},
                                      onSelectionChanged: (selected) {
                                        widget.audioHaptic.playTap();
                                        widget.controller.updateSettings(
                                          settings.copyWith(
                                            themeMode: selected.first,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          _sectionTitle(context, 'Data'),
                          const SizedBox(height: 8),
                          Card(
                            child: ListTile(
                              leading: const Icon(
                                Icons.restore_rounded,
                                color: AppColors.danger,
                              ),
                              title: const Text('Reset Game Progress'),
                              subtitle: const Text(
                                  'Clear rounds, stats, and reset coins to 250'),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () {
                                widget.audioHaptic.playTap();
                                _confirmResetProgress();
                              },
                            ),
                          ),
                          const SizedBox(height: 20),
                          _sectionTitle(context, 'Legal & Info'),
                          const SizedBox(height: 8),
                          Card(
                            child: Column(
                              children: [
                                ListTile(
                                  leading: const Icon(
                                    Icons.privacy_tip_outlined,
                                    color: AppColors.cyanBright,
                                  ),
                                  title: const Text('Privacy Policy'),
                                  trailing:
                                      const Icon(Icons.chevron_right_rounded),
                                  onTap: () {
                                    widget.audioHaptic.playTap();
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => const LegalScreen(
                                          type: LegalPageType.privacyPolicy,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                const Divider(height: 1),
                                ListTile(
                                  leading: const Icon(
                                    Icons.description_outlined,
                                    color: AppColors.purpleLight,
                                  ),
                                  title: const Text('Terms and Conditions'),
                                  trailing:
                                      const Icon(Icons.chevron_right_rounded),
                                  onTap: () {
                                    widget.audioHaptic.playTap();
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => const LegalScreen(
                                          type: LegalPageType.termsAndConditions,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                const Divider(height: 1),
                                ListTile(
                                  leading: const Icon(
                                    Icons.info_outline_rounded,
                                    color: AppColors.gold,
                                  ),
                                  title: const Text('About Number Recall'),
                                  trailing:
                                      const Icon(Icons.chevron_right_rounded),
                                  onTap: () {
                                    widget.audioHaptic.playTap();
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => LegalScreen(
                                          type: LegalPageType.about,
                                          appVersion: _appVersion,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                const Divider(height: 1),
                                ListTile(
                                  leading: const Icon(Icons.verified_outlined),
                                  title: const Text('App Version'),
                                  trailing: Text(
                                    _appVersion,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const BannerAdWidget(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
            ),
      ),
    );
  }
}
