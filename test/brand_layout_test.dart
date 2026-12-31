import 'package:app/game.dart';
import 'package:app/main.dart';
import 'package:app/progress.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Quizvion visible labels are consistent; saved IDs remain stable', () {
    expect(GameMode.daily.label, 'Günün Yarışması');
    expect(allCategory.name, 'Karışık Yarışma');
    expect(PlayerStore.key, 'quizvion_player_v1');
    expect(dailyTasks.last.id, 'd_arena');
    expect(weeklyTasks.last.id, 'w_arena');
    final labels = <String>[
      allCategory.name,
      ...GameMode.values.map((m) => m.label),
      ...[1, 5, 10, 15, 20, 30, 40, 50].map(rankName),
      ...dailyTasks.map((t) => t.title),
      ...weeklyTasks.map((t) => t.title),
      ...arenaBadges(const PlayerData()).expand((b) => [b.name, b.description]),
    ];
    expect(labels.where((s) => s.toLowerCase().contains('arena')), isEmpty);
    expect(arenaBadges(const PlayerData()).length, 30);
  });

  for (final dark in [false, true]) {
    testWidgets('mode tiles equal-height and readable in ${dark ? "dark" : "light"} theme', (tester) async {
      await tester.binding.setSurfaceSize(const Size(420, 900));
      addTearDown(() async { await tester.binding.setSurfaceSize(null); });
      late GameMode chosen;
      await tester.pumpWidget(MaterialApp(
        theme: arenaTheme(dark),
        home: Scaffold(body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ModeGrid(onMode: (m) => chosen = m),
        )),
      ));
      final visual = find.text(GameMode.visual.label);
      final chain = find.text(GameMode.chain.label);
      final visualTile = find.ancestor(of: visual, matching: find.byType(Tile));
      final chainTile = find.ancestor(of: chain, matching: find.byType(Tile));
      expect(tester.getSize(visualTile).height, tester.getSize(chainTile).height);
      await tester.tap(visual);
      expect(chosen, GameMode.visual);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('mode grid adapts to narrow screens with larger text', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 720));
    addTearDown(() async { await tester.binding.setSurfaceSize(null); });
    await tester.pumpWidget(MaterialApp(
      theme: arenaTheme(true),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(1.6)),
        child: child!,
      ),
      home: Scaffold(body: SingleChildScrollView(
        padding: const EdgeInsets.all(20), child: ModeGrid(onMode: (_) {}),
      )),
    ));
    expect(find.text(GameMode.visual.label), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
