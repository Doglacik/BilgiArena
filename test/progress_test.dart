import 'dart:convert';
import 'package:app/game.dart';
import 'package:app/progress.dart';
import 'package:app/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  final day=DateTime(2026,12,28,12);
  late QuestionBank bank;
  setUpAll(() async{bank=await QuestionBank.load();});
  RoundResult result(DateTime date,{GameMode mode=GameMode.classic}){
    final questions=mode==GameMode.daily?bank.dailyRound(date):bank.round('all',Difficulty.mixed);
    return RoundResult('all',Difficulty.mixed,questions,questions.map((q)=>q.answer).toList(),mode:mode,date:date);
  }
  test('daily arena consistent, once per day with bonus, no jokers',(){
    final a=bank.dailyRound(day),b=bank.dailyRound(day.add(const Duration(hours:2)));
    expect(a.map((q)=>q.id),b.map((q)=>q.id));
    expect(a.map((q)=>q.factId).toSet().length,10);
    final s=GameSession(GameMode.daily,a);
    expect(s.canHalf,false);expect(s.canReplace,false);
    final r=result(day,mode:GameMode.daily);
    final p=const PlayerData().touch(day).record(r);
    expect(p.xp,160);expect(p.coins,60);expect(p.games,1);
    expect(p.progress.canArena(day),false);
    expect(p.progress.canArena(day.add(const Duration(days:1))),true);
    expect(p.record(r),same(p));
    expect(p.progress.n('dayArena'),1);
    expect(p.progress.n('arenaTotal'),1);
  });
  test('daily and weekly tasks earn once and reset in fresh periods',(){
    var p=const PlayerData().touch(day);
    for(var i=0;i<3;i++){p=p.record(result(day));}
    expect(p.progress.n('dayGames'),3);
    expect(p.progress.n('dayCorrect'),30);
    expect(p.progress.canClaim(dailyTasks.first),true);
    final before=p.coins;
    p=p.claimTask(dailyTasks.first,day);
    expect(p.coins,before+20);
    expect(p.progress.claimed(dailyTasks.first),true);
    expect(()=>p.claimTask(dailyTasks.first,day),throwsStateError);
    p=p.touch(day.add(const Duration(days:1)));
    expect(p.progress.n('dayGames'),0);
    expect(p.progress.n('weekGames'),3);
    expect(p.progress.claimed(dailyTasks.first),false);
    p=p.touch(day.add(const Duration(days:7)));
    expect(p.progress.n('weekGames'),0);
    expect(p.progress.n('tasksClaimed'),1);
  });
  test('gift calendar and ad bonus can only claim one time per day',(){
    var p=const PlayerData().touch(day);
    p=p.claimGift(day);expect(p.coins,25);
    expect(p.progress.nextGift,30);
    expect(()=>p.claimGift(day),throwsStateError);
    p=p.giftBonus(day);expect(p.coins,50);
    expect(()=>p.giftBonus(day),throwsStateError);
    for(var i=1;i<7;i++){p=p.claimGift(day.add(Duration(days:i)));}
    expect(p.progress.giftClaims,7);expect(p.progress.nextGift,25);
    expect(p.coins,giftRewards.reduce((a,b)=>a+b)+25);
  });
  test('free and bonus wheel have separate daily limits',(){
    var p=const PlayerData().touch(day);
    expect(()=>p.spinWheel(day,25,bonus:false),throwsArgumentError);
    expect(()=>p.spinWheel(day,50,bonus:true),throwsStateError);
    p=p.spinWheel(day,50,bonus:false);
    p=p.spinWheel(day,20,bonus:true);
    expect(p.coins,70);expect(p.progress.n('wheelSpins'),2);
    expect(()=>p.spinWheel(day,10,bonus:false),throwsStateError);
    expect(()=>p.spinWheel(day,10,bonus:true),throwsStateError);
    expect(p.progress.canFreeWheel(day.add(const Duration(days:1))),true);
  });
  test('login streak increments, shield covers exactly one missed day',(){
    var p=const PlayerData(coins:200).touch(day);
    expect(p.progress.streak,1);
    p=p.touch(day);expect(p.progress.streak,1);
    p=p.touch(day.add(const Duration(days:1)));
    expect(p.progress.streak,2);
    p=p.buyShield(day.add(const Duration(days:1)));
    expect(p.coins,100);expect(p.progress.shield,true);
    p=p.touch(day.add(const Duration(days:3)));
    expect(p.progress.streak,3);expect(p.progress.shield,false);
    p=p.touch(day.add(const Duration(days:6)));
    expect(p.progress.streak,1);expect(p.progress.bestStreak,3);
  });
  test('backup restores legacy and new state; malformed files fail',(){
    var p=PlayerData.fromJson({'xp':600,'coins':100,'games':5,'correct':20,'answered':50,
      'best':8,'dark':false,'categoryStats':{'bilim':[3,5]},'modeBests':{'classic':8}});
    p=p.touch(day).claimGift(day).record(result(day,mode:GameMode.daily));
    final backup=BackupCodec.encode(p);
    expect(BackupCodec.decode(backup).toJson(),p.toJson());
    final legacy=jsonDecode(backup) as Map;
    expect(legacy['app'],'Quizvion');
    legacy['app']='BilgiArena';
    expect(BackupCodec.decode(jsonEncode(legacy)).toJson(),p.toJson());
    legacy['app']='OtherQuiz';
    expect(()=>BackupCodec.decode(jsonEncode(legacy)),throwsFormatException);
    expect(()=>BackupCodec.decode('{}'),throwsFormatException);
    final bad=jsonDecode(backup) as Map;
    (bad['player'] as Map)['coins']=-20;
    expect(()=>BackupCodec.decode(jsonEncode(bad)),throwsFormatException);
    expect(PlayerStore.key,'quizvion_player_v1');
    expect(arenaBadges(p).length,30);
    expect(arenaBadges(p).where((b)=>b.unlocked).isNotEmpty,true);
  });
}
