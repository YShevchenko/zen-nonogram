import 'dart:io';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter/foundation.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';

class AdService {
  static final AdService instance = AdService._();
  AdService._();

  bool _isInitialized = false;
  bool _adsRemoved = false;

  // Test Ad Unit IDs (replace with real IDs from AdMob)
  static const String _bannerAdUnitId = kDebugMode
      ? 'ca-app-pub-3940256099942544/6300978111'
      : 'ca-app-pub-XXXXXXXXXXXXXXXX/YYYYYYYYYY';

  static const String _interstitialAdUnitId = kDebugMode
      ? 'ca-app-pub-3940256099942544/1033173712'
      : 'ca-app-pub-XXXXXXXXXXXXXXXX/YYYYYYYYYY';

  static const String _rewardedAdUnitId = kDebugMode
      ? 'ca-app-pub-3940256099942544/5224354917'
      : 'ca-app-pub-XXXXXXXXXXXXXXXX/YYYYYYYYYY';

  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;
  int _interstitialLoadAttempts = 0;
  int _rewardedLoadAttempts = 0;
  static const int _maxLoadAttempts = 3;

  DateTime? _lastInterstitialShown;
  static const Duration _interstitialCooldown = Duration(minutes: 3);
  int _gamesPlayedSinceLastAd = 0;
  static const int _gamesPerInterstitial = 3;

  Future<void> initialize() async {
    if (_isInitialized) return;

    // Request consent BEFORE initializing ads (critical for compliance)
    await _requestConsent();

    // THEN initialize AdMob
    await MobileAds.instance.initialize();
    _isInitialized = true;
    _loadInterstitialAd();
  }

  /// Request ATT (iOS) and UMP (GDPR/CCPA) consent
  Future<bool> _requestConsent() async {
    // Step 1: Request ATT authorization (iOS 14.5+)
    if (Platform.isIOS) {
      try {
        final status = await AppTrackingTransparency.requestTrackingAuthorization();
        if (status != TrackingStatus.authorized) {
          debugPrint('ATT not authorized - ads will be non-personalized');
        }
      } catch (e) {
        debugPrint('ATT error: $e');
      }
    }

    // Step 2: Request UMP consent (GDPR/CCPA compliance)
    try {
      final params = ConsentRequestParameters();
      ConsentInformation.instance.requestConsentInfoUpdate(
        params,
        () async {
          if (await ConsentInformation.instance.isConsentFormAvailable()) {
            _loadConsentForm();
          }
        },
        (error) {
          debugPrint('Consent error: ${error.message}');
        },
      );
    } catch (e) {
      debugPrint('UMP error: $e');
    }

    return true;
  }

  /// Load and show UMP consent form
  void _loadConsentForm() {
    ConsentForm.loadConsentForm(
      (ConsentForm consentForm) async {
        final status = await ConsentInformation.instance.getConsentStatus();
        if (status == ConsentStatus.required) {
          consentForm.show((FormError? formError) {
            _loadConsentForm(); // Reload after user action
          });
        }
      },
      (formError) {
        debugPrint('Consent form error: ${formError.message}');
      },
    );
  }

  void setAdsRemoved(bool removed) {
    _adsRemoved = removed;
  }

  BannerAd? createBannerAd() {
    if (_adsRemoved) return null;
    return BannerAd(
      adUnitId: _bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) => debugPrint('Banner ad loaded'),
        onAdFailedToLoad: (ad, error) {
          debugPrint('Banner ad failed: $error');
          ad.dispose();
        },
      ),
    )..load();
  }

  void _loadInterstitialAd() {
    if (_adsRemoved) return;
    InterstitialAd.load(
      adUnitId: _interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _interstitialLoadAttempts = 0;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _loadInterstitialAd();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              _loadInterstitialAd();
            },
          );
        },
        onAdFailedToLoad: (error) {
          _interstitialLoadAttempts++;
          if (_interstitialLoadAttempts < _maxLoadAttempts) {
            Future.delayed(
              Duration(seconds: _interstitialLoadAttempts * 2),
              _loadInterstitialAd,
            );
          }
        },
      ),
    );
  }

  Future<void> showInterstitialAd() async {
    if (_adsRemoved) return;
    if (_lastInterstitialShown != null &&
        DateTime.now().difference(_lastInterstitialShown!) < _interstitialCooldown) {
      return;
    }
    _gamesPlayedSinceLastAd++;
    if (_gamesPlayedSinceLastAd < _gamesPerInterstitial) return;
    
    if (_interstitialAd != null) {
      await _interstitialAd!.show();
      _lastInterstitialShown = DateTime.now();
      _gamesPlayedSinceLastAd = 0;
      _interstitialAd = null;
    } else {
      _loadInterstitialAd();
    }
  }

  void _loadRewardedAd() {
    if (_adsRemoved) return;
    RewardedAd.load(
      adUnitId: _rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _rewardedLoadAttempts = 0;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _loadRewardedAd();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              _loadRewardedAd();
            },
          );
        },
        onAdFailedToLoad: (error) {
          _rewardedLoadAttempts++;
          if (_rewardedLoadAttempts < _maxLoadAttempts) {
            Future.delayed(
              Duration(seconds: _rewardedLoadAttempts * 2),
              _loadRewardedAd,
            );
          }
        },
      ),
    );
  }

  Future<bool> showRewardedAd() async {
    if (_rewardedAd == null) {
      _loadRewardedAd();
      return false;
    }
    bool rewardEarned = false;
    await _rewardedAd!.show(
      onUserEarnedReward: (ad, reward) {
        rewardEarned = true;
      },
    );
    _rewardedAd = null;
    return rewardEarned;
  }

  void dispose() {
    _interstitialAd?.dispose();
    _rewardedAd?.dispose();
  }
}
