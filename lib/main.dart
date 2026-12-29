import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ads.dart';
import 'game.dart';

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
const allCategory=Category('all','Karışık Arena',Icons.shuffle_rounded,gold);
Category categoryById(String id) => categories.firstWhere((c)=>c.id==id,orElse:()=>allCategory);
String groupNumber(int n) => n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final prefs=await SharedPreferences.getInstance();
    final bank=await QuestionBank.load();
    runApp(ArenaApp(bank:bank,store:PlayerStore(prefs),ads:ArenaAds()));
  } catch(e) {
    runApp(MaterialApp(home:Scaffold(body:SafeArea(child:Center(child:Padding(
      padding:const EdgeInsets.all(28),
      child:Text('BilgiArena başlatılamadı. Uygulamayı kapatıp yeniden açmayı dene.\n\n$e')))))));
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
  const ArenaApp({super.key,required this.bank,required this.store,required this.ads});
  @override State<ArenaApp> createState()=>_ArenaAppState();
}
class _ArenaAppState extends State<ArenaApp> {
  late PlayerData player;
  @override void initState(){
    super.initState();
    try {player=widget.store.read();}
    catch(e) {player=const PlayerData(); debugPrint('Kayıt okunamadı: $e');}
    unawaited(widget.ads.start());
  }
  Future<void> update(PlayerData next) async {
    // Persist before confirming any earned rewards.
    await widget.store.save(next);
    if(mounted) setState(()=>player=next);
  }
  @override Widget build(BuildContext context)=>MaterialApp(
    title:'BilgiArena',debugShowCheckedModeBanner:false,
    locale:const Locale('tr','TR'),supportedLocales:const [Locale('tr','TR')],
    localizationsDelegates:GlobalMaterialLocalizations.delegates,
    theme:arenaTheme(false),darkTheme:arenaTheme(true),themeMode:player.dark?ThemeMode.dark:ThemeMode.light,
    home: ArenaHome(bank:widget.bank,ads:widget.ads,player:player,update:update),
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
class _ArenaHomeState extends State<ArenaHome> {
  int tab=0;
  bool busy=false, settingsBusy=false;
  PlayerData get player=>widget.player;
  void message(String text){if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(text)));}
  Future<void> startRound(Category category) async {
    if(busy) return;
    setState(()=>busy=true);
    try {
      final difficulty=await showModalBottomSheet<Difficulty>(context:context,isScrollControlled:true,
        showDragHandle:true,useSafeArea:true,builder:(_)=>DifficultySheet(category:category));
      if(!mounted||difficulty==null)return;
      final questions=widget.bank.round(category.id,difficulty);
      final result=await Navigator.of(context).push<RoundResult>(MaterialPageRoute(
        builder:(_)=>QuizPage(category:category,difficulty:difficulty,questions:questions)));
      if(!mounted||result==null)return;
      var updated=player.record(result);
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
  Future<void> changeTheme(bool dark) async {
    if(settingsBusy||busy)return;
    setState(()=>settingsBusy=true);
    try{await widget.update(player.copyWith(dark:dark));}
    catch(_){message('Tema kaydedilemedi.');}
    finally{if(mounted)setState(()=>settingsBusy=false);}
  }
  @override Widget build(BuildContext context){
    final screens=<Widget>[
      HomeContent(player:player,onStart:startRound,onAll:()=>setState(()=>tab=1)),
      CategoriesContent(onStart:startRound),
      StatsContent(player:player),
      ProfileContent(player:player,onTheme:changeTheme,enabled:!settingsBusy&&!busy),
    ];
    return Scaffold(
      body:SafeArea(bottom:false,child:IndexedStack(index:tab,children:screens)),
      bottomNavigationBar:SafeArea(top:false,child:Column(mainAxisSize:MainAxisSize.min,children:[
        ArenaBanner(ads:widget.ads),
        NavigationBar(selectedIndex:tab,onDestinationSelected:(index){if(!busy)setState(()=>tab=index);},
          destinations:const [
            NavigationDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home_rounded),label:'Ana Sayfa'),
            NavigationDestination(icon:Icon(Icons.grid_view_outlined),selectedIcon:Icon(Icons.grid_view_rounded),label:'Yarış'),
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
String rankName(int level)=>level<5?'Bilgi Çaylağı':level<10?'Bilgi Avcısı':level<20?'Arena Uzmanı':'Arena Ustası';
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
  final ValueChanged<Category> onStart;
  final VoidCallback onAll;
  const HomeContent({super.key,required this.player,required this.onStart,required this.onAll});
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.fromLTRB(20,18,20,20),children:[
    Row(children:[
      Container(height:44,width:44,decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xffad83ff),Color(0xff5f35c6)]),
        borderRadius:BorderRadius.circular(14)),child:const Icon(Icons.bolt_rounded,color:Colors.white,size:31)),
      const SizedBox(width:9),
      Expanded(child:Text.rich(TextSpan(style:TextStyle(fontSize:25,fontWeight:FontWeight.w900,letterSpacing:-1.1,color:Theme.of(context).colorScheme.onSurface),
        children:[const TextSpan(text:'Bilgi'),TextSpan(text:'Arena',style:TextStyle(color:Theme.of(context).colorScheme.primary))]),maxLines:1,overflow:TextOverflow.ellipsis)),
      Wallet(player.coins)
    ]),
    const SizedBox(height:21),LevelTile(player),const SizedBox(height:17),
    Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(
      gradient:const LinearGradient(colors:[Color(0xff8551e2),Color(0xff4d2a98)],begin:Alignment.topLeft,end:Alignment.bottomRight),
      borderRadius:BorderRadius.circular(25)),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('KLASİK YARIŞMA',style:TextStyle(color:Color(0xffe6dcff),fontSize:11,letterSpacing:1.2,fontWeight:FontWeight.w800)),
            SizedBox(height:7),Text('Arenaya\nhazır mısın?',style:TextStyle(color:Colors.white,fontSize:28,fontWeight:FontWeight.w900,height:1.13)),
          ])),
          Container(width:74,height:74,decoration:BoxDecoration(color:Colors.white.withValues(alpha:.13),borderRadius:BorderRadius.circular(24)),
            child:const Icon(Icons.emoji_events_rounded,size:47,color:gold)),
        ]),
        const SizedBox(height:10),const Text('10 soru • 12 kategori • XP ve jeton',style:TextStyle(color:Color(0xffeee7ff),fontSize:13)),
        const SizedBox(height:18),
        SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:()=>onStart(allCategory),
          style:FilledButton.styleFrom(backgroundColor:gold,foregroundColor:ink),
          icon:const Icon(Icons.play_arrow_rounded),label:const Text('Hemen yarış'))),
      ])),
    const SizedBox(height:19),SectionTitle('Kategoriler',action:'Tümü',onTap:onAll),
    const SizedBox(height:7),
    CategoryGrid(items:categories.take(6).toList(),onStart:onStart),
    const SizedBox(height:20),const SectionTitle('Performansın'),const SizedBox(height:10),
    Row(children:[
      Expanded(child:MetricTile(icon:Icons.check_circle_outline_rounded,color:mint,value:'%${player.accuracy}',label:'Doğruluk')),
      const SizedBox(width:10),Expanded(child:MetricTile(icon:Icons.emoji_events_outlined,color:gold,value:'${player.best}/10',label:'Rekor')),
    ]),
  ]);
}
class CategoryGrid extends StatelessWidget {
  final List<Category> items;
  final ValueChanged<Category> onStart;
  const CategoryGrid({super.key,required this.items,required this.onStart});
  @override Widget build(BuildContext context)=>LayoutBuilder(builder:(context,constraints){
    final count=constraints.maxWidth>=650?3:2;
    final tileWidth=(constraints.maxWidth-(count-1)*11)/count;
    return Wrap(spacing:11,runSpacing:11,children:[
      for(final c in items)SizedBox(width:tileWidth,child:Tile(onTap:()=>onStart(c),padding:const EdgeInsets.all(13),
        child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Container(width:39,height:39,decoration:BoxDecoration(color:c.color.withValues(alpha:.15),borderRadius:BorderRadius.circular(12)),
            child:Icon(c.icon,color:c.color,size:23)),
          const SizedBox(height:9),Text(c.name,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:14),maxLines:2),
          const SizedBox(height:3),Text('50 soru',style:TextStyle(color:Theme.of(context).colorScheme.onSurfaceVariant,fontSize:11)),
        ]))),
    ]);
  });
}
class CategoriesContent extends StatelessWidget {
  final ValueChanged<Category> onStart;
  const CategoriesContent({super.key,required this.onStart});
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[
    const PageHeading('Yarışma Arenası','İstediğin kategoriyi ve zorluk seviyeni seç.'),const SizedBox(height:20),
    Tile(onTap:()=>onStart(allCategory),child:Row(children:[
      Container(width:56,height:56,decoration:BoxDecoration(color:violet.withValues(alpha:.18),borderRadius:BorderRadius.circular(16)),
        child:const Icon(Icons.shuffle_rounded,color:gold,size:28)),
      const SizedBox(width:13),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('Karışık Arena',style:TextStyle(fontWeight:FontWeight.w900,fontSize:18)),
        Text('600 soruluk havuz',style:TextStyle(color:Theme.of(context).colorScheme.onSurfaceVariant)),
      ])),const Icon(Icons.chevron_right_rounded)
    ])),
    const SizedBox(height:20),const SectionTitle('12 kategori'),const SizedBox(height:11),
    CategoryGrid(items:categories,onStart:onStart),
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
  const StatsContent({super.key,required this.player});
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[
    const PageHeading('İstatistikler','Her yarışmada kendi rekoruna yaklaş.'),const SizedBox(height:19),
    Row(children:[Expanded(child:MetricTile(icon:Icons.sports_esports_rounded,color:violet,value:'${player.games}',label:'Yarışma')),
      const SizedBox(width:10),Expanded(child:MetricTile(icon:Icons.quiz_rounded,color:Colors.lightBlue,value:'${player.answered}',label:'Cevaplanan'))]),
    const SizedBox(height:10),
    Row(children:[Expanded(child:MetricTile(icon:Icons.check_circle_rounded,color:mint,value:'%${player.accuracy}',label:'Doğruluk')),
      const SizedBox(width:10),Expanded(child:MetricTile(icon:Icons.emoji_events_rounded,color:gold,value:'${player.best}/10',label:'En iyi skor'))]),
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
          Text(stats[1]==0?'—':'${stats[0]}/${stats[1]}',style:TextStyle(fontSize:12,color:Theme.of(context).colorScheme.onSurfaceVariant))]),
        const SizedBox(height:6),ClipRRect(borderRadius:BorderRadius.circular(8),
          child:LinearProgressIndicator(value:value,color:category.color,backgroundColor:category.color.withValues(alpha:.15),minHeight:6)),
      ]))
    ]);
  }
}
class ProfileContent extends StatelessWidget {
  final PlayerData player;
  final ValueChanged<bool> onTheme;
  final bool enabled;
  const ProfileContent({super.key,required this.player,required this.onTheme,required this.enabled});
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[
    const PageHeading('Profil','Arena yolculuğun'),const SizedBox(height:17),
    Tile(child:Column(children:[
      CircleAvatar(radius:38,backgroundColor:violet.withValues(alpha:.2),child:const Icon(Icons.person_rounded,color:violet,size:47)),
      const SizedBox(height:12),Text(rankName(player.level),style:const TextStyle(fontSize:21,fontWeight:FontWeight.w900)),
      Text('Seviye ${player.level}',style:TextStyle(color:Theme.of(context).colorScheme.onSurfaceVariant)),const SizedBox(height:9),Wallet(player.coins)
    ])),const SizedBox(height:12),LevelTile(player),const SizedBox(height:22),
    const SectionTitle('Ayarlar'),const SizedBox(height:9),
    Tile(padding:EdgeInsets.zero,child:Column(children:[
      SwitchListTile(title:const Text('Koyu tema'),subtitle:const Text('Görünümü değiştir'),secondary:const Icon(Icons.dark_mode_outlined),
        value:player.dark,onChanged:enabled?onTheme:null),
      const Divider(height:1),
      const ListTile(leading:Icon(Icons.smartphone_rounded),title:Text('Yerel kayıt'),subtitle:Text('İlerleme bu cihazda saklanır. Uygulamayı kaldırmak verileri silebilir.')),
      const Divider(height:1),
      const ListTile(leading:Icon(Icons.info_outline),title:Text('BilgiArena 1.0.0'),subtitle:Text('Test sürümü • Google AdMob test reklamları')),
    ]))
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
class QuizPage extends StatefulWidget {
  final Category category;
  final Difficulty difficulty;
  final List<Question> questions;
  const QuizPage({super.key,required this.category,required this.difficulty,required this.questions});
  @override State<QuizPage> createState()=>_QuizPageState();
}
class _QuizPageState extends State<QuizPage> {
  int index=0;
  int? selected;
  final answers=<int>[];
  bool complete=false, confirming=false;
  final scroll=ScrollController();
  Question get q=>widget.questions[index];
  int get score {
    var score=0;
    for(var i=0;i<answers.length;i++){if(answers[i]==widget.questions[i].answer)score++;}
    return score;
  }
  Future<bool> confirmExit() async {
    if(complete)return true;
    if(confirming)return false;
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
    if(selected!=null||complete)return;
    setState((){selected=i;answers.add(i);});
  }
  void next(){
    if(selected==null||complete)return;
    if(index==widget.questions.length-1){
      complete=true;
      Navigator.pop(context,RoundResult(widget.category.id,widget.difficulty,List.of(widget.questions),List.of(answers)));
    }else{
      setState((){index++;selected=null;});
      if(scroll.hasClients)scroll.jumpTo(0);
    }
  }
  @override void dispose(){scroll.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    final scheme=Theme.of(context).colorScheme;
    final answered=selected!=null;
    final isCorrect=selected==q.answer;
    return WillPopScope(onWillPop:confirmExit,child:Scaffold(
      appBar:AppBar(leading:IconButton(icon:const Icon(Icons.close_rounded),tooltip:'Yarışmadan çık',onPressed:close),
        title:Text(widget.category.name,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:18)),centerTitle:true,
        actions:[Padding(padding:const EdgeInsets.only(right:13),child:Center(child:Text('${widget.difficulty.label}',style:TextStyle(color:scheme.onSurfaceVariant,fontSize:12))))]),
      body:SafeArea(top:false,child:Column(children:[
        Padding(padding:const EdgeInsets.fromLTRB(20,8,20,12),child:Column(children:[
          Row(children:[Text('SORU ${index+1}/${widget.questions.length}',style:const TextStyle(fontWeight:FontWeight.w800,letterSpacing:1,fontSize:12)),const Spacer(),
            const Icon(Icons.check_circle_rounded,color:mint,size:18),const SizedBox(width:5),Text('$score doğru',style:const TextStyle(fontWeight:FontWeight.w700,fontSize:12))]),
          const SizedBox(height:12),ClipRRect(borderRadius:BorderRadius.circular(8),child:LinearProgressIndicator(value:(index+1)/widget.questions.length,minHeight:7,color:violet,backgroundColor:violet.withValues(alpha:.2))),
        ])),
        Expanded(child:ListView(controller:scroll,padding:const EdgeInsets.fromLTRB(20,4,20,14),children:[
          Tile(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Row(children:[Icon(categoryById(q.category).icon,color:categoryById(q.category).color,size:21),
              const SizedBox(width:7),Expanded(child:Text(categoryById(q.category).name.toUpperCase(),style:TextStyle(color:scheme.onSurfaceVariant,fontSize:11,fontWeight:FontWeight.w800,letterSpacing:.7)))]),
            const SizedBox(height:15),Text(q.prompt,style:const TextStyle(fontSize:22,height:1.25,fontWeight:FontWeight.w800)),
          ])),
          const SizedBox(height:16),
          for(var i=0;i<q.choices.length;i++)Padding(padding:const EdgeInsets.only(bottom:10),child:AnswerTile(
            letter:String.fromCharCode(65+i),text:q.choices[i],onTap:answered?null:()=>choose(i),
            state:!answered?0:i==q.answer?1:i==selected?2:3)),
          if(answered)Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:(isCorrect?mint:red).withValues(alpha:.10),
            borderRadius:BorderRadius.circular(15),border:Border.all(color:(isCorrect?mint:red).withValues(alpha:.4))),
            child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Row(children:[Icon(isCorrect?Icons.check_circle_rounded:Icons.info_outline,color:isCorrect?mint:red),
                const SizedBox(width:8),Expanded(child:Text(isCorrect?'Doğru cevap!':'Doğru cevap: ${q.choices[q.answer]}',style:const TextStyle(fontWeight:FontWeight.w800)))]),
              const SizedBox(height:6),Text(q.explanation,style:TextStyle(fontSize:13,color:scheme.onSurfaceVariant)),
            ]))
        ])),
        Padding(padding:const EdgeInsets.fromLTRB(20,6,20,12),child:SizedBox(width:double.infinity,child:FilledButton.icon(
          key:const Key('next-question'),onPressed:answered?next:null,
          icon:Icon(index+1==widget.questions.length?Icons.flag_rounded:Icons.arrow_forward_rounded),
          label:Text(index+1==widget.questions.length?'Sonucu gör':'Sonraki soru'))))
      ])),
    ));
  }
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
  RoundResult get result=>widget.result;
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
    final percentage=(result.correct*100/result.total).round();
    return WillPopScope(onWillPop:() async=>!busy,child:Scaffold(
      appBar:AppBar(automaticallyImplyLeading:false,title:const Text('Yarışma sonucu',style:TextStyle(fontWeight:FontWeight.w800))),
      body:SafeArea(top:false,child:ListView(padding:const EdgeInsets.fromLTRB(20,12,20,20),children:[
        Tile(child:Column(children:[
          Container(width:86,height:86,decoration:BoxDecoration(color:gold.withValues(alpha:.15),shape:BoxShape.circle),
            child:Icon(result.correct>=7?Icons.emoji_events_rounded:Icons.flag_circle_rounded,size:51,color:gold)),
          const SizedBox(height:13),Text(result.correct>=7?'Harika iş!':result.correct>=4?'Güzel başlangıç!':'Her soru yeni bir fırsat!',textAlign:TextAlign.center,style:const TextStyle(fontSize:23,fontWeight:FontWeight.w900)),
          const SizedBox(height:6),Text('${categoryById(result.category).name} • ${result.difficulty.label}',style:TextStyle(color:scheme.onSurfaceVariant,fontSize:13)),
          const SizedBox(height:16),Text('${result.correct}/${result.total}',style:const TextStyle(fontSize:52,fontWeight:FontWeight.w900,letterSpacing:-2)),
          Text('%$percentage doğruluk',style:TextStyle(color:scheme.onSurfaceVariant)),
          const SizedBox(height:15),ClipRRect(borderRadius:BorderRadius.circular(10),
            child:LinearProgressIndicator(value:result.correct/result.total,minHeight:9,color:mint,backgroundColor:mint.withValues(alpha:.15))),
        ])),
        const SizedBox(height:12),Row(children:[
          Expanded(child:MetricTile(icon:Icons.bolt_rounded,color:violet,value:'+${result.xp}',label:'XP kazanıldı')),
          const SizedBox(width:10),Expanded(child:MetricTile(icon:Icons.monetization_on_rounded,color:gold,value:'+${bonusClaimed?result.coins*2:result.coins}',label:'Jeton kazanıldı')),
        ]),
        const SizedBox(height:15),
        if(widget.ads.active)OutlinedButton.icon(onPressed:bonusClaimed||busy?null:doubleCoins,
          icon:Icon(bonusClaimed?Icons.check_circle_rounded:Icons.play_circle_rounded),
          label:Text(bonusClaimed?'Bonus jeton alındı':busy?'İşlem sürüyor…':earnedPending?'Bonus ödülü kaydet':'Jetonunu ikiye katla • Test reklamı')),
        const SizedBox(height:8),FilledButton.icon(onPressed:busy?null:()=>Navigator.pop(context),
          icon:const Icon(Icons.home_rounded),label:const Text('Arenaya dön')),
        const SizedBox(height:12),TextButton.icon(onPressed:()=>setState(()=>showAnswers=!showAnswers),
          icon:Icon(showAnswers?Icons.expand_less:Icons.expand_more),label:Text(showAnswers?'Cevapları gizle':'Cevapları incele')),
        if(showAnswers)...[
          for(var i=0;i<result.questions.length;i++)Padding(padding:const EdgeInsets.only(bottom:8),child:Tile(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(result.answers[i]==result.questions[i].answer?Icons.check_circle_rounded:Icons.cancel_rounded,
              color:result.answers[i]==result.questions[i].answer?mint:red,size:20),const SizedBox(width:8),
              Expanded(child:Text('${i+1}. ${result.questions[i].prompt}',style:const TextStyle(fontWeight:FontWeight.w800)))]),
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
