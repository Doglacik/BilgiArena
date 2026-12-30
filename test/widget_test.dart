import 'package:app/ads.dart';
import 'package:app/game.dart';
import 'package:app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // Preserve the asynchronous asset-loading fix validated in 1.0.0 CI.
  testWidgets('BilgiArena ana ekran ve menü testi', (tester) async {
    late PlayerStore store;
    late QuestionBank bank;
    await tester.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      store = PlayerStore(prefs);
      bank = await QuestionBank.load();
    });
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() async { await tester.binding.setSurfaceSize(null); });
    await tester.pumpWidget(ArenaApp(bank: bank, store: store, ads: ArenaAds(enabled: false)));
    await tester.pumpAndSettle();
    expect(find.text('Hemen yarış'), findsOneWidget);
    await tester.tap(find.text('Ödüller').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Görevler'));
    await tester.pumpAndSettle();
    expect(find.text('Günlük görevler'), findsOneWidget);
    await tester.tap(find.text('İstatistik'));
    await tester.pumpAndSettle();
    expect(find.text('İstatistikler'), findsOneWidget);
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Koyu tema'), findsOneWidget);
  });
}
