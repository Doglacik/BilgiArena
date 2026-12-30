import 'dart:math';
import 'package:app/game.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  late QuestionBank bank;
  setUpAll(() async {bank=await QuestionBank.load();});
  GameSession session(GameMode mode)=>GameSession(mode,bank.modeRound(mode,'all',Difficulty.mixed,random:Random(22)));

  test('existing modes have correct counts and no repeated fact',(){
    const counts={GameMode.classic:10,GameMode.quick:60,GameMode.survival:100,GameMode.millionaire:15,GameMode.trueFalse:10};
    for(final entry in counts.entries){
      final questions=session(entry.key).questions;
      expect(questions.length,entry.value);
      expect(questions.map((q)=>q.factId).toSet().length,entry.value);
      expect(questions.every((q)=>q.answer>=0&&q.answer<q.choices.length),true);
    }
    final millionaire=session(GameMode.millionaire).questions;
    expect(millionaire.take(5).every((q)=>q.difficulty==Difficulty.easy),true);
    expect(millionaire.skip(5).take(5).every((q)=>q.difficulty==Difficulty.medium),true);
    expect(millionaire.skip(10).every((q)=>q.difficulty==Difficulty.hard),true);
    for(final q in session(GameMode.trueFalse).questions){
      expect(q.choices,['Doğru','Yanlış']);
      expect(q.prompt,contains('Önerilen cevap:'));
      final original=bank.questions.singleWhere((o)=>o.id==q.id);
      final proposal=q.prompt.split('Önerilen cevap: ').last;
      expect(q.answer==0,proposal==original.choices[original.answer]);
    }
  });
  test('quick timer, one-time extra seconds and zero-answer result',(){
    final game=session(GameMode.quick);
    expect(game.seconds,60);
    expect(game.tick(),true);
    expect(game.seconds,59);
    expect(game.useTime(),true);
    expect(game.seconds,74);
    expect(game.useTime(),false);
    for(var i=0;i<74;i++){expect(game.tick(),true);}
    expect(game.timedOut,true);
    expect(game.choose(game.current.answer),false);
    final result=game.result('all',Difficulty.mixed);
    expect(result.total,0);
    expect(result.xp,0);
    expect(result.coins,0);
  });
  test('survival loses lives, can revive once and terminates',(){
    final game=session(GameMode.survival);
    for(var i=0;i<3;i++){
      expect(game.choose((game.current.answer+1)%4),true);
      if(i<2)expect(game.advance(),true);
    }
    expect(game.lives,0);
    expect(game.mustEnd,true);
    expect(game.useLife(),true);
    expect(game.lives,1);
    expect(game.useLife(),false);
    expect(game.advance(),true);
    expect(game.choose((game.current.answer+1)%4),true);
    expect(game.mustEnd,true);
    expect(game.advance(),false);
    expect(game.result('all',Difficulty.mixed).total,4);
  });
  test('millionaire finishes on first wrong answer',(){
    final game=session(GameMode.millionaire);
    expect(game.choose(game.current.answer),true);
    expect(game.advance(),true);
    expect(game.choose((game.current.answer+1)%4),true);
    expect(game.mustEnd,true);
    expect(game.advance(),false);
    expect(game.result('all',Difficulty.mixed).correct,1);
  });
  test('half joker never removes right answer; replacement is unique',(){
    final game=session(GameMode.classic);
    final old=game.current;
    expect(game.useHalf(random:Random(7)),true);
    expect(game.eliminated.length,2);
    expect(game.eliminated.contains(old.answer),false);
    expect(game.choose(game.eliminated.first),false);
    expect(game.useHalf(),false);
    final replacement=bank.replacement(old,'all',game.mode,game.excluded,random:Random(55))!;
    expect(game.excluded.contains(replacement.factId),false);
    expect(game.useReplacement(replacement),true);
    expect(game.current.factId,replacement.factId);
    expect(game.eliminated,isEmpty);
    expect(game.excluded.contains(old.factId),true);
    expect(game.useReplacement(old),false);
    expect(game.choose(game.current.answer),true);
    expect(game.choose(game.current.answer),false);
  });
  test('v1.0.0 legacy player records migrate without losing data',(){
    final old=PlayerData.fromJson({'xp':420,'coins':65,'games':5,'correct':37,'answered':50,
      'best':9,'dark':false,'categoryStats':{'genel':[7,10]},'lastGift':''});
    expect(old.modeBest(GameMode.classic),9);
    expect(old.modeBest(GameMode.quick),0);
    final game=session(GameMode.quick);
    expect(game.choose(game.current.answer),true);
    final updated=old.record(game.result('all',Difficulty.mixed));
    expect(updated.best,9);expect(updated.modeBest(GameMode.quick),1);
    expect(updated.modeBest(GameMode.classic),9);
    expect(updated.xp,440);expect(updated.coins,73);expect(updated.games,6);
    expect(updated.correct,38);expect(updated.answered,51);expect(updated.dark,false);
    expect(PlayerData.fromJson(updated.toJson()).toJson(),updated.toJson());
    expect(PlayerStore.key,'bilgiarena_player_v1');
  });
}
