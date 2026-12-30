import 'dart:math';
import 'package:app/game.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  late QuestionBank bank;
  setUpAll(() async {bank=await QuestionBank.load();});
  test('expanded bank and all visual assets',() async{
    expect(bank.questions.length,2000);
    expect(bank.textCount,1960);
    expect(bank.visualCount,40);
    expect(bank.questions.map((q)=>q.factId).toSet().length,1080);
    expect(bank.questions.where((q)=>q.isVisual).map((q)=>q.image).toSet().length,40);
    for(final q in bank.questions.where((q)=>q.isVisual)){
      final bytes=await rootBundle.load(q.image!);
      expect(bytes.lengthInBytes,greaterThan(100));
    }
    final visuals=bank.modeRound(GameMode.visual,'all',Difficulty.mixed,random:Random(8));
    expect(visuals.length,10);
    expect(visuals.every((q)=>q.isVisual),true);
    expect(visuals.map((q)=>q.factId).toSet().length,10);
    final game=GameSession(GameMode.visual,visuals);
    final changed=bank.replacement(game.current,'all',game.mode,game.excluded,random:Random(10))!;
    expect(changed.isVisual,true);
    expect(game.useReplacement(changed),true);
    expect(game.current.image,changed.image);
    for(final mode in [GameMode.classic,GameMode.quick,GameMode.survival,GameMode.millionaire,GameMode.trueFalse,GameMode.daily,GameMode.chain]){
      expect(bank.modeRound(mode,'all',Difficulty.mixed,random:Random(33)).every((q)=>!q.isVisual),true);
    }
  });
  test('chain resets on mistake and records longest streak',(){
    final game=GameSession(GameMode.chain,bank.modeRound(GameMode.chain,'all',Difficulty.mixed,random:Random(20)));
    expect(game.questions.length,20);
    for(var i=0;i<20;i++){
      final correct=i!=3&&i!=9;
      expect(game.choose(correct?game.current.answer:(game.current.answer+1)%4),true);
      if(i==3)expect(game.currentChain,0);
      if(i<19)expect(game.advance(),true);
    }
    expect(game.mustEnd,true);
    expect(game.score,18);expect(game.bestChain,10);
    final result=game.result('all',Difficulty.mixed);
    expect(result.longestChain,10);
    expect(result.xp,240); // 10 base + 18*10 + 10*5 streak bonus
    final p=const PlayerData().record(result);
    expect(p.modeBest(GameMode.chain),10);
    expect(p.best,0);
    expect(p.missedIds.length,2);
  });
  test('missed questions can be retried and successful review removes them',(){
    final qs=bank.modeRound(GameMode.classic,'all',Difficulty.mixed,random:Random(4));
    final result=RoundResult('all',Difficulty.mixed,qs,qs.map((q)=>(q.answer+1)%4).toList());
    var p=const PlayerData().record(result);
    expect(p.missedIds.length,10);
    expect(bank.reviewCount(p.missedIds),10);
    final review=bank.modeRound(GameMode.review,'all',Difficulty.mixed,missedIds:p.missedIds,random:Random(3));
    expect(review.length,10);
    expect(review.every((q)=>p.missedIds.contains(q.id)),true);
    final session=GameSession(GameMode.review,review);
    expect(session.canHalf,false);expect(session.canReplace,false);
    p=p.record(RoundResult('all',Difficulty.mixed,review,review.map((q)=>q.answer).toList(),mode:GameMode.review));
    expect(p.missedIds,isEmpty);
    expect(bank.modeRound(GameMode.review,'all',Difficulty.mixed,missedIds:p.missedIds),isEmpty);
    expect(BackupCodec.decode(BackupCodec.encode(p)).toJson(),p.toJson());
  });
}
