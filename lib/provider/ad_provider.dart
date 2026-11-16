import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Centralized Ad Unit IDs for Android & iOS (Currently using Google Test IDs)
class AdHelper {
  static String get bannerAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/6300978111';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/2934735716';
    }
    throw UnsupportedError('Unsupported platform');
  }

  static String get interstitialAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/1033173712';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/4411468910';
    }
    throw UnsupportedError('Unsupported platform');
  }

  static String get rewardedAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/5224354917';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/1712485313';
    }
    throw UnsupportedError('Unsupported platform');
  }
}

// ============================================================================
// 1. AdBanner Widget
// ============================================================================
class AdBanner extends StatefulWidget {
  final AdSize adSize;

  const AdBanner({super.key, this.adSize = AdSize.banner});

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadBanner();
  }

  void _loadBanner() {
    if (kIsWeb) {
      return;
    }
    _bannerAd = BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      size: widget.adSize,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() {
            _isLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('BannerAd failed to load: $error');
          ad.dispose();
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded || _bannerAd == null || kIsWeb) {
      return const SizedBox.shrink();
    }

    return SafeArea(
      child: SizedBox(
        width: _bannerAd!.size.width.toDouble(),
        height: _bannerAd!.size.height.toDouble(),
        child: AdWidget(ad: _bannerAd!),
      ),
    );
  }
}

// ============================================================================
// 2. AdInterstitial Controller (Full-Screen Ads between Sudoku games)
// ============================================================================
class AdInterstitial {
  static InterstitialAd? _interstitialAd;
  static bool _isLoading = false;

  /// Preload the interstitial ad ahead of time (e.g., in initState)
  static void load() {
    if (_isLoading || _interstitialAd != null || kIsWeb) return;
    _isLoading = true;

    InterstitialAd.load(
      adUnitId: AdHelper.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isLoading = false;
        },
        onAdFailedToLoad: (error) {
          debugPrint('InterstitialAd failed to load: $error');
          _interstitialAd = null;
          _isLoading = false;
        },
      ),
    );
  }

  /// Show the interstitial ad and execute [onAdClosed] afterward
  static void show({VoidCallback? onAdClosed}) {
    if (_interstitialAd == null) {
      onAdClosed?.call();
      load(); // Preload for next time
      return;
    }

    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitialAd = null;
        onAdClosed?.call();
        load(); // Preload next interstitial
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('InterstitialAd failed to show: $error');
        ad.dispose();
        _interstitialAd = null;
        onAdClosed?.call();
        load();
      },
    );

    _interstitialAd!.show();
    _interstitialAd = null;
  }
}

// ============================================================================
// 3. AdRewarded Widget (Button that rewards Sudoku Hints)
// ============================================================================
class AdRewarded extends StatefulWidget {
  /// Callback triggered when the user finishes watching the ad
  final void Function(int hintsEarned) onHintEarned;
  final int hintsPerAd;
  final String label;

  const AdRewarded({super.key, required this.onHintEarned, this.hintsPerAd = 1, this.label = 'Watch Ad for +1 Hint'});

  @override
  State<AdRewarded> createState() => _AdRewardedState();
}

class _AdRewardedState extends State<AdRewarded> {
  RewardedAd? _rewardedAd;
  bool _isAdReady = false;

  @override
  void initState() {
    if (kIsWeb) {
      return;
    }
    super.initState();
    _loadRewardedAd();
  }

  void _loadRewardedAd() {
    RewardedAd.load(
      adUnitId: AdHelper.rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() {
            _rewardedAd = ad;
            _isAdReady = true;
          });
        },
        onAdFailedToLoad: (error) {
          debugPrint('RewardedAd failed to load: $error');
          if (mounted) {
            setState(() {
              _rewardedAd = null;
              _isAdReady = false;
            });
          }
        },
      ),
    );
  }

  void _showRewardedAd() {
    if (!_isAdReady || _rewardedAd == null || kIsWeb) return;

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        setState(() {
          _rewardedAd = null;
          _isAdReady = false;
        });
        _loadRewardedAd(); // Preload next hint ad
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('RewardedAd failed to show: $error');
        ad.dispose();
        setState(() {
          _rewardedAd = null;
          _isAdReady = false;
        });
        _loadRewardedAd();
      },
    );

    _rewardedAd!.show(
      onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
        // Grant the Sudoku hint(s) to the user
        widget.onHintEarned(widget.hintsPerAd);
      },
    );
  }

  @override
  void dispose() {
    _rewardedAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: _isAdReady ? _showRewardedAd : null,
      icon: const Icon(Icons.lightbulb_outline),
      label: Text(_isAdReady ? widget.label : 'Loading Hint Ad...'),
    );
  }
}
