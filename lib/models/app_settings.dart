import 'package:material_ui/material_ui.dart';

/// Persistent user preferences for audio, haptics, and theme.
class AppSettings {
  final bool soundEnabled;
  final bool hapticsEnabled;
  final ThemeMode themeMode;

  const AppSettings({
    required this.soundEnabled,
    required this.hapticsEnabled,
    required this.themeMode,
  });

  factory AppSettings.initial() {
    return const AppSettings(
      soundEnabled: true,
      hapticsEnabled: true,
      themeMode: ThemeMode.dark, // Dark-first by default
    );
  }

  AppSettings copyWith({
    bool? soundEnabled,
    bool? hapticsEnabled,
    ThemeMode? themeMode,
  }) {
    return AppSettings(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}
