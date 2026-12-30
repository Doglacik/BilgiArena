import 'package:app/game.dart';
import 'package:app/progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  late QuestionBank bank;
  setUpAll(() async {bank=await QuestionBank.load();});
  test('old backups default to avatar zero and empty date history',(){
    final old=PlayerData.fromJson({'xp':100,'coins':20,'games':2,'correct':10,'answered':20,'best':7,'dark':true});
    expect(old.xp,100);
    expect(old.avatar,0);
    expect(old.dailyStats,isEmpty);
    expect(old.copyWith(avatar:6).avatar,6);
    final restored=BackupCodec.decode(BackupCodec.encode(old.copyWith(avatar:6)));
    expect(restored.avatar,6);
    expect(restored.games,2);
  });
  test('wrong-only list excludes correct and removes exactly retried questions',(){
    final qs=bank.round('all',Difficulty.mixed,count:10);
    final date=DateTime(2026,12,30);
    final first=RoundResult('all',Difficulty.mixed,qs,List.generate(10,(i)=>i<3?(qs[i].answer+1)%4:qs[i].answer),date:date);
    var p=const PlayerData().record(first);
    expect(bank.reviewCount(p.missedIds),3);
    expect(bank.reviewQuestions(p.missedIds).map((q)=>q.id),unorderedEquals(qs.take(3).map((q)=>q.id)));
    final retry=bank.modeRound(GameMode.review,'all',Difficulty.mixed,missedIds:p.missedIds);
    expect(retry.length,3);
    p=p.record(RoundResult('all',Difficulty.mixed,retry,[retry[0].answer,(retry[1].answer+1)%4,retry[2].answer],mode:GameMode.review,date:date));
    expect(bank.reviewCount(p.missedIds),1);
    expect(bank.reviewQuestions(p.missedIds).single.id,retry[1].id);
    expect(p.dailyStats[dayKey(date)],[2,9,13,110]);
    final restored=BackupCodec.decode(BackupCodec.encode(p));
    expect(restored.dailyStats,p.dailyStats);
    expect(restored.missedIds,p.missedIds);
  });
  test('question variants are counted as exact wrong question IDs',(){
    final ids=bank.questions.where((q)=>q.factId==bank.questions[600].factId).map((q)=>q.id).toList();
    expect(ids.length,greaterThan(1));
    expect(bank.reviewCount([...ids,ids.first,'missing-id']),ids.length);
  });
}
