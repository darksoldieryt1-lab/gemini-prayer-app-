import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../core/services/ad_service.dart';

class _Slot {
  BannerAd? ad;
  AdSize? size;
  int width = 0;
  int users = 0;
  DateTime? failedAt;
  final changes = ValueNotifier<int>(0);
}

/// Adaptive banner under one hadith. A few recent banners are cached, so
/// scrolling back or switching tabs does not request them again.
class HadithListAd extends StatefulWidget {
  final String hadithId;
  HadithListAd({required this.hadithId}) : super(key: ValueKey(hadithId));

  static const int _maxCached = 6;
  static final Map<String, _Slot> _cache = {};

  static _Slot _take(String id) {
    final slot = _cache.remove(id) ?? _Slot();
    _cache[id] = slot; // newest last
    slot.users++;
    for (final key in _cache.keys.toList()) {
      if (_cache.length <= _maxCached) break;
      if (_cache[key]!.users == 0) _cache.remove(key)!.ad?.dispose();
    }
    return slot;
  }

  static void disposeAll() {
    for (final slot in _cache.values) {
      slot.ad?.dispose();
    }
    _cache.clear();
  }

  @override
  State<HadithListAd> createState() => _HadithListAdState();
}

class _HadithListAdState extends State<HadithListAd> {
  late final _Slot _slot = HadithListAd._take(widget.hadithId);

  void _load(int width) {
    if (!mounted || width <= 0) return;
    final s = _slot;
    final failed = s.failedAt;
    if (failed != null && DateTime.now().difference(failed).inSeconds < 60) return;
    if (s.ad != null && s.width == width) return;
    s.ad?.dispose();
    s.size = null;
    s.failedAt = null;
    s.width = width;
    s.ad = BannerAd(
      adUnitId: AdService.bannerUnitId,
      size: AdSize.getInlineAdaptiveBannerAdSize(width, 100),
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) async {
          final size = await (ad as BannerAd).getPlatformAdSize();
          if (s.ad != ad) return;
          s.size = size;
          s.changes.value++;
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          if (s.ad != ad) return;
          s.ad = null;
          s.failedAt = DateTime.now();
        },
      ),
    )..load();
  }

  @override
  void initState() {
    super.initState();
    _slot; // create the cache entry now
  }

  @override
  void dispose() {
    _slot.users--;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth.truncate();
      WidgetsBinding.instance.addPostFrameCallback((_) => _load(width));
      return ValueListenableBuilder<int>(
        valueListenable: _slot.changes,
        builder: (context, _, __) {
          final ad = _slot.ad;
          final size = _slot.size;
          if (ad == null || size == null) return const SizedBox(height: 4);
          return Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 18),
            child: Column(
              children: [
                Text('Sponsored',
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
        },
      );
    });
  }
}
