import 'dart:async';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ads.dart';
import 'game.dart';
import 'progress.dart';

part 'rewards_ui.dart';
part 'improvements_ui.dart';
part 'release_ui.dart';

const ink = Color(0xff111428);
const panel = Color(0xff20243e);
const violet = Color(0xff8057df);
const gold = Color(0xffffca51);
const mint = Color(0xff20c997);
const red = Color(0xffe45869);

class Category {
  final String id, name;
  final IconData icon;
  final Color color;
  const Category(this.id,this.name,this.icon,this.color);
}
const categories = <Category>[
  Category('genel','Genel Kültür',Icons.psychology_rounded,Color(0xff9575f5)),
  Category('tarih','Tarih',Icons.account_balance_rounded,Color(0xffffba6b)),
  Category('cografya','Coğrafya',Icons.public_rounded,Color(0xff47cba1)),
  Category('bilim','Bilim',Icons.science_rounded,Color(0xff6ba9ff)),
  Category('sinema','Sinema',Icons.movie_creation_rounded,Color(0xffef7e9b)),
  Category('muzik','Müzik',Icons.music_note_rounded,Color(0xffa68af6)),
  Category('spor','Spor',Icons.sports_soccer_rounded,Color(0xff76d16d)),
  Category('teknoloji','Teknoloji',Icons.memory_rounded,Color(0xff64cee3)),
  Category('edebiyat','Edebiyat',Icons.menu_book_rounded,Color(0xffffbc72)),
  Category('doga','Doğa',Icons.park_rounded,Color(0xff7cd39c)),
  Category('sanat','Sanat',Icons.palette_rounded,Color(0xffdf88cb)),
  Category('turkiye','Türkiye',Icons.flag_rounded,Color(0xffff7c83)),
];
const allCategory=Category('all','Karışık Yarışma',Icons.shuffle_rounded,gold);
Category categoryById(String id) => categories.firstWhere((c)=>c.id==id,orElse:()=>allCategory);
String groupNumber(int n) => n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final prefs=await SharedPreferences.getInstance();
    final bank=await QuestionBank.load();
    runApp(ArenaApp(bank:bank,store:PlayerStore(prefs),ads:ArenaAds(),welcome:!(prefs.getBool('quizvion_welcome_seen_v1')??false)));
  } catch(e) {
    runApp(MaterialApp(home:Scaffold(body:SafeArea(child:Center(child:Padding(
      padding:const EdgeInsets.all(28),
      child:Text('Quizvion başlatılamadı. Uygulamayı kapatıp yeniden açmayı dene.\n\n$e')))))));
  }
}

ThemeData arenaTheme(bool dark) {
  final scheme=ColorScheme.fromSeed(seedColor:violet,brightness:dark?Brightness.dark:Brightness.light).copyWith(
    primary:dark?gold:const Color(0xff6740c7),
    onPrimary:dark?ink:Colors.white,
    surface:dark?panel:Colors.white,
    onSurface:dark?const Color(0xfff5f4fb):const Color(0xff23223a),
    onSurfaceVariant:dark?const Color(0xffafb4d0):const Color(0xff65657a),
  );
  return ThemeData(useMaterial3:true,colorScheme:scheme,
    scaffoldBackgroundColor:dark?ink:const Color(0xfff5f3fb),
    appBarTheme:AppBarTheme(backgroundColor:dark?ink:const Color(0xfff5f3fb),surfaceTintColor:Colors.transparent),
    filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(
      minimumSize:const Size(0,52),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(15)),
      textStyle:const TextStyle(fontSize:15,fontWeight:FontWeight.w800))),
    navigationBarTheme:NavigationBarThemeData(backgroundColor:scheme.surface,indicatorColor:dark?const Color(0xff50417c):const Color(0xffe8dfff),height:69,
      labelTextStyle:WidgetStateProperty.all(const TextStyle(fontSize:11,fontWeight:FontWeight.w600))),
    snackBarTheme:const SnackBarThemeData(behavior:SnackBarBehavior.floating),
  );
}
class ArenaApp extends StatefulWidget {
  final QuestionBank bank;
  final PlayerStore store;
  final ArenaAds ads;
  final bool welcome;
  const ArenaApp({super.key,required this.bank,required this.store,required this.ads,this.welcome=false});
  @override State<ArenaApp> createState()=>_ArenaAppState();
}
class _ArenaAppState extends State<ArenaApp> {
  late PlayerData player;
  late bool welcome;
  @override void initState(){
    super.initState();
    welcome=widget.welcome;
    try {
      final saved=widget.store.read();
      player=saved.touch(DateTime.now());
      if(!identical(saved.progress,player.progress)){
        unawaited(widget.store.save(player).catchError((Object e){debugPrint('Giriş serisi kaydedilemedi: $e');}));
      }
    }
    catch(e) {player=const PlayerData(); debugPrint('Kayıt okunamadı: $e');}
    if(!welcome)WidgetsBinding.instance.addPostFrameCallback((_){if(mounted)unawaited(widget.ads.start());});
  }
  Future<void> finishWelcome() async{
    try{await widget.store.prefs.setBool('quizvion_welcome_seen_v1',true);}catch(_){}
    if(!mounted)return;
    setState(()=>welcome=false);
    WidgetsBinding.instance.addPostFrameCallback((_){if(mounted)unawaited(widget.ads.start());});
  }
  Future<void> update(PlayerData next) async {
    // Persist before confirming any earned rewards.
    await widget.store.save(next);
    if(mounted) setState(()=>player=next);
  }
  @override Widget build(BuildContext context)=>MaterialApp(
    title:'Quizvion',debugShowCheckedModeBanner:false,
    locale:const Locale('tr','TR'),supportedLocales:const [Locale('tr','TR')],
    localizationsDelegates:GlobalMaterialLocalizations.delegates,
    theme:arenaTheme(false),darkTheme:arenaTheme(true),themeMode:player.dark?ThemeMode.dark:ThemeMode.light,
    home: welcome?WelcomePage(onFinish:finishWelcome):ArenaHome(bank:widget.bank,ads:widget.ads,player:player,update:update),
  );
  @override void dispose(){widget.ads.dispose();super.dispose();}
}

class ArenaHome extends StatefulWidget {
  final QuestionBank bank;
  final ArenaAds ads;
  final PlayerData player;
  final Future<void> Function(PlayerData) update;
  const ArenaHome({super.key,required this.bank,required this.ads,required this.player,required this.update});
  @override State<ArenaHome> createState()=>_ArenaHomeState();
}
class _ArenaHomeState extends State<ArenaHome> with WidgetsBindingObserver {
  int tab=0;
  bool busy=false, settingsBusy=false;
  PlayerData get player=>widget.player;
  Timer? dayTimer;
  @override void initState(){
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if(widget.ads.active)dayTimer=Timer.periodic(const Duration(seconds:30),(_)=>unawaited(refreshDate()));
  }
  @override void didChangeAppLifecycleState(AppLifecycleState state){
    if(state==AppLifecycleState.resumed)unawaited(refreshDate());
  }
  @override void dispose(){
    dayTimer?.cancel();WidgetsBinding.instance.removeObserver(this);super.dispose();
  }
  Future<void> refreshDate() async{
    if(!mounted||busy||settingsBusy)return;
    final next=player.touch(DateTime.now());
    if(identical(next.progress,player.progress))return;
    setState(()=>settingsBusy=true);
    try{await widget.update(next);}catch(e){debugPrint('Gün bilgisi kaydedilemedi: $e');}
    finally{if(mounted)setState(()=>settingsBusy=false);}
  }
  void message(String text){if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(text)));}
  void startMode(GameMode mode) => unawaited(startRound(allCategory,mode:mode));
  Future<void> startRound(Category category,{GameMode mode=GameMode.classic}) async {
    if(busy||settingsBusy) return;
    setState(()=>busy=true);
    try {
      if(mode==GameMode.review&&widget.bank.reviewCount(player.missedIds)==0){
        message('Tekrar çözülecek yanlış soru bulunmuyor.');return;
      }
      if(mode==GameMode.daily&&!player.progress.canArena(DateTime.now())){
        message('Bugünün yarışması tamamlandı. Yarın tekrar gel!');return;
      }
      Difficulty? chosen=Difficulty.mixed;
      if(mode==GameMode.classic){
        chosen=await showModalBottomSheet<Difficulty>(context:context,isScrollControlled:true,
          showDragHandle:true,useSafeArea:true,builder:(_)=>DifficultySheet(category:category));
      }else{
        final confirmed=await showModalBottomSheet<bool>(context:context,isScrollControlled:true,
          showDragHandle:true,useSafeArea:true,builder:(_)=>ModeIntro(mode:mode));
        if(confirmed!=true)return;
      }
      if(!mounted||chosen==null)return;
      final difficulty=chosen;
      final startedAt=DateTime.now();
      if(mode==GameMode.daily&&!player.progress.canArena(startedAt)){message('Bugünün yarışması tamamlandı.');return;}
      final questions=widget.bank.modeRound(mode,category.id,difficulty,date:startedAt,missedIds:player.missedIds);
      if(questions.isEmpty){message('Bu mod için soru bulunamadı.');return;}
      widget.ads.loadRewarded();
      final result=await Navigator.of(context).push<RoundResult>(MaterialPageRoute(
        builder:(_)=>QuizPage(category:category,difficulty:difficulty,questions:questions,
          mode:mode,bank:widget.bank,ads:widget.ads,startedAt:startedAt)));
      if(!mounted||result==null)return;
      var updated=player.record(result).touch(DateTime.now());
      await widget.update(updated);
      if(!mounted)return;
      widget.ads.loadRewarded();
      await Navigator.of(context).push<void>(MaterialPageRoute(builder:(_)=>ResultPage(result:result,
        ads:widget.ads, onBonus:() async {
          final next=updated.copyWith(coins:updated.coins+result.coins);
          await widget.update(next);
          updated=next;
        })));
      if(!mounted)return;
      await widget.ads.showInterstitialIfDue(updated.games);
    } catch(e) {message('İşlem tamamlanamadı. Lütfen tekrar dene.');debugPrint('$e');}
    finally {if(mounted)setState(()=>busy=false);}
  }
  Future<void> openMissed() async {
    if(busy||settingsBusy)return;
    final play=await Navigator.of(context).push<bool>(MaterialPageRoute(builder:(_)=>MissedPage(bank:widget.bank,player:player)));
    if(mounted&&play==true)startMode(GameMode.review);
  }
  Future<void> changeAvatar(int avatar) async {
    if(busy||settingsBusy)return;
    setState(()=>settingsBusy=true);
    try{await widget.update(player.copyWith(avatar:avatar));}
    catch(_){message('Avatar kaydedilemedi.');}
    finally{if(mounted)setState(()=>settingsBusy=false);}
  }
  Future<void> changeTheme(bool dark) async {
    if(settingsBusy||busy)return;
    setState(()=>settingsBusy=true);
    try{await widget.update(player.copyWith(dark:dark));}
    catch(_){message('Tema kaydedilemedi.');}
    finally{if(mounted)setState(()=>settingsBusy=false);}
  }
  Future<void> rewardAction(PlayerData Function(PlayerData,DateTime) action,String text,{bool ad=false,
    bool Function(PlayerData,DateTime)? eligible}) async{
    if(settingsBusy||busy)return;
    final now=DateTime.now(),snapshot=player;
    if(eligible!=null&&!eligible(snapshot,now)){message('Bu ödül şu anda alınamıyor.');return;}
    setState(()=>settingsBusy=true);
    try{
      if(ad&&!await widget.ads.showRewarded()){
        message('Reklam hazır değil veya tamamlanmadı. Tekrar dene.');return;
      }
      if(!mounted)return;
      await widget.update(action(snapshot,now).touch(DateTime.now()));
      message(text);
    }catch(e){message('Ödül alınamadı. Lütfen tekrar dene.');debugPrint('$e');}
    finally{if(mounted)setState(()=>settingsBusy=false);}
  }
  Future<int?> spinWheel(bool bonus) async{
    if(settingsBusy||busy)return null;
    final now=DateTime.now(),snapshot=player;
    final p=snapshot.progress.roll(now);
    if(bonus?!p.canBonusWheel(now):!p.canFreeWheel(now))return null;
    setState(()=>settingsBusy=true);
    try{
      if(bonus&&!await widget.ads.showRewarded()){
        message('Reklam hazır değil veya tamamlanmadı. Tekrar dene.');return null;
      }
      if(!mounted)return null;
      final prize=wheelRewards[Random().nextInt(wheelRewards.length)];
      await widget.update(snapshot.spinWheel(now,prize,bonus:bonus).touch(DateTime.now()));
      return prize;
    }catch(e){message('Çark ödülü kaydedilemedi.');debugPrint('$e');return null;}
    finally{if(mounted)setState(()=>settingsBusy=false);}
  }
  static const backupChannel=MethodChannel('com.doglacik.quizvion/backup');
  Future<void> exportBackup() async{
    if(busy||settingsBusy)return;
    setState(()=>settingsBusy=true);
    try{
      final saved=await backupChannel.invokeMethod<bool>('exportBackup',{
        'name':'Quizvion-${dayKey(DateTime.now())}-yedek.json','json':BackupCodec.encode(player)});
      if(saved==true)message('JSON yedeği başarıyla kaydedildi.');
    }catch(e){message('Yedek oluşturulamadı.');debugPrint('$e');}
    finally{if(mounted)setState(()=>settingsBusy=false);}
  }
  Future<void> importBackup() async{
    if(busy||settingsBusy)return;
    setState(()=>settingsBusy=true);
    try{
      final raw=await backupChannel.invokeMethod<String>('pickBackup');
      if(raw==null||!mounted)return;
      final restored=BackupCodec.decode(raw);
      final confirmed=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
        title:const Text('Yedek geri yüklensin mi?'),
        content:Text('Yedekte ${restored.games} yarışma, ${restored.xp} XP ve ${restored.coins} jeton var. Mevcut kayıtların tamamı bu yedekle değiştirilecek.'),
        actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Vazgeç')),
          FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Geri yükle'))]));
      if(confirmed!=true||!mounted)return;
      await widget.update(restored.touch(DateTime.now()));
      message('Yedek başarıyla geri yüklendi.');
    }catch(e){message('Geçersiz veya okunamayan Quizvion yedeği. Kayıtların değiştirilmedi.');debugPrint('$e');}
    finally{if(mounted)setState(()=>settingsBusy=false);}
  }
  @override Widget build(BuildContext context){
    final enabled=!settingsBusy&&!busy;
    final screens=<Widget>[
      HomeContent(player:player,bank:widget.bank,onStart:startRound,onMode:startMode,onAll:()=>setState(()=>tab=1),onRewards:()=>setState(()=>tab=2)),
      CategoriesContent(bank:widget.bank,onStart:startRound,onMode:startMode),
      RewardsContent(player:player,enabled:enabled,adsActive:widget.ads.active,
        onDaily:()=>startMode(GameMode.daily),
        onGift:()=>rewardAction((p,t)=>p.claimGift(t),'Günlük hediye alındı.'),
        onGiftBonus:()=>rewardAction((p,t)=>p.giftBonus(t),'Ekstra hediye jetonları eklendi.',ad:true,eligible:(p,t)=>p.progress.canGiftBonus(t)),
        onTask:(task)=>rewardAction((p,t)=>p.claimTask(task,t),'Görev ödülü alındı.'),
        onShield:()=>rewardAction((p,t)=>p.buyShield(t),'Seri koruma etkinleştirildi.'),
        onSpin:spinWheel),
      StatsContent(player:player,bank:widget.bank,onReview:openMissed),
      ProfileContent(player:player,onTheme:changeTheme,enabled:enabled,onExport:exportBackup,onImport:importBackup,onAvatar:changeAvatar,ads:widget.ads),
    ];
    return Scaffold(
      body:SafeArea(bottom:false,child:IndexedStack(index:tab,children:screens)),
      bottomNavigationBar:SafeArea(top:false,child:Column(mainAxisSize:MainAxisSize.min,children:[
        ArenaBanner(ads:widget.ads),
        NavigationBar(selectedIndex:tab,onDestinationSelected:(index){if(!busy&&!settingsBusy){setState(()=>tab=index);unawaited(refreshDate());}},
          destinations:const [
            NavigationDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home_rounded),label:'Ana Sayfa'),
            NavigationDestination(icon:Icon(Icons.grid_view_outlined),selectedIcon:Icon(Icons.grid_view_rounded),label:'Yarış'),
            NavigationDestination(icon:Icon(Icons.card_giftcard_outlined),selectedIcon:Icon(Icons.card_giftcard_rounded),label:'Ödüller'),
            NavigationDestination(icon:Icon(Icons.bar_chart_outlined),selectedIcon:Icon(Icons.bar_chart_rounded),label:'İstatistik'),
            NavigationDestination(icon:Icon(Icons.person_outline_rounded),selectedIcon:Icon(Icons.person_rounded),label:'Profil'),
          ])
      ])),
    );
  }
}

class Tile extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  const Tile({super.key,required this.child,this.onTap,this.padding=const EdgeInsets.all(16)});
  @override Widget build(BuildContext context){
    final scheme=Theme.of(context).colorScheme;
    return Material(color:scheme.surface,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(19),
      side:BorderSide(color:scheme.onSurface.withValues(alpha:.07))),clipBehavior:Clip.antiAlias,
      child:InkWell(onTap:onTap,child:Padding(padding:padding,child:child)));
  }
}
class SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onTap;
  const SectionTitle(this.title,{super.key,this.action,this.onTap});
  @override Widget build(BuildContext context)=>Row(children:[
    Expanded(child:Text(title,style:const TextStyle(fontSize:19,fontWeight:FontWeight.w800))),
    if(action!=null)TextButton(onPressed:onTap,child:Text(action!)),
  ]);
}
class PageHeading extends StatelessWidget {
  final String title,subtitle;
  const PageHeading(this.title,this.subtitle,{super.key});
  @override Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(title,style:const TextStyle(fontSize:29,fontWeight:FontWeight.w900,letterSpacing:-.8)),
    const SizedBox(height:5),Text(subtitle,style:TextStyle(color:Theme.of(context).colorScheme.onSurfaceVariant,fontSize:14)),
  ]);
}
class Wallet extends StatelessWidget {
  final int coins;
  const Wallet(this.coins,{super.key});
  @override Widget build(BuildContext context)=>Container(constraints:const BoxConstraints(maxWidth:120),padding:const EdgeInsets.symmetric(horizontal:11,vertical:8),
    decoration:BoxDecoration(color:Theme.of(context).colorScheme.surface,borderRadius:BorderRadius.circular(30)),
    child:Row(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.monetization_on_rounded,color:gold,size:20),
      const SizedBox(width:5),Flexible(child:Text(groupNumber(coins),overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w800)))]));
}
String rankName(int level)=>level<5?'Bilgi Çaylağı':level<10?'Bilgi Avcısı':level<15?'Bilgi Uzmanı':level<20?'Bilgi Ustası':level<30?'Bilgi Şövalyesi':level<40?'Bilgi Şampiyonu':level<50?'Bilgi Efsanesi':'Bilgi Hükümdarı';
class LevelTile extends StatelessWidget {
  final PlayerData player;
  const LevelTile(this.player,{super.key});
  @override Widget build(BuildContext context)=>Tile(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[
      Container(height:48,width:48,decoration:BoxDecoration(color:violet.withValues(alpha:.18),borderRadius:BorderRadius.circular(15)),
        child:const Icon(Icons.workspace_premium_rounded,color:gold,size:29)),
      const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('SEVİYE ${player.level}',style:const TextStyle(letterSpacing:1.1,fontSize:11,fontWeight:FontWeight.w800,color:violet)),
        Text(rankName(player.level),style:const TextStyle(fontSize:17,fontWeight:FontWeight.w800)),
      ])),Text('${groupNumber(player.xp)} XP',style:const TextStyle(fontWeight:FontWeight.w800))
    ]),
    const SizedBox(height:13),ClipRRect(borderRadius:BorderRadius.circular(8),
      child:LinearProgressIndicator(value:player.levelXp/200,minHeight:8,color:violet,backgroundColor:violet.withValues(alpha:.17))),
    const SizedBox(height:6),Text('${200-player.levelXp} XP ile sonraki seviyeye ulaş',style:TextStyle(fontSize:11,color:Theme.of(context).colorScheme.onSurfaceVariant)),
  ]));
}
class HomeContent extends StatelessWidget {
  final PlayerData player;
  final QuestionBank bank;
  final ValueChanged<Category> onStart;
  final VoidCallback onAll;
  final ValueChanged<GameMode> onMode;
  final VoidCallback onRewards;
  const HomeContent({super.key,required this.player,required this.bank,required this.onStart,required this.onMode,required this.onAll,required this.onRewards});
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.fromLTRB(20,18,20,20),children:[
    Row(children:[
      const BrandMark(size:48),
      const SizedBox(width:9),
      Expanded(child:Text.rich(TextSpan(style:TextStyle(fontSize:25,fontWeight:FontWeight.w900,letterSpacing:-1.1,color:Theme.of(context).colorScheme.onSurface),
        children:[const TextSpan(text:'Quiz'),TextSpan(text:'vion',style:TextStyle(color:Theme.of(context).colorScheme.primary))]),maxLines:1,overflow:TextOverflow.ellipsis)),
      Wallet(player.coins)
    ]),
    const SizedBox(height:21),LevelTile(player),const SizedBox(height:17),
    Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(
      gradient:const LinearGradient(colors:[Color(0xff7040cc),Color(0xff452786),Color(0xff2d1c56)],
        begin:Alignment.topLeft,end:Alignment.bottomRight),
      border:Border.all(color:const Color(0xffa991f6).withValues(alpha:.45)),
      borderRadius:BorderRadius.circular(24),
      boxShadow:[BoxShadow(color:const Color(0xff4b2e94).withValues(alpha:.20),blurRadius:18,offset:const Offset(0,6))]),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(crossAxisAlignment:CrossAxisAlignment.center,children:[
          const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('KLASİK YARIŞMA',style:TextStyle(color:Color(0xffe8ddff),fontSize:11,letterSpacing:1.1,fontWeight:FontWeight.w800)),
            SizedBox(height:7),Text('Bilgini test et!',style:TextStyle(color:Colors.white,fontSize:28,fontWeight:FontWeight.w900,height:1.13,letterSpacing:-.5)),
          ])),
          const SizedBox(width:9),
          Container(width:64,height:64,decoration:BoxDecoration(
            shape:BoxShape.circle,
            gradient:const LinearGradient(colors:[Color(0xff9575df),Color(0xff523093)]),
            border:Border.all(color:gold.withValues(alpha:.55))),
            child:const Icon(Icons.emoji_events_rounded,size:38,color:gold)),
        ]),
        const SizedBox(height:12),
        const Text('10 soru • 12 kategori • XP ve jeton',style:TextStyle(color:Color(0xffeee7ff),fontSize:13)),
        const SizedBox(height:16),
        SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:()=>onStart(allCategory),
          style:FilledButton.styleFrom(backgroundColor:gold,foregroundColor:ink),
          icon:const Icon(Icons.play_arrow_rounded),label:const Text('Hemen yarış'))),
      ])),
    const SizedBox(height:12),QuestionCountTile(bank:bank,onTap:onAll),
    const SizedBox(height:14),
    DailyArenaTile(player:player,onPlay:()=>onMode(GameMode.daily)),
    const SizedBox(height:11),Tile(onTap:onRewards,child:Row(children:[
      const Icon(Icons.local_fire_department_rounded,color:Colors.orange,size:28),const SizedBox(width:10),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('${player.progress.streak} günlük seri',style:const TextStyle(fontWeight:FontWeight.w800,fontSize:15)),
        Text('Görevler, hediyeler ve rozetler',style:TextStyle(color:Theme.of(context).colorScheme.onSurfaceVariant,fontSize:12))
      ])),const Icon(Icons.chevron_right_rounded)
    ])),
    const SizedBox(height:19),const SectionTitle('Oyun modları'),const SizedBox(height:10),ModeGrid(onMode:onMode),
    const SizedBox(height:19),SectionTitle('Kategoriler',action:'Tümü',onTap:onAll),
    const SizedBox(height:7),
    CategoryGrid(bank:bank,items:categories.take(6).toList(),onStart:onStart),
    const SizedBox(height:20),const SectionTitle('Performansın'),const SizedBox(height:10),
    Row(children:[
      Expanded(child:MetricTile(icon:Icons.check_circle_outline_rounded,color:mint,value:'%${player.accuracy}',label:'Doğruluk')),
      const SizedBox(width:10),Expanded(child:MetricTile(icon:Icons.emoji_events_outlined,color:gold,value:'${player.best}/10',label:'Klasik rekor')),
    ]),
  ]);
}
/// Match tile heights inside each row without truncating titles at large text sizes.
class BalancedTileGrid extends StatelessWidget {
  final List<Widget> children;
  final int maxColumns;
  final double gap;
  const BalancedTileGrid({super.key,required this.children,this.maxColumns=2,this.gap=11});

  @override Widget build(BuildContext context)=>LayoutBuilder(builder:(context,bounds){
    final textScale=MediaQuery.textScalerOf(context).scale(14)/14;
    // Equal-height rows already grow to accommodate wrapping text. Keep two
    // columns on typical phones even with moderately enlarged system text.
    final count=bounds.maxWidth<248||textScale>=2.0?1:
      bounds.maxWidth>=650&&textScale<1.6?maxColumns:min(2,maxColumns);
    return Column(children:[
      for(var start=0;start<children.length;start+=count)...[
        if(start>0)SizedBox(height:gap),
        IntrinsicHeight(child:Row(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          for(var col=0;col<count;col++)...[
            if(col>0)SizedBox(width:gap),
            Expanded(child:start+col<children.length?children[start+col]:const SizedBox.shrink()),
          ]
        ])),
      ]
    ]);
  });
}
class CategoryGrid extends StatelessWidget {
  final QuestionBank bank;
  final List<Category> items;
  final ValueChanged<Category> onStart;
  const CategoryGrid({super.key,required this.bank,required this.items,required this.onStart});
  @override Widget build(BuildContext context)=>BalancedTileGrid(maxColumns:3,children:[
    for(final c in items)Tile(onTap:()=>onStart(c),padding:const EdgeInsets.all(13),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Container(width:39,height:39,decoration:BoxDecoration(color:c.color.withValues(alpha:.15),borderRadius:BorderRadius.circular(12)),
          child:Icon(c.icon,color:c.color,size:23)),
        const SizedBox(height:9),Text(c.name,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:14)),
        const SizedBox(height:3),Text('${bank.countFor(c.id)} soru',style:TextStyle(color:Theme.of(context).colorScheme.onSurfaceVariant,fontSize:11)),
      ])),
  ]);
}
class CategoriesContent extends StatelessWidget {
  final QuestionBank bank;
  final ValueChanged<Category> onStart;
  final ValueChanged<GameMode> onMode;
  const CategoriesContent({super.key,required this.bank,required this.onStart,required this.onMode});
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[
    const PageHeading('Yarışmalar','İstediğin kategoriyi ve zorluk seviyeni seç.'),const SizedBox(height:15),
    QuestionCountTile(bank:bank),const SizedBox(height:14),
    Tile(onTap:()=>onStart(allCategory),child:Row(children:[
      Container(width:56,height:56,decoration:BoxDecoration(color:violet.withValues(alpha:.18),borderRadius:BorderRadius.circular(16)),
        child:const Icon(Icons.shuffle_rounded,color:gold,size:28)),
      const SizedBox(width:13),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('Karışık Yarışma',style:TextStyle(fontWeight:FontWeight.w900,fontSize:18)),
        Text('${groupNumber(bank.textCount)} metin sorusu',style:TextStyle(color:Theme.of(context).colorScheme.onSurfaceVariant)),
      ])),const Icon(Icons.chevron_right_rounded)
    ])),
    const SizedBox(height:20),const SectionTitle('Oyun modları'),const SizedBox(height:10),ModeGrid(onMode:onMode),
    const SizedBox(height:20),const SectionTitle('12 kategori'),const SizedBox(height:11),
    CategoryGrid(bank:bank,items:categories,onStart:onStart),
  ]);
}
class MetricTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value,label;
  const MetricTile({super.key,required this.icon,required this.color,required this.value,required this.label});
  @override Widget build(BuildContext context)=>Tile(padding:const EdgeInsets.all(13),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Icon(icon,color:color,size:24),const SizedBox(height:8),Text(value,style:const TextStyle(fontSize:23,fontWeight:FontWeight.w900),maxLines:1,overflow:TextOverflow.ellipsis),
    Text(label,style:TextStyle(fontSize:12,color:Theme.of(context).colorScheme.onSurfaceVariant)),
  ]));
}
class StatsContent extends StatelessWidget {
  final PlayerData player;
  final QuestionBank bank;
  final VoidCallback onReview;
  const StatsContent({super.key,required this.player,required this.bank,required this.onReview});
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[
    const PageHeading('İstatistikler','Her yarışmada kendi rekoruna yaklaş.'),const SizedBox(height:19),
    Row(children:[Expanded(child:MetricTile(icon:Icons.sports_esports_rounded,color:violet,value:'${player.games}',label:'Yarışma')),
      const SizedBox(width:10),Expanded(child:MetricTile(icon:Icons.quiz_rounded,color:Colors.lightBlue,value:'${player.answered}',label:'Cevaplanan'))]),
    const SizedBox(height:10),
    Row(children:[Expanded(child:MetricTile(icon:Icons.check_circle_rounded,color:mint,value:'%${player.accuracy}',label:'Doğruluk')),
      const SizedBox(width:10),Expanded(child:MetricTile(icon:Icons.emoji_events_rounded,color:gold,value:'${player.best}/10',label:'Klasik rekor'))]),
    const SizedBox(height:16),Tile(onTap:onReview,child:Row(children:[
      Container(width:48,height:48,decoration:BoxDecoration(color:violet.withValues(alpha:.15),borderRadius:BorderRadius.circular(14)),child:const Icon(Icons.refresh_rounded,color:violet,size:28)),
      const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('Yanlışlarım',style:TextStyle(fontWeight:FontWeight.w900,fontSize:16)),
        Text(bank.reviewCount(player.missedIds)>0?'${bank.reviewCount(player.missedIds)} kalan soru • Listeyi aç':'Henüz yanlış soru kaydedilmedi',
          style:TextStyle(fontSize:12,color:Theme.of(context).colorScheme.onSurfaceVariant))
      ])),const Icon(Icons.chevron_right_rounded),
    ])),
    const SizedBox(height:20),PerformanceTile(player:player),
    const SizedBox(height:20),PersonalRecords(player:player),
    const SizedBox(height:23),const SectionTitle('Oyun modu rekorları'),const SizedBox(height:10),
    Tile(child:Column(children:[
      for(final mode in GameMode.values)Padding(padding:const EdgeInsets.symmetric(vertical:9),child:Row(children:[
        Icon(modeIcon(mode),color:modeColor(mode),size:23),const SizedBox(width:10),
        Expanded(child:Text(mode.label,style:const TextStyle(fontWeight:FontWeight.w700))),
        Text(mode==GameMode.chain?'${player.modeBest(mode)} zincir':'${player.modeBest(mode)} doğru',style:TextStyle(color:Theme.of(context).colorScheme.onSurfaceVariant,fontWeight:FontWeight.w700))
      ])),
    ])),
    const SizedBox(height:23),const SectionTitle('Kategori başarısı'),const SizedBox(height:10),
    Tile(child:Column(children:[
      for(final c in categories)Padding(padding:const EdgeInsets.symmetric(vertical:8),child:CategoryStat(category:c,stats:player.categoryStats[c.id]??[0,0])),
    ])),
  ]);
}
class CategoryStat extends StatelessWidget {
  final Category category;
  final List<int> stats;
  const CategoryStat({super.key,required this.category,required this.stats});
  @override Widget build(BuildContext context){
    final value=stats[1]==0?0.0:stats[0]/stats[1];
    return Row(children:[
      Icon(category.icon,color:category.color,size:23),const SizedBox(width:11),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[Expanded(child:Text(category.name,style:const TextStyle(fontSize:13,fontWeight:FontWeight.w700))),
          Text(stats[1]==0?'—':'%${(value*100).round()} • ${stats[0]}/${stats[1]}',style:TextStyle(fontSize:12,color:Theme.of(context).colorScheme.onSurfaceVariant))]),
        const SizedBox(height:6),ClipRRect(borderRadius:BorderRadius.circular(8),
          child:LinearProgressIndicator(value:value,color:category.color,backgroundColor:category.color.withValues(alpha:.15),minHeight:6)),
      ]))
    ]);
  }
}
class ProfileContent extends StatelessWidget {
  final PlayerData player;
  final ValueChanged<bool> onTheme;
  final ValueChanged<int> onAvatar;
  final ArenaAds ads;
  final bool enabled;
  final VoidCallback onExport,onImport;
  const ProfileContent({super.key,required this.player,required this.onTheme,required this.enabled,required this.onExport,required this.onImport,required this.onAvatar,required this.ads});
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[
    const PageHeading('Profil','Bilgi yolculuğun'),const SizedBox(height:17),
    Tile(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(crossAxisAlignment:CrossAxisAlignment.center,children:[
        ArenaAvatar(index:player.avatar,size:64),
        const SizedBox(width:13),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('Seviye ${player.level}',style:TextStyle(fontSize:12,color:Theme.of(context).colorScheme.onSurfaceVariant)),
          Text(rankName(player.level),style:const TextStyle(fontSize:20,fontWeight:FontWeight.w900)),
          TextButton.icon(onPressed:enabled?()=>chooseAvatar(context,player.avatar,onAvatar):null,
            style:TextButton.styleFrom(padding:EdgeInsets.zero,minimumSize:const Size(0,44),alignment:Alignment.centerLeft),
            icon:const Icon(Icons.edit_outlined,size:16),label:const Text('Avatar değiştir')),
        ])),
      ]),
      const Divider(height:18),
      Row(children:[
        Expanded(child:Text('${groupNumber(player.xp)} XP',style:const TextStyle(fontSize:18,fontWeight:FontWeight.w900))),Wallet(player.coins),
      ]),
      const SizedBox(height:10),
      ClipRRect(borderRadius:BorderRadius.circular(8),child:LinearProgressIndicator(value:player.levelXp/200,minHeight:8,
        color:violet,backgroundColor:violet.withValues(alpha:.17))),
      const SizedBox(height:6),
      Text('${200-player.levelXp} XP ile sonraki seviyeye ulaş',style:TextStyle(fontSize:12,color:Theme.of(context).colorScheme.onSurfaceVariant)),
    ])),const SizedBox(height:20),
    const SectionTitle('Ayarlar'),const SizedBox(height:9),
    const ReminderTile(),const SizedBox(height:10),
    Tile(padding:EdgeInsets.zero,child:Column(children:[
      SwitchListTile(title:const Text('Koyu tema'),subtitle:const Text('Görünümü değiştir'),secondary:const Icon(Icons.dark_mode_outlined),
        value:player.dark,onChanged:enabled?onTheme:null),
      const Divider(height:1),
      const ListTile(leading:Icon(Icons.smartphone_rounded),title:Text('Yerel kayıt'),subtitle:Text('İlerleme bu cihazda saklanır. Uygulamayı kaldırmak verileri silebilir.')),
      const Divider(height:1),
      ListTile(leading:const Icon(Icons.save_alt_rounded),title:const Text('JSON yedek oluştur'),
        subtitle:const Text('İlerlemeyi bir dosyaya kaydet'),enabled:enabled,onTap:enabled?onExport:null),
      const Divider(height:1),
      ListTile(leading:const Icon(Icons.restore_rounded),title:const Text('Yedeği geri yükle'),
        subtitle:const Text('Quizvion JSON dosyası seç'),enabled:enabled,onTap:enabled?onImport:null),
      const Divider(height:1),
      const ListTile(leading:Icon(Icons.info_outline),title:Text('Quizvion 1.0.8'),subtitle:Text(ArenaAds.live?'Yayın sürümü • Google AdMob':'Test sürümü • Google AdMob test reklamları')),
    ])),
    const SizedBox(height:20),const SectionTitle('Uygulama ve destek'),const SizedBox(height:9),
    ReleaseLinks(ads:ads),
  ]);
}

class DifficultySheet extends StatefulWidget {
  final Category category;
  const DifficultySheet({super.key,required this.category});
  @override State<DifficultySheet> createState()=>_DifficultySheetState();
}
class _DifficultySheetState extends State<DifficultySheet> {
  Difficulty selected=Difficulty.mixed;
  @override Widget build(BuildContext context)=>SingleChildScrollView(padding:EdgeInsets.fromLTRB(20,3,20,24+MediaQuery.paddingOf(context).bottom),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
      Row(children:[Icon(widget.category.icon,color:widget.category.color,size:33),const SizedBox(width:10),
        Expanded(child:Text(widget.category.name,style:const TextStyle(fontSize:23,fontWeight:FontWeight.w900)))]),
      const SizedBox(height:7),Text('10 soru • Zaman sınırı yok',style:TextStyle(color:Theme.of(context).colorScheme.onSurfaceVariant)),
      const SizedBox(height:19),const Text('Zorluk seviyesi',style:TextStyle(fontWeight:FontWeight.w800,fontSize:16)),const SizedBox(height:10),
      for(final d in Difficulty.values)Padding(padding:const EdgeInsets.only(bottom:8),child:Tile(
        onTap:()=>setState(()=>selected=d),padding:const EdgeInsets.symmetric(horizontal:15,vertical:11),
        child:Row(children:[
          Icon(selected==d?Icons.radio_button_checked:Icons.radio_button_off,color:selected==d?Theme.of(context).colorScheme.primary:null),
          const SizedBox(width:11),Expanded(child:Text(d.label,style:TextStyle(fontWeight:selected==d?FontWeight.w800:FontWeight.w500))),
          Text(switch(d){Difficulty.easy=>'Başlangıç',Difficulty.medium=>'Dengeli',Difficulty.hard=>'İleri',Difficulty.mixed=>'Her seviyeden'},style:TextStyle(fontSize:12,color:Theme.of(context).colorScheme.onSurfaceVariant))
        ]))),
      const SizedBox(height:13),SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:()=>Navigator.pop(context,selected),
        icon:const Icon(Icons.play_arrow_rounded),label:const Text('Yarışmayı başlat')))
    ]));
}
IconData modeIcon(GameMode mode)=>switch(mode){
  GameMode.classic=>Icons.quiz_rounded,
  GameMode.quick=>Icons.bolt_rounded,
  GameMode.survival=>Icons.favorite_rounded,
  GameMode.millionaire=>Icons.emoji_events_rounded,
  GameMode.trueFalse=>Icons.rule_rounded,
  GameMode.daily=>Icons.calendar_today_rounded,
  GameMode.visual=>Icons.image_rounded,
  GameMode.chain=>Icons.link_rounded,
  GameMode.review=>Icons.refresh_rounded,
};
Color modeColor(GameMode mode)=>switch(mode){
  GameMode.classic=>violet,
  GameMode.quick=>const Color(0xffffc44d),
  GameMode.survival=>const Color(0xffed7189),
  GameMode.millionaire=>const Color(0xffb18bff),
  GameMode.trueFalse=>mint,
  GameMode.daily=>gold,
  GameMode.visual=>const Color(0xff5ec3e9),
  GameMode.chain=>const Color(0xfff49f59),
  GameMode.review=>violet,
};
class ModeGrid extends StatelessWidget{
  final ValueChanged<GameMode> onMode;
  const ModeGrid({super.key,required this.onMode});
  @override Widget build(BuildContext context)=>BalancedTileGrid(maxColumns:3,children:[
    for(final mode in GameMode.values.where((m)=>m!=GameMode.classic&&m!=GameMode.daily&&m!=GameMode.review))
      Tile(onTap:()=>onMode(mode),padding:const EdgeInsets.all(13),
        child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Container(width:40,height:40,decoration:BoxDecoration(color:modeColor(mode).withValues(alpha:.17),borderRadius:BorderRadius.circular(12)),
            child:Icon(modeIcon(mode),color:modeColor(mode),size:24)),
          const SizedBox(height:9),Text(mode.label,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w800)),
          const SizedBox(height:4),Text(switch(mode){
            GameMode.quick=>'60 saniye',GameMode.survival=>'3 can',
            GameMode.millionaire=>'15 soru',GameMode.trueFalse=>'10 soru',
            GameMode.classic=>'10 soru',GameMode.daily=>'10 soru',
            GameMode.visual=>'10 görsel',GameMode.chain=>'20 soru',GameMode.review=>'Tekrar çöz',
          },style:TextStyle(fontSize:12,color:Theme.of(context).colorScheme.onSurfaceVariant))
        ])),
  ]);
}

class ModeIntro extends StatelessWidget{
  final GameMode mode;
  const ModeIntro({super.key,required this.mode});
  @override Widget build(BuildContext context)=>SingleChildScrollView(padding:EdgeInsets.fromLTRB(20,8,20,24+MediaQuery.paddingOf(context).bottom),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
      Row(children:[Icon(modeIcon(mode),color:modeColor(mode),size:38),const SizedBox(width:13),
        Expanded(child:Text(mode.label,style:const TextStyle(fontSize:25,fontWeight:FontWeight.w900)))]),
      const SizedBox(height:12),Text(mode.rule,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:16)),
      const SizedBox(height:9),Text(switch(mode){
        GameMode.quick=>'60 saniyede mümkün olduğunca çok doğru cevap ver. İsteğe bağlı reklamla bir kez 15 saniye ekleyebilirsin.',
        GameMode.survival=>'Her yanlış cevap bir can götürür. Canın azalınca reklamla bir kez ekstra can kazanabilirsin.',
        GameMode.millionaire=>'5 kolay, 5 orta ve 5 zor soruyla zirveye ilerle. İlk yanlışta yarışma biter.',
        GameMode.trueFalse=>'Soruda verilen önerilen cevabın doğru mu, yanlış mı olduğuna karar ver.',
        GameMode.classic=>'10 soru çöz, XP ve jeton kazan.',
        GameMode.daily=>'Bugüne özel 10 soru. Tamamla, normal ödüle ek 50 XP ve 25 jeton kazan. Günde bir tamamlanma hakkı; joker yok.',
        GameMode.visual=>'Bayrakları ve geometrik şekilleri görsellerinden tanı. 10 soruluk görsel yarışma.',
        GameMode.chain=>'20 soru boyunca arka arkaya doğru cevaplar ver. Yanlışta zincir sıfırlanır, oyun devam eder. En uzun zincirin her adımı 5 ek XP kazandırır.',
        GameMode.review=>'Daha önce yanlış cevapladığın en çok 10 soruyu tekrar çöz. Doğru cevapladıkların listeden çıkar.',
      }),
      const SizedBox(height:10),Text(mode==GameMode.daily?'Karışık kategoriler • Her gün yenilenir.':mode==GameMode.review?'Gelişim için tekrar • Joker yok.':'Karışık kategoriler • Jokerler isteğe bağlı ödüllü reklamla açılır.',
        style:TextStyle(fontSize:12,color:Theme.of(context).colorScheme.onSurfaceVariant)),
      const SizedBox(height:19),SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:()=>Navigator.pop(context,true),
        icon:const Icon(Icons.play_arrow_rounded),label:const Text('Yarışmayı başlat'))),
    ]));
}
class QuizPage extends StatefulWidget {
  final Category category;
  final Difficulty difficulty;
  final List<Question> questions;
  final GameMode mode;
  final QuestionBank bank;
  final ArenaAds ads;
  final DateTime startedAt;
  const QuizPage({super.key,required this.category,required this.difficulty,required this.questions,
    required this.mode,required this.bank,required this.ads,required this.startedAt});
  @override State<QuizPage> createState()=>_QuizPageState();
}
class _QuizPageState extends State<QuizPage> with WidgetsBindingObserver {
  late final GameSession session;
  Timer? timer;
  bool complete=false,confirming=false,adBusy=false,foreground=true;
  final scroll=ScrollController();
  Question get q=>session.current;
  @override void initState(){
    super.initState();
    session=GameSession(widget.mode,widget.questions);
    WidgetsBinding.instance.addObserver(this);
    if(widget.mode==GameMode.quick){
      timer=Timer.periodic(const Duration(seconds:1),(_){
        if(!mounted||complete||confirming||adBusy||!foreground)return;
        if(session.tick())setState((){});
        if(session.timedOut)finish();
      });
    }
  }
  @override void didChangeAppLifecycleState(AppLifecycleState state){foreground=state==AppLifecycleState.resumed;}
  void notice(String text){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(text)));}
  Future<bool> confirmExit() async {
    if(complete)return true;
    if(confirming||adBusy)return false;
    confirming=true;
    final result=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('Yarışma bırakılsın mı?'),
      content:const Text('Bu yarışmanın puanı ve ödülleri kaydedilmeyecek.'),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Devam et')),
        FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Çık'))]));
    confirming=false;
    return result??false;
  }
  Future<void> close() async {if(await confirmExit()&&mounted)Navigator.pop(context);}
  void choose(int i){
    if(adBusy||complete)return;
    if(session.choose(i))setState((){});
  }
  void finish(){
    if(complete||!mounted)return;
    complete=true;timer?.cancel();
    Navigator.pop(context,session.result(widget.category.id,widget.difficulty,date:widget.startedAt));
  }
  void next(){
    if(!session.answered||complete||adBusy)return;
    if(session.mustEnd){finish();return;}
    if(session.advance()){
      setState((){});
      if(scroll.hasClients)scroll.jumpTo(0);
    }
  }
  Future<void> reward(bool Function() apply,String success) async{
    if(complete||adBusy)return;
    setState(()=>adBusy=true);
    try{
      final earned=await widget.ads.showRewarded();
      if(!mounted||complete)return;
      if(!earned){notice('Reklam hazır değil veya tamamlanmadı. Tekrar deneyebilirsin.');return;}
      if(apply()){setState((){});notice(success);}
      else{notice('Bu joker artık kullanılamıyor.');}
    }catch(_){notice('Reklam gösterilemedi.');}
    finally{if(mounted)setState(()=>adBusy=false);}
  }
  void swap(){
    final replacement=widget.bank.replacement(q,widget.category.id,widget.mode,session.excluded);
    if(replacement==null){notice('Kullanılabilir yedek soru yok.');return;}
    final changedLevel=replacement.difficulty!=q.difficulty;
    unawaited(reward(()=>session.useReplacement(replacement),changedLevel?'Soru değişti • Farklı zorluk seviyesi':'Soru değiştirildi.'));
  }
  Widget joker(String text,IconData icon,bool enabled,bool used,VoidCallback action){
    return ActionChip(avatar:Icon(used?Icons.check_circle_rounded:icon,size:17),
      label:Text(used?'$text ✓':text,style:const TextStyle(fontSize:11)),
      onPressed:enabled&&!adBusy&&!complete?action:null);
  }
  @override void dispose(){timer?.cancel();WidgetsBinding.instance.removeObserver(this);scroll.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    final scheme=Theme.of(context).colorScheme;
    final answered=session.answered;
    final selected=session.selected;
    final isCorrect=selected==q.answer;
    final questionNumber=session.index+1;
    final end=session.mustEnd;
    return WillPopScope(onWillPop:confirmExit,child:Scaffold(
      appBar:AppBar(leading:IconButton(icon:const Icon(Icons.close_rounded),tooltip:'Yarışmadan çık',onPressed:adBusy?null:close),
        title:Text(widget.mode==GameMode.classic?widget.category.name:widget.mode.label,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:18)),centerTitle:true,
        actions:[Padding(padding:const EdgeInsets.only(right:12),child:Center(child:Text(q.difficulty.label,style:TextStyle(color:scheme.onSurfaceVariant,fontSize:12))))]),
      body:SafeArea(top:false,child:Column(children:[
        Padding(padding:const EdgeInsets.fromLTRB(20,8,20,8),child:Column(children:[
          Row(children:[Text('SORU $questionNumber/${session.questions.length}',style:const TextStyle(fontWeight:FontWeight.w800,letterSpacing:.4,fontSize:12)),
            const Spacer(),
            if(widget.mode==GameMode.quick)...[
              Icon(Icons.timer_rounded,color:session.seconds<=10?red:gold,size:19),const SizedBox(width:4),
              Text('${session.seconds} sn',style:TextStyle(color:session.seconds<=10?red:scheme.onSurface,fontSize:13,fontWeight:FontWeight.w900)),const SizedBox(width:12)
            ],
            if(widget.mode==GameMode.survival)...[
              const Icon(Icons.favorite_rounded,color:red,size:18),const SizedBox(width:4),
              Text('${session.lives}',style:const TextStyle(fontWeight:FontWeight.w800,fontSize:13)),const SizedBox(width:12)
            ],
            const Icon(Icons.check_circle_rounded,color:mint,size:18),const SizedBox(width:5),Text('${session.score} doğru',style:const TextStyle(fontWeight:FontWeight.w700,fontSize:12))]),
          if(widget.mode==GameMode.chain)...[
            const SizedBox(height:9),
            Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:8),decoration:BoxDecoration(color:violet.withValues(alpha:.12),borderRadius:BorderRadius.circular(12)),
              child:Row(children:[
                const Icon(Icons.link_rounded,color:gold,size:20),const SizedBox(width:6),
                Expanded(child:Text('Zincir: ${session.currentChain}',style:const TextStyle(fontWeight:FontWeight.w800,fontSize:13))),
                Text('En uzun: ${session.bestChain}',style:const TextStyle(fontWeight:FontWeight.w700,fontSize:12))
              ])),
          ],
          const SizedBox(height:9),ClipRRect(borderRadius:BorderRadius.circular(8),child:LinearProgressIndicator(
            value:widget.mode==GameMode.quick?session.seconds/(session.timeUsed?75:60):questionNumber/session.questions.length,minHeight:7,color:violet,backgroundColor:violet.withValues(alpha:.2))),
        ])),
        Expanded(child:ListView(controller:scroll,padding:const EdgeInsets.fromLTRB(20,4,20,14),children:[
          if(widget.ads.active&&widget.mode!=GameMode.daily&&widget.mode!=GameMode.review)...[
            Row(children:[
              Icon(Icons.smart_display_outlined,size:17,color:scheme.onSurfaceVariant),const SizedBox(width:6),
              Expanded(child:Text(adBusy?'Reklam bekleniyor…':'Jokerler • Her biri 1 kez, ödüllü reklam ile',style:TextStyle(fontSize:11,color:scheme.onSurfaceVariant))),
            ]),
            const SizedBox(height:5),
            Wrap(spacing:6,runSpacing:2,children:[
              if(widget.mode!=GameMode.trueFalse)joker('%50',Icons.call_split_rounded,session.canHalf,session.halfUsed,
                ()=>unawaited(reward(()=>session.useHalf(),'İki yanlış seçenek kaldırıldı.'))),
              joker('Soru değiştir',Icons.swap_horiz_rounded,session.canReplace,session.replaceUsed,swap),
              if(widget.mode==GameMode.quick)joker('+15 sn',Icons.timer_rounded,session.canTime,session.timeUsed,
                ()=>unawaited(reward(session.useTime,'15 saniye eklendi.'))),
              if(widget.mode==GameMode.survival)joker('+1 can',Icons.favorite_rounded,session.canLife,session.lifeUsed,
                ()=>unawaited(reward(session.useLife,'Ekstra can kazandın.'))),
            ]),
            const SizedBox(height:8),
          ],
          Tile(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Row(children:[Icon(categoryById(q.category).icon,color:categoryById(q.category).color,size:21),
              const SizedBox(width:7),Expanded(child:Text(categoryById(q.category).name.toUpperCase(),style:TextStyle(color:scheme.onSurfaceVariant,fontSize:11,fontWeight:FontWeight.w800,letterSpacing:.7)))]),
            const SizedBox(height:15),Text(q.prompt,style:const TextStyle(fontSize:22,height:1.25,fontWeight:FontWeight.w800)),
            if(q.image!=null)...[const SizedBox(height:14),QuestionVisual(path:q.image!)],
          ])),
          const SizedBox(height:16),
          for(var i=0;i<q.choices.length;i++)
            if(!session.eliminated.contains(i))Padding(padding:const EdgeInsets.only(bottom:10),child:AnswerTile(
              letter:String.fromCharCode(65+i),text:q.choices[i],onTap:answered||adBusy?null:()=>choose(i),
              state:!answered?0:i==q.answer?1:i==selected?2:3)),
          if(answered)Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:(isCorrect?mint:red).withValues(alpha:.10),
            borderRadius:BorderRadius.circular(15),border:Border.all(color:(isCorrect?mint:red).withValues(alpha:.4))),
            child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Row(children:[Icon(isCorrect?Icons.check_circle_rounded:Icons.info_outline,color:isCorrect?mint:red),
                const SizedBox(width:8),Expanded(child:Text(isCorrect?'Doğru cevap!':'Doğru cevap: ${q.choices[q.answer]}',style:const TextStyle(fontWeight:FontWeight.w800)))]),
              const SizedBox(height:6),Text(q.explanation,style:TextStyle(fontSize:13,color:scheme.onSurfaceVariant)),
              if(session.outOfLives)...[const SizedBox(height:6),Text(session.canLife?'Canların bitti. Ekstra can jokerini kullanabilir veya sonucu görebilirsin.':'Canların bitti.',style:const TextStyle(fontWeight:FontWeight.w700))],
              if(session.wrongMillionaire)...[const SizedBox(height:6),const Text('Milyoner yarışması sona erdi.',style:TextStyle(fontWeight:FontWeight.w700))],
              if(widget.mode==GameMode.chain&&!isCorrect)...[const SizedBox(height:6),const Text('Zincir sıfırlandı. Yeni bir seri başlat!',style:TextStyle(fontWeight:FontWeight.w700))]
            ]))
        ])),
        Padding(padding:const EdgeInsets.fromLTRB(20,6,20,12),child:SizedBox(width:double.infinity,child:FilledButton.icon(
          key:const Key('next-question'),onPressed:answered&&!adBusy?next:null,
          icon:Icon(end?Icons.flag_rounded:Icons.arrow_forward_rounded),
          label:Text(end?'Sonucu gör':'Sonraki soru'))))
      ])),
    ));
  }
}
class QuestionVisual extends StatelessWidget {
  final String path;
  const QuestionVisual({super.key,required this.path});
  @override Widget build(BuildContext context)=>ClipRRect(borderRadius:BorderRadius.circular(12),child:AspectRatio(
    aspectRatio:3/2,child:Image.asset(path,fit:BoxFit.contain,semanticLabel:'Soru görseli',
      errorBuilder:(_,__,___)=>const Center(child:Text('Görsel yüklenemedi.')))));
}
class AnswerTile extends StatelessWidget {
  final String letter,text;
  final VoidCallback? onTap;
  final int state; // 0 active, 1 correct, 2 selected wrong, 3 inactive
  const AnswerTile({super.key,required this.letter,required this.text,required this.onTap,required this.state});
  @override Widget build(BuildContext context){
    final scheme=Theme.of(context).colorScheme;
    final Color? accent=state==1?mint:state==2?red:null;
    final bg=accent==null?scheme.surface:Color.alphaBlend(accent.withValues(alpha:.13),scheme.surface);
    return Material(color:bg,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16),
      side:BorderSide(color:accent??scheme.onSurface.withValues(alpha:.10),width:accent==null?1:1.6)),clipBehavior:Clip.antiAlias,
      child:InkWell(key:Key('answer-$letter'),onTap:onTap,child:Padding(
        padding:const EdgeInsets.symmetric(horizontal:13,vertical:13),
        child:Row(children:[
          Container(width:35,height:35,alignment:Alignment.center,decoration:BoxDecoration(color:(accent??violet).withValues(alpha:.15),borderRadius:BorderRadius.circular(10)),
            child:Text(letter,style:TextStyle(color:accent??scheme.onSurface,fontWeight:FontWeight.w800))),
          const SizedBox(width:11),Expanded(child:Text(text,style:TextStyle(color:state==3?scheme.onSurfaceVariant:scheme.onSurface,fontWeight:FontWeight.w700,fontSize:15))),
          if(accent!=null)...[const SizedBox(width:7),Icon(state==1?Icons.check_circle_rounded:Icons.cancel_rounded,color:accent,size:22)]
        ]))));
  }
}
class ResultPage extends StatefulWidget {
  final RoundResult result;
  final ArenaAds ads;
  final Future<void> Function() onBonus;
  const ResultPage({super.key,required this.result,required this.ads,required this.onBonus});
  @override State<ResultPage> createState()=>_ResultPageState();
}
class _ResultPageState extends State<ResultPage> {
  bool bonusClaimed=false, busy=false, earnedPending=false, showAnswers=false;
  int answerFilter=0;
  RoundResult get result=>widget.result;
  bool matchesFilter(int i)=>answerFilter==0||(answerFilter==1)==(result.answers[i]==result.questions[i].answer);
  void notice(String s){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s)));}
  Future<void> doubleCoins() async{
    if(busy||bonusClaimed)return;
    setState(()=>busy=true);
    try {
      if(!earnedPending){
        earnedPending=await widget.ads.showRewarded();
        if(!earnedPending){notice('Reklam hazır değil veya tamamlanmadı. Biraz sonra tekrar dene.');return;}
      }
      await widget.onBonus();
      if(mounted)setState((){bonusClaimed=true;earnedPending=false;});
      notice('Ekstra jetonlar hesabına eklendi.');
    }catch(_){notice('Ödül kaydedilemedi. Yeniden kaydetmeyi dene.');}
    finally {if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context){
    final scheme=Theme.of(context).colorScheme;
    final percentage=result.total==0?0:(result.correct*100/result.total).round();
    return WillPopScope(onWillPop:() async=>!busy,child:Scaffold(
      appBar:AppBar(automaticallyImplyLeading:false,title:const Text('Yarışma sonucu',style:TextStyle(fontWeight:FontWeight.w800))),
      body:SafeArea(top:false,child:ListView(padding:const EdgeInsets.fromLTRB(20,12,20,20),children:[
        Tile(child:Column(children:[
          Container(width:86,height:86,decoration:BoxDecoration(color:gold.withValues(alpha:.15),shape:BoxShape.circle),
            child:Icon(percentage>=70?Icons.emoji_events_rounded:Icons.flag_circle_rounded,size:51,color:gold)),
          const SizedBox(height:13),Text(percentage>=70?'Harika iş!':percentage>=40?'Güzel başlangıç!':'Her soru yeni bir fırsat!',textAlign:TextAlign.center,style:const TextStyle(fontSize:23,fontWeight:FontWeight.w900)),
          const SizedBox(height:6),Text('${result.mode.label} • ${categoryById(result.category).name}',textAlign:TextAlign.center,style:TextStyle(color:scheme.onSurfaceVariant,fontSize:13)),
          const SizedBox(height:4),Text(result.endReason,style:TextStyle(color:scheme.onSurfaceVariant,fontSize:12),textAlign:TextAlign.center),
          const SizedBox(height:16),Text('${result.correct}/${result.total}',style:const TextStyle(fontSize:52,fontWeight:FontWeight.w900,letterSpacing:-2)),
          Text('%$percentage doğruluk',style:TextStyle(color:scheme.onSurfaceVariant)),
          if(result.mode==GameMode.review)...[const SizedBox(height:8),Text('${result.correct} soru listeden çıkarıldı',style:const TextStyle(color:mint,fontWeight:FontWeight.w800))],
          if(result.mode==GameMode.chain)...[
            const SizedBox(height:9),Text('En uzun zincir: ${result.longestChain} • +${result.longestChain*5} XP',
              textAlign:TextAlign.center,style:const TextStyle(color:gold,fontWeight:FontWeight.w800)),
          ],
          const SizedBox(height:15),ClipRRect(borderRadius:BorderRadius.circular(10),
            child:LinearProgressIndicator(value:result.total==0?0:result.correct/result.total,minHeight:9,color:mint,backgroundColor:mint.withValues(alpha:.15))),
        ])),
        const SizedBox(height:12),Row(children:[
          Expanded(child:MetricTile(icon:Icons.bolt_rounded,color:violet,value:'+${result.xp}',label:'XP kazanıldı')),
          const SizedBox(width:10),Expanded(child:MetricTile(icon:Icons.monetization_on_rounded,color:gold,value:'+${bonusClaimed?result.coins*2:result.coins}',label:'Jeton kazanıldı')),
        ]),
        const SizedBox(height:15),
        if(widget.ads.active&&result.coins>0)OutlinedButton.icon(onPressed:bonusClaimed||busy?null:doubleCoins,
          icon:Icon(bonusClaimed?Icons.check_circle_rounded:Icons.play_circle_rounded),
          label:Text(bonusClaimed?'Bonus jeton alındı':busy?'İşlem sürüyor…':earnedPending?'Bonus ödülü kaydet':'Jetonunu ikiye katla')),
        const SizedBox(height:8),FilledButton.icon(onPressed:busy?null:()=>Navigator.pop(context),
          icon:const Icon(Icons.home_rounded),label:const Text('Ana sayfaya dön')),
        const SizedBox(height:12),TextButton.icon(onPressed:()=>setState(()=>showAnswers=!showAnswers),
          icon:Icon(showAnswers?Icons.expand_less:Icons.expand_more),label:Text(showAnswers?'Cevapları gizle':'Cevapları ve açıklamaları incele')),
        if(showAnswers)...[
          Wrap(spacing:8,runSpacing:4,children:[
            for(final entry in ['Tümü','Doğrular','Yanlışlar'].asMap().entries)
              ChoiceChip(label:Text(entry.value),selected:answerFilter==entry.key,onSelected:(_)=>setState(()=>answerFilter=entry.key)),
          ]),
          const SizedBox(height:8),
          if(!List.generate(result.questions.length,(i)=>i).any(matchesFilter))
            const Padding(padding:EdgeInsets.all(12),child:Text('Bu filtrede soru yok.')),
          for(var i=0;i<result.questions.length;i++)if(matchesFilter(i))Padding(padding:const EdgeInsets.only(bottom:8),child:Tile(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(result.answers[i]==result.questions[i].answer?Icons.check_circle_rounded:Icons.cancel_rounded,
              color:result.answers[i]==result.questions[i].answer?mint:red,size:20),const SizedBox(width:8),
              Expanded(child:Text('${i+1}. ${result.questions[i].prompt}',style:const TextStyle(fontWeight:FontWeight.w800)))]),
            if(result.questions[i].image!=null)...[const SizedBox(height:9),QuestionVisual(path:result.questions[i].image!)],
            const SizedBox(height:8),
            Text('Cevabın: ${result.questions[i].choices[result.answers[i]]}'),
            const SizedBox(height:3),Text('Doğru cevap: ${result.questions[i].choices[result.questions[i].answer]}',
              style:const TextStyle(fontWeight:FontWeight.w700)),
            const SizedBox(height:3),Text(result.questions[i].explanation,style:TextStyle(color:scheme.onSurfaceVariant,fontSize:12))
          ]))),
        ]
      ])),
    ));
  }
}
