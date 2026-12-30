part of 'main.dart';

class DailyArenaTile extends StatelessWidget {
  final PlayerData player;
  final VoidCallback onPlay;
  const DailyArenaTile({super.key,required this.player,required this.onPlay});
  @override Widget build(BuildContext context){
    final ready=player.progress.canArena(DateTime.now());
    return Tile(onTap:ready?onPlay:null,child:Row(children:[
      Container(width:53,height:53,decoration:BoxDecoration(color:gold.withValues(alpha:.15),borderRadius:BorderRadius.circular(15)),
        child:Icon(ready?Icons.emoji_events_rounded:Icons.check_circle_rounded,color:ready?gold:mint,size:30)),
      const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('Günlük Arena',style:TextStyle(fontSize:17,fontWeight:FontWeight.w900)),
        const SizedBox(height:4),Text(ready?'10 soru • Ek 50 XP + 25 jeton':'Bugün tamamlandı • Yarın yenilenir',
          style:TextStyle(fontSize:12,color:Theme.of(context).colorScheme.onSurfaceVariant)),
      ])),Icon(ready?Icons.play_circle_fill_rounded:Icons.lock_clock_rounded,color:ready?gold:mint,size:27)
    ]));
  }
}

class ArenaBadge {
  final String name,description;
  final IconData icon;
  final bool unlocked;
  const ArenaBadge(this.name,this.description,this.icon,this.unlocked);
}
List<ArenaBadge> arenaBadges(PlayerData p)=>[
  ArenaBadge('İlk adım','1 yarışma',Icons.flag_rounded,p.games>=1),
  ArenaBadge('Isınma turu','5 yarışma',Icons.bolt_rounded,p.games>=5),
  ArenaBadge('Arena müdavimi','10 yarışma',Icons.sports_esports_rounded,p.games>=10),
  ArenaBadge('Kararlı oyuncu','25 yarışma',Icons.trending_up_rounded,p.games>=25),
  ArenaBadge('Yarış tutkunu','50 yarışma',Icons.workspace_premium_rounded,p.games>=50),
  ArenaBadge('Yüzüncü yarışma','100 yarışma',Icons.emoji_events_rounded,p.games>=100),
  ArenaBadge('On doğru','10 doğru cevap',Icons.check_circle_rounded,p.correct>=10),
  ArenaBadge('Bilgi birikimi','50 doğru cevap',Icons.school_rounded,p.correct>=50),
  ArenaBadge('Bilgi ustası','100 doğru cevap',Icons.psychology_rounded,p.correct>=100),
  ArenaBadge('Keskin zihin','250 doğru cevap',Icons.lightbulb_rounded,p.correct>=250),
  ArenaBadge('Bilgi hazinesi','500 doğru cevap',Icons.diamond_rounded,p.correct>=500),
  ArenaBadge('Yükseliş','5. seviye',Icons.star_rounded,p.level>=5),
  ArenaBadge('Deneyimli','10. seviye',Icons.star_rounded,p.level>=10),
  ArenaBadge('Arena ustası','20. seviye',Icons.workspace_premium_rounded,p.level>=20),
  ArenaBadge('Şövalye','30. seviye',Icons.shield_rounded,p.level>=30),
  ArenaBadge('Hükümdar','50. seviye',Icons.emoji_events_rounded,p.level>=50),
  ArenaBadge('Kusursuz klasik','Klasikte 10 doğru',Icons.quiz_rounded,p.modeBest(GameMode.classic)>=10),
  ArenaBadge('Şimşek','Hızlı yarışta 10 doğru',Icons.flash_on_rounded,p.modeBest(GameMode.quick)>=10),
  ArenaBadge('Dirençli','Hayatta Kal: 15 doğru',Icons.favorite_rounded,p.modeBest(GameMode.survival)>=15),
  ArenaBadge('Milyoner','Milyoner: 15 doğru',Icons.emoji_events_rounded,p.modeBest(GameMode.millionaire)>=15),
  ArenaBadge('Gerçek avcısı','Doğru/Yanlış: 10 doğru',Icons.rule_rounded,p.modeBest(GameMode.trueFalse)>=10),
  ArenaBadge('Günün yıldızı','Günlük Arena: 10 doğru',Icons.calendar_today_rounded,p.modeBest(GameMode.daily)>=10),
  ArenaBadge('Üç günlük ateş','3 günlük seri',Icons.local_fire_department_rounded,p.progress.bestStreak>=3),
  ArenaBadge('Bir haftalık seri','7 günlük seri',Icons.local_fire_department_rounded,p.progress.bestStreak>=7),
  ArenaBadge('İki haftalık seri','14 günlük seri',Icons.local_fire_department_rounded,p.progress.bestStreak>=14),
  ArenaBadge('Otuz günlük seri','30 günlük seri',Icons.local_fire_department_rounded,p.progress.bestStreak>=30),
  ArenaBadge('Günlük başlangıç','1 Günlük Arena',Icons.calendar_today_rounded,p.progress.n('arenaTotal')>=1),
  ArenaBadge('Günlük usta','7 Günlük Arena',Icons.event_available_rounded,p.progress.n('arenaTotal')>=7),
  ArenaBadge('Şanslı oyuncu','5 çark ödülü',Icons.casino_rounded,p.progress.n('wheelSpins')>=5),
  ArenaBadge('Görev tamamlayıcı','10 görev ödülü',Icons.task_alt_rounded,p.progress.n('tasksClaimed')>=10),
];

class RewardsContent extends StatefulWidget{
  final PlayerData player;
  final bool enabled,adsActive;
  final VoidCallback onDaily,onGift,onGiftBonus,onShield;
  final ValueChanged<TaskSpec> onTask;
  final Future<int?> Function(bool bonus) onSpin;
  const RewardsContent({super.key,required this.player,required this.enabled,required this.adsActive,
    required this.onDaily,required this.onGift,required this.onGiftBonus,required this.onShield,required this.onTask,required this.onSpin});
  @override State<RewardsContent> createState()=>_RewardsContentState();
}
class _RewardsContentState extends State<RewardsContent> with SingleTickerProviderStateMixin {
  int section=0;
  late final AnimationController wheelController;
  double startAngle=0,endAngle=0;
  int? latestPrize;
  bool spinning=false;
  @override void initState(){
    super.initState();
    wheelController=AnimationController(vsync:this,duration:const Duration(milliseconds:2200));
  }
  @override void dispose(){wheelController.dispose();super.dispose();}
  Future<void> spin(bool bonus) async{
    if(spinning||!widget.enabled)return;
    setState(()=>spinning=true);
    try{
      final prize=await widget.onSpin(bonus);
      if(!mounted||prize==null)return;
      final step=2*pi/wheelRewards.length;
      final target=(-(wheelRewards.indexOf(prize)+.5)*step)%(2*pi);
      startAngle=endAngle;
      endAngle=startAngle+4*2*pi+((target-startAngle%(2*pi)+2*pi)%(2*pi));
      await wheelController.forward(from:0).orCancel;
      if(mounted)setState(()=>latestPrize=prize);
    }catch(e){debugPrint('Çark: $e');}
    finally{if(mounted)setState(()=>spinning=false);}
  }
  @override Widget build(BuildContext context){
    final p=widget.player;
    final now=DateTime.now(),progress=p.progress.roll(now);
    final badges=arenaBadges(p);
    return ListView(padding:const EdgeInsets.fromLTRB(20,20,20,22),children:[
      Row(children:[const Expanded(child:PageHeading('Ödüller','Her gün yeni bir hedef.')),Wallet(p.coins)]),
      const SizedBox(height:15),
      Wrap(spacing:8,runSpacing:4,children:[
        for(final entry in ['Ödüller','Görevler','Rozetler'].asMap().entries)
          ChoiceChip(label:Text(entry.value),selected:section==entry.key,onSelected:(_){if(!spinning)setState(()=>section=entry.key);})
      ]),
      const SizedBox(height:15),
      if(section==0)...[
        DailyArenaTile(player:p,onPlay:widget.onDaily),
        const SizedBox(height:12),streakTile(progress),
        const SizedBox(height:15),giftTile(progress,now),
        const SizedBox(height:15),wheelTile(progress,now),
      ]else if(section==1)...[
        const SectionTitle('Günlük görevler'),const SizedBox(height:9),
        for(final t in dailyTasks)taskTile(t,progress),
        const SizedBox(height:18),const SectionTitle('Haftalık görevler'),const SizedBox(height:9),
        for(final t in weeklyTasks)taskTile(t,progress),
        const SizedBox(height:8),Text('Günlük görevler her gün, haftalık görevler pazartesi günü yenilenir.',
          style:TextStyle(fontSize:12,color:Theme.of(context).colorScheme.onSurfaceVariant)),
      ]else...[
        Tile(child:Row(children:[
          const Icon(Icons.workspace_premium_rounded,color:gold,size:40),const SizedBox(width:12),
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('${badges.where((b)=>b.unlocked).length} / 30 rozet',style:const TextStyle(fontSize:20,fontWeight:FontWeight.w900)),
            const SizedBox(height:6),LinearProgressIndicator(value:badges.where((b)=>b.unlocked).length/30,color:gold),
          ])),
        ])),
        const SizedBox(height:12),
        LayoutBuilder(builder:(context,bounds){
          final width=(bounds.maxWidth-10)/2;
          return Wrap(spacing:10,runSpacing:10,children:[
            for(final b in badges)SizedBox(width:width,child:Tile(padding:const EdgeInsets.all(12),child:Column(
              crossAxisAlignment:CrossAxisAlignment.start,children:[
                Container(width:44,height:44,decoration:BoxDecoration(color:(b.unlocked?gold:Colors.grey).withValues(alpha:.14),borderRadius:BorderRadius.circular(13)),
                  child:Icon(b.unlocked?b.icon:Icons.lock_outline_rounded,color:b.unlocked?gold:Colors.grey,size:25)),
                const SizedBox(height:9),Text(b.name,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:14)),
                const SizedBox(height:4),Text(b.description,style:TextStyle(fontSize:11,color:Theme.of(context).colorScheme.onSurfaceVariant)),
              ]))),
          ]);
        }),
      ]
    ]);
  }
  Widget streakTile(ArenaProgress p)=>Tile(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[const Icon(Icons.local_fire_department_rounded,color:Colors.orange,size:39),const SizedBox(width:10),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('${p.streak} günlük giriş serisi',style:const TextStyle(fontSize:19,fontWeight:FontWeight.w900)),
        Text('En uzun: ${p.bestStreak} gün',style:TextStyle(fontSize:12,color:Theme.of(context).colorScheme.onSurfaceVariant))
      ]))]),
    const SizedBox(height:12),
    Text(p.shield?'Seri koruma hazır. Bir günlük arayı korur.':'Bir gün giriş yapmayı unutursan serini korumak için 100 jetonla kalkan al.'),
    const SizedBox(height:10),SizedBox(width:double.infinity,child:OutlinedButton.icon(
      onPressed:widget.enabled&&!p.shield&&widget.player.coins>=100?widget.onShield:null,
      icon:Icon(p.shield?Icons.verified_user_rounded:Icons.shield_outlined,color:p.shield?mint:null),
      label:Text(p.shield?'Seri koruma etkin':'Seri koruma al • 100 jeton'))),
  ]));
  Widget giftTile(ArenaProgress p,DateTime now){
    final claimedToday=!p.canGift(now);
    final completed=claimedToday&&p.giftIndex==0&&p.giftClaims>0?7:p.giftIndex;
    final scheme=Theme.of(context).colorScheme;
    return Tile(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const SectionTitle('7 günlük hediye'),const SizedBox(height:12),
      LayoutBuilder(builder:(context,bounds){
        final cols=bounds.maxWidth>=320?4:3;
        final width=(bounds.maxWidth-(cols-1)*7)/cols;
        return Wrap(spacing:7,runSpacing:7,children:[
          for(var i=0;i<giftRewards.length;i++)Container(width:width,padding:const EdgeInsets.fromLTRB(5,10,5,10),
            decoration:BoxDecoration(color:(i<completed?mint:i==completed?gold:violet).withValues(alpha:.12),borderRadius:BorderRadius.circular(12),
              border:Border.all(color:i==completed?gold.withValues(alpha:.7):Colors.transparent)),
            child:Column(children:[
              Text('${i+1}. gün',style:TextStyle(fontSize:11,color:scheme.onSurfaceVariant)),
              const SizedBox(height:6),Icon(i<completed?Icons.check_circle_rounded:Icons.card_giftcard_rounded,color:i<completed?mint:gold,size:23),
              const SizedBox(height:5),Text('+${giftRewards[i]}',style:const TextStyle(fontWeight:FontWeight.w900,fontSize:14))
            ])),
        ]);
      }),
      const SizedBox(height:11),SizedBox(width:double.infinity,child:FilledButton.icon(
        onPressed:widget.enabled&&!claimedToday?widget.onGift:null,
        icon:Icon(claimedToday?Icons.check_rounded:Icons.card_giftcard_rounded),
        label:Text(claimedToday?'Bugünkü hediye alındı':'${p.nextGift} jeton al'))),
      if(widget.adsActive&&claimedToday)...[
        const SizedBox(height:8),SizedBox(width:double.infinity,child:OutlinedButton.icon(
          onPressed:widget.enabled&&p.canGiftBonus(now)?widget.onGiftBonus:null,icon:const Icon(Icons.play_circle_outline),
          label:Text(p.canGiftBonus(now)?'Hediyeyi ikiye katla • Reklam':'Hediye bonusu alındı'))),
      ]
    ]));
  }
  Widget wheelTile(ArenaProgress p,DateTime now)=>Tile(child:Column(children:[
    const SectionTitle('Arena ödül çarkı'),const SizedBox(height:12),
    LayoutBuilder(builder:(context,bounds){
      final size=min(bounds.maxWidth,245.0);
      return SizedBox(width:size,height:size+18,child:Stack(alignment:Alignment.center,children:[
        Positioned(top:15,left:0,right:0,child:AnimatedBuilder(animation:wheelController,builder:(context,child){
          final fraction=Curves.easeOutQuart.transform(wheelController.value);
          final angle=startAngle+(endAngle-startAngle)*fraction;
          return Transform.rotate(angle:angle,child:child);
        },child:SizedBox(width:size,height:size,child:const CustomPaint(painter:WheelPainter())))),
        const Positioned(top:0,child:Icon(Icons.arrow_drop_down_rounded,size:40,color:gold)),
      ]));
    }),
    const SizedBox(height:5),
    Text(spinning?'Çark çevriliyor…':latestPrize!=null?'Kazandın: +$latestPrize jeton':'Her gün 1 ücretsiz çevirme',
      style:TextStyle(fontWeight:FontWeight.w800,color:latestPrize!=null?mint:null)),
    const SizedBox(height:10),SizedBox(width:double.infinity,child:FilledButton.icon(
      onPressed:widget.enabled&&!spinning&&p.canFreeWheel(now)?()=>spin(false):null,
      icon:const Icon(Icons.refresh_rounded),label:Text(p.canFreeWheel(now)?'Ücretsiz çevir':'Ücretsiz hak kullanıldı'))),
    if(widget.adsActive)...[const SizedBox(height:8),SizedBox(width:double.infinity,child:OutlinedButton.icon(
      onPressed:widget.enabled&&!spinning&&p.canBonusWheel(now)?()=>spin(true):null,
      icon:const Icon(Icons.play_circle_outline),label:const Text('Ekstra çevir • Reklam')))],
  ]));
  Widget taskTile(TaskSpec task,ArenaProgress p){
    final progress=p.n(task.metric),claimed=p.claimed(task);
    return Padding(padding:const EdgeInsets.only(bottom:10),child:Tile(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Expanded(child:Text(task.title,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w800))),
        if(claimed)const Icon(Icons.check_circle_rounded,color:mint)]),
      const SizedBox(height:8),LinearProgressIndicator(value:min(progress/task.goal,1.0),color:claimed?mint:violet),
      const SizedBox(height:6),Row(children:[
        Expanded(child:Text('${min(progress,task.goal)}/${task.goal} • +${task.xp} XP • +${task.coins} jeton',
          style:TextStyle(fontSize:12,color:Theme.of(context).colorScheme.onSurfaceVariant))),
        TextButton(onPressed:widget.enabled&&p.canClaim(task)?()=>widget.onTask(task):null,child:Text(claimed?'Alındı':'Ödülü al'))
      ])
    ])));
  }
}

class WheelPainter extends CustomPainter {
  const WheelPainter();
  @override void paint(Canvas canvas,Size size){
    final center=size.center(Offset.zero),radius=min(size.width,size.height)/2-4;
    final rect=Rect.fromCircle(center:center,radius:radius);
    final step=2*pi/wheelRewards.length;
    const colors=[Color(0xff6c42c2),Color(0xffb88628),Color(0xff4d7bc0),Color(0xffb84876),
      Color(0xff358d79),Color(0xff8553bc),Color(0xffb77232),Color(0xff3f5489)];
    for(var i=0;i<wheelRewards.length;i++){
      final start=-pi/2+i*step,mid=start+step/2;
      canvas.drawArc(rect,start,step,true,Paint()..color=colors[i]);
      canvas.drawArc(rect,start,step,true,Paint()..style=PaintingStyle.stroke..strokeWidth=1.5..color=Colors.white.withValues(alpha:.55));
      final label=TextPainter(text:TextSpan(text:'${wheelRewards[i]}',style:const TextStyle(
        fontSize:15,fontWeight:FontWeight.w900,color:Colors.white)),textDirection:TextDirection.ltr)..layout();
      final position=center+Offset(cos(mid),sin(mid))*radius*.70;
      label.paint(canvas,position-Offset(label.width/2,label.height/2));
    }
    canvas.drawCircle(center,radius,Paint()..style=PaintingStyle.stroke..strokeWidth=4..color=gold);
    canvas.drawCircle(center,21,Paint()..color=ink);
    canvas.drawCircle(center,21,Paint()..style=PaintingStyle.stroke..strokeWidth=2..color=gold);
    final star=TextPainter(text:const TextSpan(text:'★',style:TextStyle(fontSize:21,color:gold)),textDirection:TextDirection.ltr)..layout();
    star.paint(canvas,center-Offset(star.width/2,star.height/2));
  }
  @override bool shouldRepaint(covariant WheelPainter oldDelegate)=>false;
}
