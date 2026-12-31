import 'dart:math';

String dayKey(DateTime d)=>'${d.year.toString().padLeft(4,'0')}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';
DateTime dateOnly(DateTime d)=>DateTime.utc(d.year,d.month,d.day);
String weekKey(DateTime d)=>dayKey(dateOnly(d).subtract(Duration(days:d.weekday-1)));
int dateGap(String a,String b)=>DateTime.parse('${b}T00:00:00Z').difference(DateTime.parse('${a}T00:00:00Z')).inDays;
const giftRewards=[25,30,40,50,60,80,120];
const wheelRewards=[10,20,30,50,75,100,150,5];

class TaskSpec {
  final String id,title,metric;
  final int goal,xp,coins;
  final bool weekly;
  const TaskSpec(this.id,this.title,this.metric,this.goal,this.xp,this.coins,{this.weekly=false});
}
const dailyTasks=[
  TaskSpec('d_games','3 yarışmayı tamamla','dayGames',3,30,20),
  TaskSpec('d_correct','15 doğru cevap ver','dayCorrect',15,40,25),
  TaskSpec('d_arena','Günün yarışmasını tamamla','dayArena',1,50,35),
];
const weeklyTasks=[
  TaskSpec('w_games','10 yarışmayı tamamla','weekGames',10,100,60,weekly:true),
  TaskSpec('w_correct','60 doğru cevap ver','weekCorrect',60,150,80,weekly:true),
  TaskSpec('w_arena','3 günlük yarışma tamamla','weekArena',3,180,100,weekly:true),
];

/// Immutable local progression. Periods are evaluated using local calendar
/// dates, while day differences use UTC date-only values (no DST errors).
class ArenaProgress {
  final Map<String,int> values;
  final Map<String,String> dates;
  const ArenaProgress({this.values=const {},this.dates=const {}});
  int n(String key)=>values[key]??0;
  String d(String key)=>dates[key]??'';
  ArenaProgress patch({Map<String,int> numbers=const {},Map<String,String> days=const {}})=>
    ArenaProgress(values:{...values,...numbers},dates:{...dates,...days});
  int get streak=>n('streak');
  int get bestStreak=>n('bestStreak');
  bool get shield=>n('shield')>0;
  int get giftClaims=>n('giftClaims');
  int get giftIndex=>giftClaims%giftRewards.length;
  int get nextGift=>giftRewards[giftIndex];
  bool canArena(DateTime now)=>d('arena').compareTo(dayKey(now))<0;
  bool canGift(DateTime now)=>d('gift').compareTo(dayKey(now))<0;
  bool canGiftBonus(DateTime now)=>d('gift')==dayKey(now)&&d('giftBonus').compareTo(dayKey(now))<0&&n('lastGiftValue')>0;
  bool canFreeWheel(DateTime now)=>d('wheel').compareTo(dayKey(now))<0;
  bool canBonusWheel(DateTime now)=>d('wheel')==dayKey(now)&&d('wheelBonus').compareTo(dayKey(now))<0;

  ArenaProgress roll(DateTime now){
    final day=dayKey(now),week=weekKey(now);
    var p=this;
    if(p.d('day').compareTo(day)<0){
      p=p.patch(numbers:{'dayGames':0,'dayCorrect':0,'dayArena':0},days:{'day':day});
    }
    if(p.d('week').compareTo(week)<0){
      p=p.patch(numbers:{'weekGames':0,'weekCorrect':0,'weekArena':0},days:{'week':week});
    }
    if(p.d('login').compareTo(day)<0){
      final gap=p.d('login').isEmpty?0:dateGap(p.d('login'),day);
      final protected=gap==2&&p.shield;
      final next=gap==1||protected?p.streak+1:1;
      p=p.patch(numbers:{'streak':next,'bestStreak':max(p.bestStreak,next),
        if(protected)'shield':0},days:{'login':day});
    }
    return p;
  }

  ArenaProgress record(int correct,DateTime when,{required bool arena,required bool played}){
    var p=roll(when);
    if(!played)return p;
    // Do not attribute an earlier round to a future daily/weekly period.
    final sameDay=p.d('day')==dayKey(when),sameWeek=p.d('week')==weekKey(when);
    p=p.patch(numbers:{
      if(sameDay)'dayGames':p.n('dayGames')+1,
      if(sameDay)'dayCorrect':p.n('dayCorrect')+correct,
      if(sameWeek)'weekGames':p.n('weekGames')+1,
      if(sameWeek)'weekCorrect':p.n('weekCorrect')+correct,
    });
    if(arena&&p.canArena(when)){
      p=p.patch(numbers:{
        if(sameDay)'dayArena':p.n('dayArena')+1,
        if(sameWeek)'weekArena':p.n('weekArena')+1,
        'arenaTotal':p.n('arenaTotal')+1,
      },days:{'arena':dayKey(when)});
    }
    return p;
  }
  String period(TaskSpec t)=>d(t.weekly?'week':'day');
  bool claimed(TaskSpec t)=>period(t).isNotEmpty&&d('claim_${t.id}')==period(t);
  bool canClaim(TaskSpec t)=>period(t).isNotEmpty&&!claimed(t)&&n(t.metric)>=t.goal;
  ArenaProgress claim(TaskSpec t){
    if(!canClaim(t))throw StateError('Görev ödülü hazır değil.');
    return patch(numbers:{'tasksClaimed':n('tasksClaimed')+1},days:{'claim_${t.id}':period(t)});
  }
  ArenaProgress claimGift(DateTime when){
    if(!canGift(when))throw StateError('Günlük hediye alındı.');
    return patch(numbers:{'giftClaims':giftClaims+1,'lastGiftValue':nextGift},days:{'gift':dayKey(when)});
  }
  ArenaProgress claimGiftBonus(DateTime when){
    if(!canGiftBonus(when))throw StateError('Hediye bonusu kullanılamıyor.');
    return patch(days:{'giftBonus':dayKey(when)});
  }
  ArenaProgress spin(DateTime when,{required bool bonus}){
    if(bonus?!canBonusWheel(when):!canFreeWheel(when))throw StateError('Çark hakkı kullanıldı.');
    return patch(numbers:{'wheelSpins':n('wheelSpins')+1},days:{(bonus?'wheelBonus':'wheel'):dayKey(when)});
  }
  ArenaProgress buyShield(){
    if(shield)throw StateError('Seri koruma zaten etkin.');
    return patch(numbers:{'shield':1});
  }
  Map<String,dynamic> toJson()=>{'values':values,'dates':dates};
  factory ArenaProgress.fromJson(Map<String,dynamic> json)=>ArenaProgress(
    values:Map<String,int>.from(json['values'] as Map? ?? {}),
    dates:Map<String,String>.from(json['dates'] as Map? ?? {}),
  );
}
