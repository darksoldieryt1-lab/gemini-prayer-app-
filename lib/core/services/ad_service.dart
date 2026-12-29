import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../constants/app_constants.dart';

/// Strictly ONLY 2 Google AdMob Ads:
/// 1) Non-intrusive Bottom Banner
/// 2) Streak Revive Rewarded Ad
class AdService {
  /// Set to true to show Google test ads instead of real ones.
  static const bool testAds = false;

  static String get bannerUnitId => testAds
      ? AppConstants.bannerAdUnitTest
      : AppConstants.bannerAdUnitProd;

  static String get rewardedReviveUnitId => testAds
      ? AppConstants.rewardedAdUnitTest
      : AppConstants.rewardedReviveAdUnitProd;

  static Future<void> init() async {
    try {
      await MobileAds.instance.initialize();
    } catch (_) {}
  }

  static void showStreakReviveRewardedAd({
    required VoidCallback onRewardEarned,
    required void Function(String message) onFailed,
  }) {
    RewardedAd.load(
      adUnitId: rewardedReviveUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) => ad.dispose(),
            onAdFailedToShowFullScreenContent: (ad, err) {
              ad.dispose();
              onFailed('Ad could not be shown. Please retry.');
            },
          );
          ad.show(onUserEarnedReward: (_, __) => onRewardEarned());
        },
        onAdFailedToLoad: (_) {
          onFailed('No ad available right now. Please try again shortly.');
        },
      ),
    );
  }
}
