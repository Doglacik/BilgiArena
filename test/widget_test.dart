import 'package:app/ads.dart';
import 'package:app/game.dart';
import 'package:app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main(){
  testWidgets('classic round, result, persistent rewards and navigation',(tester) async{
    SharedPreferences.setMockInitialValues({});
    final prefs=await SharedPreferences.getInstance();
    final store=PlayerStore(prefs);
    final bank=await QuestionBank.load();
    await tester.pumpWidget(ArenaApp(bank:bank,store:store,ads:ArenaAds(enabled:false)));
    await tester.pumpAndSettle();
    expect(find.text('Hemen yarış'),findsOneWidget);
    await tester.ensureVisible(find.text('Hemen yarış'));
    await tester.tap(find.text('Hemen yarış'));
    await tester.pumpAndSettle();
    expect(find.text('Zorluk seviyesi'),findsOneWidget);
    await tester.ensureVisible(find.text('Yarışmayı başlat'));
    await tester.tap(find.text('Yarışmayı başlat'));
    await tester.pumpAndSettle();
    for(var i=0;i<10;i++){
      expect(find.text('SORU ${i+1}/10'),findsOneWidget);
      final answer=find.byKey(const Key('answer-A'));
      await tester.ensureVisible(answer);
      await tester.tap(answer);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('next-question')));
      await tester.pumpAndSettle();
    }
    expect(find.text('Yarışma sonucu'),findsOneWidget);
    expect(store.read().games,1);
    expect(store.read().answered,10);
    await tester.ensureVisible(find.text('Arenaya dön'));
    await tester.tap(find.text('Arenaya dön'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('İstatistik'));
    await tester.pumpAndSettle();
    expect(find.text('İstatistikler'),findsOneWidget);
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Koyu tema'));
    await tester.tap(find.text('Koyu tema'));
    await tester.pumpAndSettle();
    expect(store.read().dark,false);
  });
}
