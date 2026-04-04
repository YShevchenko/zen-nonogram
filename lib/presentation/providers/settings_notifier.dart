import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../audio_manager.dart';

// ============================================================================
// SETTINGS STATE
// ============================================================================

class SettingsState {
  final bool musicEnabled;
  final bool sfxEnabled;
  final bool vibrationsEnabled;
  final bool darkModeEnabled;
  final bool showHints;

  const SettingsState({
    this.musicEnabled = true,
    this.sfxEnabled = true,
    this.vibrationsEnabled = true,
    this.darkModeEnabled = false,
    this.showHints = true,
  });

  SettingsState copyWith({
    bool? musicEnabled,
    bool? sfxEnabled,
    bool? vibrationsEnabled,
    bool? darkModeEnabled,
    bool? showHints,
  }) {
    return SettingsState(
      musicEnabled: musicEnabled ?? this.musicEnabled,
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      vibrationsEnabled: vibrationsEnabled ?? this.vibrationsEnabled,
      darkModeEnabled: darkModeEnabled ?? this.darkModeEnabled,
      showHints: showHints ?? this.showHints,
    );
  }
}

// ============================================================================
// SETTINGS NOTIFIER
// ============================================================================

class SettingsNotifier extends StateNotifier<SettingsState> {
  final SharedPreferences sharedPreferences;
  final AudioManager audioManager;

  static const String _keyMusicEnabled = 'music_enabled';
  static const String _keySfxEnabled = 'sfx_enabled';
  static const String _keyVibrationsEnabled = 'vibrations_enabled';
  static const String _keyDarkModeEnabled = 'dark_mode_enabled';
  static const String _keyShowHints = 'show_hints';

  SettingsNotifier({
    required this.sharedPreferences,
    required this.audioManager,
  }) : super(const SettingsState()) {
    _loadSettings();
  }

  /// Load settings from SharedPreferences
  void _loadSettings() {
    final musicEnabled = sharedPreferences.getBool(_keyMusicEnabled) ?? true;
    final sfxEnabled = sharedPreferences.getBool(_keySfxEnabled) ?? true;
    final vibrationsEnabled = sharedPreferences.getBool(_keyVibrationsEnabled) ?? true;
    final darkModeEnabled = sharedPreferences.getBool(_keyDarkModeEnabled) ?? false;
    final showHints = sharedPreferences.getBool(_keyShowHints) ?? true;

    state = SettingsState(
      musicEnabled: musicEnabled,
      sfxEnabled: sfxEnabled,
      vibrationsEnabled: vibrationsEnabled,
      darkModeEnabled: darkModeEnabled,
      showHints: showHints,
    );

    // Apply audio settings
    audioManager.setMusicEnabled(musicEnabled);
    audioManager.setSfxEnabled(sfxEnabled);
  }

  /// Toggle music on/off
  Future<void> toggleMusic(bool enabled) async {
    state = state.copyWith(musicEnabled: enabled);
    await sharedPreferences.setBool(_keyMusicEnabled, enabled);
    audioManager.setMusicEnabled(enabled);

    if (enabled) {
      await audioManager.playMusic();
    } else {
      await audioManager.stopMusic();
    }
  }

  /// Toggle sound effects on/off
  Future<void> toggleSfx(bool enabled) async {
    state = state.copyWith(sfxEnabled: enabled);
    await sharedPreferences.setBool(_keySfxEnabled, enabled);
    audioManager.setSfxEnabled(enabled);
  }

  /// Toggle vibrations on/off
  Future<void> toggleVibrations(bool enabled) async {
    state = state.copyWith(vibrationsEnabled: enabled);
    await sharedPreferences.setBool(_keyVibrationsEnabled, enabled);
  }

  /// Toggle dark mode on/off
  Future<void> toggleDarkMode(bool enabled) async {
    state = state.copyWith(darkModeEnabled: enabled);
    await sharedPreferences.setBool(_keyDarkModeEnabled, enabled);
  }

  /// Toggle hints display
  Future<void> toggleShowHints(bool enabled) async {
    state = state.copyWith(showHints: enabled);
    await sharedPreferences.setBool(_keyShowHints, enabled);
  }
}
