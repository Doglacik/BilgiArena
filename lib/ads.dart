import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// This build uses only Google's Android demonstration ad IDs.
class ArenaAds {
  final bool enabled;
  ArenaAds({this.enabled = true});
  static const bannerId = 'ca-app-pub-3940256099942544/6300978111';
  static const interstitialId = 'ca-app-pub-3940256099942544/1033173712';
  static const rewardedId = 'ca-app-pub-3940256099942544/5224354917';
  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;
  bool _initialized = false, _interstitialLoading = false, _rewardedLoading = false;
  bool _disposed = false, _showing = false;
  final ValueNotifier<bool> ready = ValueNotifier(false);
  bool get active => enabled && Platform.isAndroid && !_disposed;
  bool get canLoad => active && _initialized;
  bool get rewardAvailable => canLoad && _rewarded != null && !_showing;
  Future<void> start() async {
    if (!active || _initialized) return;
    try {
      await MobileAds.instance.initialize();
      if (!active) return;
      _initialized = true;
      ready.value = true;
      _loadInterstitial();
      loadRewarded();
    } catch (e) { debugPrint('Test reklamı başlatılamadı: $e'); }
  }
  void _loadInterstitial() {
    if (!canLoad || _interstitial != null || _interstitialLoading) return;
    _interstitialLoading = true;
    InterstitialAd.load(adUnitId: interstitialId, request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) { _interstitialLoading=false; if (!active) { ad.dispose(); return; } _interstitial=ad; },
        onAdFailedToLoad: (_) { _interstitialLoading=false; },
      ));
  }
  void loadRewarded() {
    if (!canLoad || _rewarded != null || _rewardedLoading) return;
    _rewardedLoading = true;
    RewardedAd.load(adUnitId: rewardedId, request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) { _rewardedLoading=false; if (!active) { ad.dispose(); return; } _rewarded=ad; },
        onAdFailedToLoad: (_) { _rewardedLoading=false; },
      ));
  }
  Future<void> showInterstitialIfDue(int rounds) async {
    if (!canLoad || _showing) return;
    if (rounds <= 0 || rounds % 3 != 0) { _loadInterstitial(); return; }
    final ad = _interstitial;
    if (ad == null) { _loadInterstitial(); return; }
    _interstitial = null;
    _showing = true;
    final done = Completer<void>();
    void finish() {
      if (done.isCompleted) return;
      ad.dispose(); _showing=false; _loadInterstitial(); done.complete();
    }
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (_) => finish(),
      onAdFailedToShowFullScreenContent: (_, __) => finish(),
    );
    try { await ad.show(); } catch (_) { finish(); }
    await done.future;
  }
  Future<bool> showRewarded() async {
    if (!rewardAvailable) { loadRewarded(); return false; }
    final ad = _rewarded!;
    _rewarded = null;
    _showing=true;
    var earned = false;
    final done = Completer<bool>();
    void finish() {
      if (done.isCompleted) return;
      ad.dispose(); _showing=false; loadRewarded(); done.complete(earned);
    }
    ad.fullScreenContentCallback=FullScreenContentCallback(
      onAdDismissedFullScreenContent: (_) => finish(),
      onAdFailedToShowFullScreenContent: (_, __) => finish(),
    );
    try { await ad.show(onUserEarnedReward: (_, __) { earned=true; }); }
    catch (_) { finish(); }
    return done.future;
  }
  void dispose() {
    _disposed=true;
    _interstitial?.dispose(); _rewarded?.dispose(); ready.dispose();
  }
}
class ArenaBanner extends StatefulWidget {
  final ArenaAds ads;
  const ArenaBanner({super.key, required this.ads});
  @override State<ArenaBanner> createState() => _ArenaBannerState();
}
class _ArenaBannerState extends State<ArenaBanner> {
  BannerAd? _ad;
  Timer? _retry;
  bool _loaded=false, _attempted=false;
  @override void initState() {
    super.initState();
    widget.ads.ready.addListener(_load);
    _load();
  }
  void _load() {
    if (!mounted || !widget.ads.canLoad || _attempted) return;
    _attempted=true;
    _ad=BannerAd(adUnitId:ArenaAds.bannerId,size:AdSize.banner, request:const AdRequest(),
      listener:BannerAdListener(
        onAdLoaded: (_) { if (mounted) setState(() => _loaded=true); },
        onAdFailedToLoad: (ad,_) {
          ad.dispose(); _ad=null;
          if (mounted) {
            setState(() => _loaded=false);
            _retry?.cancel();
            _retry=Timer(const Duration(seconds:30), () { _attempted=false; _load(); });
          }
        },
      ))..load();
  }
  @override Widget build(BuildContext context) {
    if (!_loaded || _ad==null || MediaQuery.sizeOf(context).width < 320) return const SizedBox.shrink();
    return Container(color:Theme.of(context).colorScheme.surface,
      padding:const EdgeInsets.only(top:3,bottom:3),
      alignment:Alignment.center, height:56, child:SizedBox(width:320,height:50, child:AdWidget(ad:_ad!)));
  }
  @override void dispose() { widget.ads.ready.removeListener(_load); _retry?.cancel(); _ad?.dispose(); super.dispose(); }
}
