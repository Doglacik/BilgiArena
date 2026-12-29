import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum Difficulty { easy, medium, hard, mixed }
extension DifficultyText on Difficulty {
  String get label => switch (this) {
    Difficulty.easy => 'Kolay', Difficulty.medium => 'Orta',
    Difficulty.hard => 'Zor', Difficulty.mixed => 'Karışık',
  };
}

class Question {
  final String id, factId, category, prompt, explanation;
  final Difficulty difficulty;
  final List<String> choices;
  final int answer;
  const Question({required this.id, required this.factId, required this.category,
    required this.prompt, required this.explanation, required this.difficulty,
    required this.choices, required this.answer});
  factory Question.fromJson(Map<String, dynamic> j) => Question(
    id: j['id'] as String, factId: j['factId'] as String,
    category: j['category'] as String, prompt: j['prompt'] as String,
    explanation: j['explanation'] as String, difficulty: Difficulty.values.byName(j['difficulty'] as String),
    choices: List<String>.from(j['choices'] as List), answer: j['answer'] as int,
  );
  Question shuffled(Random rng) {
    final indices = List<int>.generate(choices.length, (i) => i)..shuffle(rng);
    return Question(id: id, factId: factId, category: category, prompt: prompt,
      explanation: explanation, difficulty: difficulty,
      choices: indices.map((i) => choices[i]).toList(), answer: indices.indexOf(answer));
  }
}
class QuestionBank {
  final List<Question> questions;
  const QuestionBank(this.questions);
  static Future<QuestionBank> load() async {
    final text = await rootBundle.loadString('assets/questions.json');
    return QuestionBank((jsonDecode(text) as List).map((j) => Question.fromJson(Map<String,dynamic>.from(j as Map))).toList());
  }
  List<Question> round(String category, Difficulty difficulty, {int count = 10, Random? random}) {
    final rng = random ?? Random();
    final matches = questions.where((q) => (category == 'all' || q.category == category)
        && (difficulty == Difficulty.mixed || q.difficulty == difficulty)).toList()..shuffle(rng);
    final used = <String>{};
    final result = <Question>[];
    // Each fact appears at most once, even when both directions exist.
    for (final q in matches) {
      if (used.add(q.factId)) result.add(q.shuffled(rng));
      if (result.length == count) break;
    }
    if (result.length != count) throw StateError('Yeterli soru bulunamadı.');
    return result;
  }
}
class RoundResult {
  final String category;
  final Difficulty difficulty;
  final List<Question> questions;
  final List<int> answers;
  final DateTime date;
  RoundResult(this.category, this.difficulty, this.questions, this.answers, {DateTime? date}) : date = date ?? DateTime.now();
  int get correct => List.generate(questions.length, (i) => answers[i] == questions[i].answer).where((v) => v).length;
  int get total => questions.length;
  int get xp => 10 + correct * 10;
  int get coins => 5 + correct * 3;
}
class PlayerData {
  final int xp, coins, games, correct, answered, best;
  final bool dark;
  final Map<String, List<int>> categoryStats;
  final String lastGift;
  const PlayerData({this.xp = 0, this.coins = 0, this.games = 0, this.correct = 0,
    this.answered = 0, this.best = 0, this.dark = true, this.categoryStats = const {},
    this.lastGift = ''});
  int get level => xp ~/ 200 + 1;
  int get levelXp => xp % 200;
  int get accuracy => answered == 0 ? 0 : (correct * 100 / answered).round();
  PlayerData copyWith({int? xp, int? coins, int? games, int? correct, int? answered, int? best,
    bool? dark, Map<String,List<int>>? categoryStats, String? lastGift}) => PlayerData(
      xp: xp ?? this.xp, coins: coins ?? this.coins, games: games ?? this.games,
      correct: correct ?? this.correct, answered: answered ?? this.answered, best: best ?? this.best,
      dark: dark ?? this.dark, categoryStats: categoryStats ?? this.categoryStats,
      lastGift: lastGift ?? this.lastGift);
  PlayerData record(RoundResult result) {
    final stats = categoryStats.map((k,v) => MapEntry(k,List<int>.of(v)));
    for (var i=0;i<result.questions.length;i++) {
      final q = result.questions[i];
      final entry = stats.putIfAbsent(q.category, () => [0,0]);
      entry[0] += result.answers[i] == q.answer ? 1 : 0;
      entry[1] += 1;
    }
    return copyWith(xp: xp + result.xp, coins: coins + result.coins, games: games + 1,
      correct: correct + result.correct, answered: answered + result.total,
      best: max(best,result.correct), categoryStats: stats);
  }
  Map<String,dynamic> toJson() => {'xp':xp,'coins':coins,'games':games,'correct':correct,
    'answered':answered,'best':best,'dark':dark,'categoryStats':categoryStats,'lastGift':lastGift};
  factory PlayerData.fromJson(Map<String,dynamic> j) => PlayerData(
    xp: j['xp'] as int? ?? 0, coins: j['coins'] as int? ?? 0,
    games:j['games'] as int? ?? 0, correct:j['correct'] as int? ?? 0,
    answered:j['answered'] as int? ?? 0, best:j['best'] as int? ?? 0,
    dark:j['dark'] as bool? ?? true, lastGift:j['lastGift'] as String? ?? '',
    categoryStats: (j['categoryStats'] as Map? ?? {}).map((k,v) => MapEntry(k as String,List<int>.from(v as List))),
  );
}
class PlayerStore {
  final SharedPreferences prefs;
  static const key = 'bilgiarena_player_v1';
  const PlayerStore(this.prefs);
  PlayerData read() {
    final saved = prefs.getString(key);
    if (saved == null) return const PlayerData();
    return PlayerData.fromJson(Map<String,dynamic>.from(jsonDecode(saved) as Map));
  }
  Future<void> save(PlayerData data) async {
    if (!await prefs.setString(key,jsonEncode(data.toJson()))) {
      throw StateError('İlerleme kaydedilemedi.');
    }
  }
}
