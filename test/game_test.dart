import 'dart:math';
import 'package:app/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  test('bank has 2000 questions and unique rounds at each level',() async{
    final bank=await QuestionBank.load();
    expect(bank.questions.length,2000);
    expect(bank.questions.map((q)=>q.id).toSet().length,2000);
    for(final category in bank.questions.map((q)=>q.category).toSet()){
      expect(bank.countFor(category),greaterThanOrEqualTo(150));
      for(final d in Difficulty.values){
        final round=bank.round(category,d,random:Random(12));
        expect(round.length,10);
        expect(round.map((q)=>q.factId).toSet().length,10);
        expect(round.every((q)=>q.category==category&&!q.isVisual),true);
        if(d!=Difficulty.mixed)expect(round.every((q)=>q.difficulty==d),true);
        for(final q in round){
          final original=bank.questions.singleWhere((o)=>o.id==q.id);
          expect(q.choices[q.answer],original.choices[original.answer]);
        }
      }
    }
  });
  test('scores, rewards, category stats and local restart',() async{
    SharedPreferences.setMockInitialValues({});
    final prefs=await SharedPreferences.getInstance();
    final store=PlayerStore(prefs);
    expect(store.read().games,0);
    final round=(await QuestionBank.load()).round('genel',Difficulty.easy,random:Random(5));
    final result=RoundResult('genel',Difficulty.easy,round,round.map((q)=>q.answer).toList());
    final player=store.read().record(result).copyWith(dark:false);
    expect(result.correct,10);
    expect(player.xp,110);
    expect(player.coins,35);
    expect(player.games,1);
    expect(player.categoryStats['genel'],[10,10]);
    await store.save(player);
    final restored=PlayerStore(prefs).read();
    expect(restored.toJson(),player.toJson());
    final wrong=RoundResult('genel',Difficulty.easy,round,round.map((q)=>(q.answer+1)%4).toList());
    final again=restored.record(wrong);
    expect(again.games,2);expect(again.correct,10);expect(again.answered,20);
    expect(again.accuracy,50);expect(again.best,10);
  });
}
