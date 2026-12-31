import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Demo builds use only Google's sample ad units. Live builds fail closed until UMP permits requests.
class ArenaAds {
  final bool enabled;
  ArenaAds({this.enabled = true});
  static const mode=String.fromEnvironment('ADS_MODE',defaultValue:'demo');
  static const live=mode=='live';
  static const demo=mode=='demo';
  static const bannerId=live?String.fromEnvironment('ADMOB_BANNER_ID'):'ca-app-pub-3940256099942544/6300978111';
  static const interstitialId=live?String.fromEnvironment('ADMOB_INTERSTITIAL_ID'):'ca-app-pub-3940256099942544/1033173712';
  static const rewardedId=live?String.fromEnvironment('ADMOB_REWARDED_ID'):'ca-app-pub-3940256099942544/5224354917';
  final ValueNotifier<String> privacyStatus=ValueNotifier(demo?'Test reklamları • demo modu':'Reklam izinleri kontrol ediliyor…');
  bool _allowed=false,_consentBusy=false;
  int _generation=0;
  bool get privacyBusy=>_consentBusy;
  void _status(String text){if(!_disposed)privacyStatus.value=text;}
  void _clearAds(){
    _allowed=false;_generation++;
    _interstitial?.dispose();_interstitial=null;
    _rewarded?.dispose();_rewarded=null;
    _interstitialLoading=false;_rewardedLoading=false;
    if(!_disposed)ready.value=false;
  }
  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;
  bool _initialized = false, _interstitialLoading = false, _rewardedLoading = false;
  bool _disposed = false, _showing = false;
  final ValueNotifier<bool> ready = ValueNotifier(false);
  bool get active => enabled && Platform.isAndroid && !_disposed;
  bool get canLoad => active && _initialized && _allowed && !_consentBusy;
  bool get rewardAvailable => canLoad && _rewarded != null && !_showing;
  Future<void> start() async {
    if (!active||_consentBusy) return;
    if(demo){
      if(_initialized)return;
      _allowed=true;
      await _initialize();
    }else{await refreshConsent();}
  }
  Future<void> _initialize() async{
    if(!active||!_allowed)return;
    try{
      if(!_initialized){
        await MobileAds.instance.initialize();
        if(!active)return;
        _initialized=true;
      }
      if(canLoad){ready.value=true;_loadInterstitial();loadRewarded();}
    }catch(e){_status('Reklam hizmeti başlatılamadı.');debugPrint('Reklam SDK: $e');}
  }
  Future<void> refreshConsent({bool options=false}) async{
    if(!active||_consentBusy||demo||_showing)return;
    _consentBusy=true;_clearAds();
    _status('Reklam izinleri kontrol ediliyor…');
    try{
      final info=ConsentInformation.instance;
      final update=Completer<bool>();
      if(options&&await info.getPrivacyOptionsRequirementStatus()==PrivacyOptionsRequirementStatus.required){
        ConsentForm.showPrivacyOptionsForm((error){if(!update.isCompleted)update.complete(error==null);});
      }else{
        info.requestConsentInfoUpdate(ConsentRequestParameters(),
          (){
            if(_disposed){if(!update.isCompleted)update.complete(false);return;}
            ConsentForm.loadAndShowConsentFormIfRequired((error){if(!update.isCompleted)update.complete(error==null);});
          },
          (error){if(!update.isCompleted)update.complete(false);});
      }
      final success=await update.future;
      if(!active)return;
      _allowed=success&&await info.canRequestAds();
      _status(_allowed?'Reklam izin kontrolü tamamlandı':success?'Reklam isteği şu anda kapalı':'İzin kontrolü tamamlanamadı. Tekrar deneyebilirsin.');
    }catch(e){_allowed=false;_status('Reklam izin kontrolü tamamlanamadı.');debugPrint('UMP: $e');}
    finally{_consentBusy=false;}
    if(active&&_allowed)await _initialize();
  }
  void _loadInterstitial() {
    if (!canLoad || _interstitial != null || _interstitialLoading) return;
    _interstitialLoading = true;
    final generation=_generation;
    InterstitialAd.load(adUnitId: interstitialId, request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) { if(generation!=_generation||!canLoad){ad.dispose();return;} _interstitialLoading=false; _interstitial=ad; },
        onAdFailedToLoad: (_) { if(generation==_generation)_interstitialLoading=false; },
      ));
  }
  void loadRewarded() {
    if (!canLoad || _rewarded != null || _rewardedLoading) return;
    _rewardedLoading = true;
    final generation=_generation;
    RewardedAd.load(adUnitId: rewardedId, request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) { if(generation!=_generation||!canLoad){ad.dispose();return;} _rewardedLoading=false; _rewarded=ad; },
        onAdFailedToLoad: (_) { if(generation==_generation)_rewardedLoading=false; },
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
    _disposed=true;_generation++;
    _interstitial?.dispose(); _rewarded?.dispose(); ready.dispose();privacyStatus.dispose();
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
  int _generation=0;
  @override void initState() {
    super.initState();
    widget.ads.ready.addListener(_sync);
    _load();
  }
  void _sync(){
    if(!widget.ads.canLoad){
      _generation++;_retry?.cancel();_ad?.dispose();_ad=null;_attempted=false;
      if(mounted)setState(()=>_loaded=false);
    }else{_load();}
  }
  void _load() {
    if (!mounted || !widget.ads.canLoad || _attempted) return;
    _attempted=true;
    final generation=_generation;
    _ad=BannerAd(adUnitId:ArenaAds.bannerId,size:AdSize.banner, request:const AdRequest(),
      listener:BannerAdListener(
        onAdLoaded: (ad) { if (mounted&&generation==_generation&&widget.ads.canLoad) setState(() => _loaded=true); },
        onAdFailedToLoad: (ad,_) {
          if(generation!=_generation)return;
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
      padding:const EdgeInsets.symmetric(vertical:8),
      alignment:Alignment.center, height:66, child:SizedBox(width:320,height:50, child:AdWidget(ad:_ad!)));
  }
  @override void dispose() { widget.ads.ready.removeListener(_sync); _retry?.cancel(); _ad?.dispose(); super.dispose(); }
}
