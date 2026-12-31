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
      expect(tester.getTopLeft(visualTile).dy, tester.getTopLeft(chainTile).dy);
      expect(tester.getTopLeft(visualTile).dx, lessThan(tester.getTopLeft(chainTile).dx));
      await tester.tap(visual);
      expect(chosen, GameMode.visual);
      expect(tester.takeException(), isNull);
    });
  }

  for (final width in [360.0, 390.0]) {
    testWidgets('two-column mode and category grids at ${width.toInt()}dp with larger text', (tester) async {
      await tester.binding.setSurfaceSize(Size(width, 1000));
      addTearDown(() async { await tester.binding.setSurfaceSize(null); });
      await tester.pumpWidget(MaterialApp(
        theme: arenaTheme(true),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(1.5)),
          child: child!,
        ),
        home: Scaffold(body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            ModeGrid(onMode: (_) {}),
            CategoryGrid(bank: const QuestionBank([]), items: categories.take(2).toList(), onStart: (_) {}),
          ]),
        )),
      ));
      Finder tile(String label) => find.ancestor(of: find.text(label), matching: find.byType(Tile));
      for (final pair in [
        [GameMode.visual.label, GameMode.chain.label],
        [categories[0].name, categories[1].name],
      ]) {
        final first = tile(pair[0]), second = tile(pair[1]);
        expect(tester.getTopLeft(first).dy, tester.getTopLeft(second).dy);
        expect(tester.getTopLeft(first).dx, lessThan(tester.getTopLeft(second).dx));
        expect(tester.getSize(first).height, tester.getSize(second).height);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('very large accessibility text uses one column', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 720));
    addTearDown(() async { await tester.binding.setSurfaceSize(null); });
    await tester.pumpWidget(MaterialApp(
      theme: arenaTheme(true),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(2.2)),
        child: child!,
      ),
      home: Scaffold(body: SingleChildScrollView(
        padding: const EdgeInsets.all(20), child: ModeGrid(onMode: (_) {}),
      )),
    ));
    final first = find.ancestor(of: find.text(GameMode.quick.label), matching: find.byType(Tile));
    final second = find.ancestor(of: find.text(GameMode.survival.label), matching: find.byType(Tile));
    expect(tester.getTopLeft(first).dx, tester.getTopLeft(second).dx);
    expect(tester.getTopLeft(first).dy, lessThan(tester.getTopLeft(second).dy));
    expect(tester.takeException(), isNull);
  });
}
