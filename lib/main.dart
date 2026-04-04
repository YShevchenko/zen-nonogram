import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import 'core/theme/app_theme.dart';
import 'presentation/screens/simple_menu_screen.dart';
import 'presentation/providers/providers.dart';
import 'data/datasources/progress_datasource.dart';
import 'services/ad_service.dart';
import 'services/iap_service.dart';
import 'audio_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();
  FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

  // Initialize SharedPreferences
  final prefs = await SharedPreferences.getInstance();

  // Initialize Hive for progress tracking
  final progressDataSource = ProgressDataSource();
  await progressDataSource.initialize();

  // Initialize monetization services
  final adService = AdService.instance;
  await adService.initialize();

  final iapService = IAPService.instance;
  await iapService.initialize();

  // Wire IAP purchase to remove ads
  if (iapService.adsRemoved) {
    adService.setAdsRemoved(true);
  }

  // Initialize audio manager
  final audioManager = AudioManager.instance;

  runApp(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        adServiceProvider.overrideWithValue(adService),
        iapServiceProvider.overrideWithValue(iapService),
        audioManagerProvider.overrideWithValue(audioManager),
      ],
      child: const ZenNonogramApp(),
    ),
  );
}

class ZenNonogramApp extends ConsumerWidget {
  const ZenNonogramApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp(
      title: 'Zen Nonogram',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settings.darkModeEnabled ? ThemeMode.dark : ThemeMode.light,
      home: const SimpleMenuScreen(),
    );
  }
}
