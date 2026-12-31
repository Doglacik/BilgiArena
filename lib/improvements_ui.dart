part of 'main.dart';

class QuestionCountTile extends StatelessWidget {
  final QuestionBank bank;
  final VoidCallback? onTap;
  const QuestionCountTile({super.key,required this.bank,this.onTap});
  @override Widget build(BuildContext context)=>Tile(onTap:onTap,child:Row(children:[
    Container(width:46,height:46,decoration:BoxDecoration(color:violet.withValues(alpha:.15),borderRadius:BorderRadius.circular(14)),
      child:const Icon(Icons.library_books_rounded,color:violet,size:27)),
    const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text('${groupNumber(bank.questions.length)} toplam soru',style:const TextStyle(fontSize:19,fontWeight:FontWeight.w900)),
      Text('${groupNumber(bank.textCount)} metin • ${bank.visualCount} görsel',style:TextStyle(color:Theme.of(context).colorScheme.onSurfaceVariant,fontSize:12)),
    ])),if(onTap!=null)const Icon(Icons.chevron_right_rounded),
  ]));
}

class MissedPage extends StatelessWidget {
  final QuestionBank bank;
  final PlayerData player;
  const MissedPage({super.key,required this.bank,required this.player});
  @override Widget build(BuildContext context){
    final questions=bank.reviewQuestions(player.missedIds);
    return Scaffold(appBar:AppBar(title:const Text('Yanlışlarım',style:TextStyle(fontWeight:FontWeight.w800))),
      body:SafeArea(child:Column(children:[
        Padding(padding:const EdgeInsets.fromLTRB(20,8,20,12),child:Tile(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('${questions.length} kalan yanlış soru',style:const TextStyle(fontSize:23,fontWeight:FontWeight.w900)),
          const SizedBox(height:6),Text(questions.isEmpty?'Yanlış soru kalmadı. Yeni yarışmalarla bilgini geliştir.':'En çok 10 soruyu tekrar çöz. Doğru cevapladığın soru bu listeden çıkar.',
            style:TextStyle(color:Theme.of(context).colorScheme.onSurfaceVariant)),
          if(questions.isNotEmpty)...[const SizedBox(height:14),SizedBox(width:double.infinity,child:FilledButton.icon(
            onPressed:()=>Navigator.pop(context,true),icon:const Icon(Icons.refresh_rounded),label:const Text('Yanlışları tekrar çöz')))],
        ]))),
        Expanded(child:questions.isEmpty?const Center(child:Icon(Icons.check_circle_outline,color:mint,size:65)):
          ListView.builder(padding:const EdgeInsets.fromLTRB(20,0,20,20),itemCount:questions.length,itemBuilder:(context,i){
            final q=questions[i],c=categoryById(q.category);
            return Padding(padding:const EdgeInsets.only(bottom:9),child:Tile(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Row(children:[Icon(c.icon,color:c.color,size:18),const SizedBox(width:7),Expanded(child:Text(c.name,style:TextStyle(color:Theme.of(context).colorScheme.onSurfaceVariant,fontSize:12)))]),
              const SizedBox(height:8),Text(q.prompt,style:const TextStyle(fontWeight:FontWeight.w700)),
              if(q.image!=null)...[const SizedBox(height:8),SizedBox(width:135,child:QuestionVisual(path:q.image!))],
            ])));
          })),
      ])));
  }
}

class PerformanceTile extends StatefulWidget {
  final PlayerData player;
  const PerformanceTile({super.key,required this.player});
  @override State<PerformanceTile> createState()=>_PerformanceTileState();
}
class _PerformanceTileState extends State<PerformanceTile>{
  int period=7;
  @override Widget build(BuildContext context){
    final now=DateTime.now(),today=DateTime.utc(now.year,now.month,now.day);
    final dates=List.generate(period,(i)=>today.subtract(Duration(days:period-i-1)));
    final values=dates.map((d)=>widget.player.dailyStats[dayKey(d)]??[0,0,0,0]).toList();
    int sum(int index)=>values.fold(0,(n,v)=>n+v[index]);
    final played=sum(0),right=sum(1),answered=sum(2),xp=sum(3);
    final maxGames=max(1,values.fold<int>(0,(n,v)=>max(n,v[0])));
    final scheme=Theme.of(context).colorScheme;
    return Tile(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('Performans grafiği',style:TextStyle(fontSize:18,fontWeight:FontWeight.w900)),
      const SizedBox(height:8),
      Wrap(spacing:8,children:[for(final d in [7,30])ChoiceChip(label:Text('$d gün'),selected:period==d,onSelected:(_)=>setState(()=>period=d))]),
      const SizedBox(height:10),
      Text('$played yarışma • +$xp XP',style:const TextStyle(fontSize:18,fontWeight:FontWeight.w800)),
      Text(answered==0?'Henüz bu dönemde yarışma kaydı yok.':'$right / $answered doğru • %${(right*100/answered).round()} başarı',style:TextStyle(color:scheme.onSurfaceVariant,fontSize:12)),
      const SizedBox(height:18),
      SizedBox(height:85,child:Row(crossAxisAlignment:CrossAxisAlignment.end,children:[
        for(var i=0;i<values.length;i++)Expanded(child:Tooltip(message:'${dates[i].day}.${dates[i].month}: ${values[i][0]} yarışma',
          child:Padding(padding:EdgeInsets.symmetric(horizontal:period==7?4:1),child:Column(mainAxisAlignment:MainAxisAlignment.end,children:[
            if(period==7)Text('${values[i][0]}',style:TextStyle(fontSize:10,color:scheme.onSurfaceVariant)),
            const SizedBox(height:2),
            Container(height:values[i][0]==0?3:55*values[i][0]/maxGames,width:double.infinity,
              decoration:BoxDecoration(color:values[i][0]==0?scheme.onSurface.withValues(alpha:.12):violet,borderRadius:BorderRadius.circular(4))),
          ])))),
      ])),
      const SizedBox(height:6),Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
        Text('${dates.first.day}.${dates.first.month}',style:TextStyle(color:scheme.onSurfaceVariant,fontSize:11)),
        Text('${dates.last.day}.${dates.last.month}',style:TextStyle(color:scheme.onSurfaceVariant,fontSize:11)),
      ]),
      const SizedBox(height:8),Text('Sütunlar: günlük yarışma sayısı. Tarihli kayıtlar 1.0.4 ile başlar.',style:TextStyle(color:scheme.onSurfaceVariant,fontSize:11)),
    ]));
  }
}

class PersonalRecords extends StatelessWidget{
  final PlayerData player;
  const PersonalRecords({super.key,required this.player});
  @override Widget build(BuildContext context){
    final played=categories.where((c)=>(player.categoryStats[c.id]?[1]??0)>0).toList()
      ..sort((a,b){
        final x=player.categoryStats[a.id]!,y=player.categoryStats[b.id]!;
        final cmp=(y[0]*x[1]).compareTo(x[0]*y[1]);
        return cmp!=0?cmp:y[1].compareTo(x[1]);
      });
    final best=played.isEmpty?null:played.first;
    final bestStats=best==null?null:player.categoryStats[best.id];
    final bestPercent=bestStats==null?0:(bestStats[0]*100/bestStats[1]).round();
    return Tile(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('Kişisel rekorlar',style:TextStyle(fontWeight:FontWeight.w900,fontSize:18)),
      const SizedBox(height:10),
      _record(Icons.star_rounded,gold,'En başarılı kategori',best==null?'Henüz yok':'${best.name} • %${bestPercent}'),
      _record(Icons.link_rounded,violet,'En uzun doğru zinciri','${player.modeBest(GameMode.chain)}'),
      _record(Icons.check_circle_rounded,mint,'Toplam doğru cevap',groupNumber(player.correct)),
      _record(Icons.bolt_rounded,gold,'Toplam XP',groupNumber(player.xp)),
    ]));
  }
  Widget _record(IconData icon,Color color,String label,String value)=>Padding(padding:const EdgeInsets.symmetric(vertical:7),child:Row(children:[
    Icon(icon,color:color,size:22),const SizedBox(width:10),Expanded(flex:5,child:Text(label)),const SizedBox(width:8),Expanded(flex:4,child:Text(value,textAlign:TextAlign.end,style:const TextStyle(fontWeight:FontWeight.w800))),
  ]));
}

const _avatarIcons=[Icons.person_rounded,Icons.psychology_rounded,Icons.bolt_rounded,Icons.emoji_events_rounded,Icons.rocket_launch_rounded,Icons.auto_awesome_rounded,Icons.school_rounded,Icons.shield_rounded];
const _avatarColors=[violet,Color(0xff6ba9ff),gold,Color(0xfff59e63),mint,Color(0xffdf88cb),Color(0xff64cee3),Color(0xffe45869)];
const _avatarNames=['Klasik','Zihin','Şimşek','Şampiyon','Roket','Yıldız','Bilgin','Koruyucu'];
class ArenaAvatar extends StatelessWidget {
  final int index;
  final double size;
  const ArenaAvatar({super.key,required this.index,required this.size});
  @override Widget build(BuildContext context){
    final i=index>=0&&index<_avatarIcons.length?index:0;
    return CircleAvatar(radius:size/2,backgroundColor:_avatarColors[i].withValues(alpha:.18),child:Icon(_avatarIcons[i],color:_avatarColors[i],size:size*.62));
  }
}
Future<void> chooseAvatar(BuildContext context,int selected,ValueChanged<int> onSelect) async{
  final value=await showModalBottomSheet<int>(context:context,showDragHandle:true,useSafeArea:true,builder:(context)=>SingleChildScrollView(
    padding:const EdgeInsets.fromLTRB(20,0,20,24),child:Column(mainAxisSize:MainAxisSize.min,children:[
      const Text('Avatar seç',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900)),const SizedBox(height:14),
      Wrap(spacing:12,runSpacing:12,alignment:WrapAlignment.center,children:[
        for(var i=0;i<_avatarIcons.length;i++)SizedBox(width:73,child:InkWell(borderRadius:BorderRadius.circular(13),onTap:()=>Navigator.pop(context,i),
          child:Column(children:[ArenaAvatar(index:i,size:57),const SizedBox(height:5),Text(_avatarNames[i],style:const TextStyle(fontSize:12)),if(i==selected)const Icon(Icons.check_circle,color:mint,size:16)]))),
      ]),
    ])));
  if(value!=null)onSelect(value);
}

class ReminderTile extends StatefulWidget{
  const ReminderTile({super.key});
  @override State<ReminderTile> createState()=>_ReminderTileState();
}
class _ReminderTileState extends State<ReminderTile>{
  static const channel=MethodChannel('com.doglacik.quizvion/reminder');
  bool enabled=false,busy=false;
  TimeOfDay time=const TimeOfDay(hour:20,minute:0);
  @override void initState(){super.initState();unawaited(load());}
  Future<void> load() async{
    try{
      final data=await channel.invokeMapMethod<String,dynamic>('status');
      if(mounted&&data!=null)setState((){enabled=data['enabled']==true;time=TimeOfDay(hour:data['hour'] as int? ??20,minute:data['minute'] as int? ??0);});
    }catch(_){/* native platform unavailable, including widget tests */}
  }
  void notice(String value){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(value)));}
  Future<void> change(bool next,TimeOfDay chosen) async{
    if(busy)return;
    setState(()=>busy=true);
    try{
      final success=await channel.invokeMethod<bool>('set',{'enabled':next,'hour':chosen.hour,'minute':chosen.minute});
      if(success!=true){notice('Bildirim izni verilmedi veya hatırlatma kurulamadı.');return;}
      if(mounted)setState((){enabled=next;time=chosen;});
    }catch(_){notice('Hatırlatma bu cihazda kullanılamıyor.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> pick() async{
    final value=await showTimePicker(context:context,initialTime:time);
    if(value!=null&&mounted)await change(enabled,value);
  }
  Future<void> test() async{
    try{
      final shown=await channel.invokeMethod<bool>('test');
      notice(shown==true?'Test bildirimi gönderildi.':'Bildirim iznini kontrol et.');
    }catch(_){notice('Test bildirimi gönderilemedi.');}
  }
  @override Widget build(BuildContext context)=>Tile(padding:EdgeInsets.zero,child:Column(children:[
    SwitchListTile(secondary:const Icon(Icons.notifications_active_outlined),title:const Text('Günlük yarışma hatırlatması'),subtitle:const Text('Her gün seçtiğin saatte (yaklaşık)'),value:enabled,onChanged:busy?null:(v)=>change(v,time)),
    ListTile(leading:const Icon(Icons.schedule_rounded),title:const Text('Hatırlatma saati'),trailing:Text(time.format(context)),enabled:!busy,onTap:busy?null:pick),
    if(enabled)ListTile(leading:const Icon(Icons.notifications_outlined),title:const Text('Test bildirimi gönder'),enabled:!busy,onTap:busy?null:test),
  ]));
}
