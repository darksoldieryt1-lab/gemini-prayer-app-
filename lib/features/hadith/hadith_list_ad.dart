import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../core/services/ad_service.dart';

/// Banner between hadiths. It scrolls with the list and is disposed with it.
class HadithListAd extends StatefulWidget {
  const HadithListAd({super.key});

  @override
  State<HadithListAd> createState() => _HadithListAdState();
}

class _HadithListAdState extends State<HadithListAd>
    with AutomaticKeepAliveClientMixin {
  BannerAd? _ad;
  AdSize? _size;
  bool _requested = false;

  // Keeps the loaded ad when scrolled off screen, so it is not requested again
  @override
  bool get wantKeepAlive => true;

  void _load(int width) {
    if (_requested || width <= 0 || !mounted) return;
    _requested = true;
    _ad = BannerAd(
      adUnitId: AdService.bannerUnitId,
      size: AdSize.getInlineAdaptiveBannerAdSize(width, 100),
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) async {
          final size = await (ad as BannerAd).getPlatformAdSize();
          if (mounted) setState(() => _size = size);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          _ad = null;
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth.truncate();
      WidgetsBinding.instance.addPostFrameCallback((_) => _load(width));
      final ad = _ad;
      final size = _size;
      if (ad == null || size == null) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 16),
        child: Column(
          children: [
            Text('Advertisement',
                style: TextStyle(
                    fontSize: 10, color: Theme.of(context).hintColor)),
            const SizedBox(height: 4),
            SizedBox(
              width: size.width.toDouble(),
              height: size.height.toDouble(),
              child: AdWidget(ad: ad),
            ),
          ],
        ),
      );
    });
  }
}
