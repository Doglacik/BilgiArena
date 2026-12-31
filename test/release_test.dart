import 'package:app/ads.dart';
import 'package:app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  test('demo build keeps known test ad unit IDs and legal assets',()async{
    expect(storeUrl,'https://play.google.com/store/apps/details?id=com.doglacik.quizvion');
    expect(siteUrl,'https://doglacik.github.io/Quizvion/');
    expect(ArenaAds.mode,'demo');
    expect(ArenaAds.live,false);
    expect(ArenaAds.bannerId,'ca-app-pub-3940256099942544/6300978111');
    expect((await rootBundle.loadString('assets/legal/privacy.txt')).contains('AdMob'),isTrue);
    expect((await rootBundle.loadString('assets/legal/terms.txt')).contains('Quizvion'),isTrue);
  });
  testWidgets('welcome screen offers entry and legal links',(tester)async{
    await tester.binding.setSurfaceSize(const Size(420,900));
    addTearDown(()=>tester.binding.setSurfaceSize(null));
    bool entered=false;
    await tester.pumpWidget(MaterialApp(home:WelcomePage(onFinish:()async{entered=true;})));
    await tester.pumpAndSettle();
    expect(find.text('Quizvion'),findsOneWidget);
    expect(find.text('Gizlilik politikası'),findsOneWidget);
    expect(find.text('Kullanım koşulları'),findsOneWidget);
    await tester.tap(find.text('Quizvion’a başla'));
    await tester.pump();
    expect(entered,true);
  });
}
