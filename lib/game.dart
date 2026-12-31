import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'progress.dart';

enum GameMode { classic, quick, survival, millionaire, trueFalse, daily, visual, chain, review }
extension GameModeText on GameMode {
  String get label => switch(this) {
    GameMode.classic => 'Klasik Yarışma',
    GameMode.quick => 'Hızlı Yarışma',
    GameMode.survival => 'Hayatta Kal',
    GameMode.millionaire => 'Milyoner',
    GameMode.trueFalse => 'Doğru / Yanlış',
    GameMode.daily => 'Günlük Arena',
    GameMode.visual => 'Görseli Tahmin Et',
    GameMode.chain => 'Bilgi Zinciri',
    GameMode.review => 'Yanlışlarım',
  };
  String get rule => switch(this) {
    GameMode.classic => '10 soru • Süre sınırsız',
    GameMode.quick => '60 saniye • En çok 60 soru',
    GameMode.survival => '3 can • En çok 100 soru',
    GameMode.millionaire => '15 soru • Bir yanlışta biter',
    GameMode.trueFalse => '10 soru • İki seçenek',
    GameMode.daily => '10 soru • Günde bir kez',
    GameMode.visual => '10 görsel soru',
    GameMode.chain => '20 soru • En uzun doğru serisi',
    GameMode.review => 'En çok 10 yanlış soru',
  };
}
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
  final String? image;
  bool get isVisual=>image!=null;
  const Question({required this.id, required this.factId, required this.category,
    required this.prompt, required this.explanation, required this.difficulty,
    required this.choices, required this.answer,this.image});
  factory Question.fromJson(Map<String, dynamic> j) => Question(
    id: j['id'] as String, factId: j['factId'] as String,
    category: j['category'] as String, prompt: j['prompt'] as String,
    explanation: j['explanation'] as String, difficulty: Difficulty.values.byName(j['difficulty'] as String),
    choices: List<String>.from(j['choices'] as List), answer: j['answer'] as int,image:j['image'] as String?,
  );
  Question asTrueFalse(Random rng) {
    final truth = rng.nextBool();
    final wrongs = List<int>.generate(choices.length,(i)=>i).where((i)=>i!=answer).toList();
    final option = truth ? choices[answer] : choices[wrongs[rng.nextInt(wrongs.length)]];
    return Question(id:id, factId:factId, category:category, difficulty:difficulty,
      prompt:'$prompt\n\nÖnerilen cevap: $option',
      choices:const ['Doğru','Yanlış'], answer:truth?0:1,
      explanation:'Doğru cevap: ${choices[answer]}. $explanation');
  }
  Question shuffled(Random rng) {
    final indices = List<int>.generate(choices.length, (i) => i)..shuffle(rng);
    return Question(id: id, factId: factId, category: category, prompt: prompt,
      explanation: explanation, difficulty: difficulty,
      choices: indices.map((i) => choices[i]).toList(), answer: indices.indexOf(answer),image:image);
  }
}
class QuestionBank {
  final List<Question> questions;
  const QuestionBank(this.questions);
  int get textCount=>questions.where((q)=>!q.isVisual).length;
  int get visualCount=>questions.where((q)=>q.isVisual).length;
  int countFor(String category)=>questions.where((q)=>!q.isVisual&&q.category==category).length;
  List<Question> reviewQuestions(List<String> ids){
    final wanted=ids.toSet();
    return questions.where((q)=>wanted.contains(q.id)).toList();
  }
  int reviewCount(List<String> ids)=>reviewQuestions(ids).length;
  static Future<QuestionBank> load() async {
    final text = await rootBundle.loadString('assets/questions.json');
    return QuestionBank((jsonDecode(text) as List).map((j) => Question.fromJson(Map<String,dynamic>.from(j as Map))).toList());
  }
  List<Question> round(String category, Difficulty difficulty, {int count = 10, Random? random}) {
    final rng = random ?? Random();
    final matches = questions.where((q) => !q.isVisual && (category == 'all' || q.category == category)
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
  List<Question> dailyRound(DateTime date){
    final seed=date.year*10000+date.month*100+date.day;
    return round('all',Difficulty.mixed,random:Random(seed));
  }
  List<Question> modeRound(GameMode mode, String category, Difficulty difficulty, {Random? random,DateTime? date,List<String> missedIds=const []}) {
    final rng=random??Random();
    switch(mode){
      case GameMode.classic: return round(category,difficulty,random:rng);
      case GameMode.daily: return dailyRound(date??DateTime.now());
      case GameMode.chain: return round('all',Difficulty.mixed,count:20,random:rng);
      case GameMode.visual:
        final visual=questions.where((q)=>q.isVisual).toList()..shuffle(rng);
        if(visual.length<10)throw StateError('Yeterli görsel soru yok.');
        return visual.take(10).map((q)=>q.shuffled(rng)).toList();
      case GameMode.review:
        final missed=missedIds.toSet(),seen=<String>{};
        final candidates=questions.where((q)=>missed.contains(q.id)).toList()..shuffle(rng);
        return candidates.where((q)=>seen.add(q.factId)).take(10).map((q)=>q.shuffled(rng)).toList();
      case GameMode.quick: return round('all',Difficulty.mixed,count:60,random:rng);
      case GameMode.survival: return round('all',Difficulty.mixed,count:100,random:rng);
      case GameMode.millionaire:
        return [
          ...round('all',Difficulty.easy,count:5,random:rng),
          ...round('all',Difficulty.medium,count:5,random:rng),
          ...round('all',Difficulty.hard,count:5,random:rng),
        ];
      case GameMode.trueFalse:
        return round('all',Difficulty.mixed,random:rng).map((q)=>q.asTrueFalse(rng)).toList();
    }
  }
  Question? replacement(Question current, String category, GameMode mode,
    Set<String> excluded, {Random? random}) {
    final rng=random??Random();
    final pool=questions.where((q)=>(mode==GameMode.visual?q.isVisual:!q.isVisual)&&(category=='all'||q.category==category)
      && !excluded.contains(q.factId)).toList();
    if(pool.isEmpty)return null;
    final same=pool.where((q)=>q.difficulty==current.difficulty).toList();
    // Milyoner questions retain their exact difficulty stage.
    if(mode==GameMode.millionaire && same.isEmpty)return null;
    final candidates=same.isNotEmpty?same:pool;
    final q=candidates[rng.nextInt(candidates.length)].shuffled(rng);
    return mode==GameMode.trueFalse?q.asTrueFalse(rng):q;
  }
}

/// The game state is separated from the UI/advertisements so scoring and
/// one-time joker redemption can be tested without plugins.
class GameSession {
  final GameMode mode;
  final List<Question> questions;
  final List<int> answers=[];
  final Set<String> retired={};
  final Set<int> eliminated={};
  int index=0, seconds=60, lives=3;
  bool halfUsed=false, replaceUsed=false, timeUsed=false, lifeUsed=false;
  GameSession(this.mode,List<Question> planned):questions=List.of(planned){
    if(questions.isEmpty)throw ArgumentError('Boş yarışma');
  }
  Question get current=>questions[index];
  int? get selected=>answers.length>index?answers[index]:null;
  bool get answered=>selected!=null;
  int get score=>List.generate(answers.length,(i)=>answers[i]==questions[i].answer).where((b)=>b).length;
  int get currentChain{
    var n=0;
    for(var i=answers.length-1;i>=0;i--){if(answers[i]!=questions[i].answer)break;n++;}
    return n;
  }
  int get bestChain{
    var current=0,best=0;
    for(var i=0;i<answers.length;i++){
      current=answers[i]==questions[i].answer?current+1:0;best=max(best,current);
    }
    return best;
  }
  bool get timedOut=>mode==GameMode.quick&&seconds<=0;
  bool get outOfLives=>mode==GameMode.survival&&lives<=0;
  bool get wrongMillionaire=>mode==GameMode.millionaire&&answered&&selected!=current.answer;
  bool get mustEnd=>timedOut||outOfLives||wrongMillionaire||(answered&&index+1==questions.length);
  bool get canHalf=>mode!=GameMode.daily&&mode!=GameMode.review&&!answered&&!timedOut&&!halfUsed&&current.choices.length==4;
  bool get canReplace=>mode!=GameMode.daily&&mode!=GameMode.review&&!answered&&!timedOut&&!replaceUsed;
  bool get canTime=>mode==GameMode.quick&&!timeUsed&&!timedOut&&!mustEnd;
  bool get canLife=>mode==GameMode.survival&&!lifeUsed&&lives<3&&!(answered&&index+1==questions.length);
  Set<String> get excluded=>{...retired,...questions.map((q)=>q.factId)};
  bool choose(int choice){
    if(answered||mustEnd||choice<0||choice>=current.choices.length||eliminated.contains(choice))return false;
    answers.add(choice);
    if(mode==GameMode.survival&&choice!=current.answer)lives--;
    return true;
  }
  bool advance(){
    if(!answered||mustEnd)return false;
    index++;eliminated.clear();return true;
  }
  bool tick(){
    if(mode!=GameMode.quick||timedOut||mustEnd)return false;
    seconds--;return true;
  }
  bool useHalf({Random? random}){
    if(!canHalf)return false;
    final wrongs=List<int>.generate(current.choices.length,(i)=>i).where((i)=>i!=current.answer).toList()..shuffle(random??Random());
    eliminated.addAll(wrongs.take(2));halfUsed=true;return true;
  }
  bool useReplacement(Question replacement){
    if(!canReplace||excluded.contains(replacement.factId))return false;
    retired.add(current.factId);
    questions[index]=replacement;eliminated.clear();replaceUsed=true;return true;
  }
  bool useTime(){
    if(!canTime)return false;
    seconds+=15;timeUsed=true;return true;
  }
  bool useLife(){
    if(!canLife)return false;
    lives++;lifeUsed=true;return true;
  }
  RoundResult result(String category,Difficulty difficulty,{DateTime? date}){
    final reason=timedOut?'Süre doldu':outOfLives?'Canların bitti':wrongMillionaire?'Yanlış cevap — yarışma sona erdi':'Yarışma tamamlandı';
    return RoundResult(category,difficulty,questions.take(answers.length).toList(),List.of(answers),mode:mode,endReason:reason,date:date);
  }
}
class RoundResult {
  final String category;
  final Difficulty difficulty;
  final List<Question> questions;
  final List<int> answers;
  final DateTime date;
  final GameMode mode;
  final String endReason;
  RoundResult(this.category, this.difficulty, this.questions, this.answers,
      {DateTime? date,this.mode=GameMode.classic,this.endReason='Yarışma tamamlandı'}) : date = date ?? DateTime.now();
  int get correct => List.generate(questions.length, (i) => answers[i] == questions[i].answer).where((v) => v).length;
  int get total => questions.length;
  int get longestChain{
    var current=0,best=0;
    for(var i=0;i<answers.length;i++){
      current=answers[i]==questions[i].answer?current+1:0;
      best=max(best,current);
    }
    return best;
  }
  int get recordScore=>mode==GameMode.chain?longestChain:correct;
  int get xp => total==0?0:10 + correct * 10+(mode==GameMode.daily&&total==10?50:0)+(mode==GameMode.chain?longestChain*5:0);
  int get coins => total==0?0:5 + correct * 3+(mode==GameMode.daily&&total==10?25:0);
}
class PlayerData {
  final int xp, coins, games, correct, answered, best;
  final bool dark;
  final Map<String, List<int>> categoryStats;
  final Map<String,int> modeBests;
  final String lastGift;
  final ArenaProgress progress;
  final List<String> missedIds;
  final int avatar;
  final Map<String,List<int>> dailyStats; // games, correct, answered, round XP
  const PlayerData({this.xp = 0, this.coins = 0, this.games = 0, this.correct = 0,
    this.answered = 0, this.best = 0, this.dark = true, this.categoryStats = const {},
    this.lastGift = '', this.modeBests=const {},this.progress=const ArenaProgress(),this.missedIds=const [],this.avatar=0,this.dailyStats=const {}});
  int modeBest(GameMode mode)=>modeBests[mode.name]??(mode==GameMode.classic?best:0);
  int get level => xp ~/ 200 + 1;
  int get levelXp => xp % 200;
  int get accuracy => answered == 0 ? 0 : (correct * 100 / answered).round();
  PlayerData copyWith({int? xp, int? coins, int? games, int? correct, int? answered, int? best,
    bool? dark, Map<String,List<int>>? categoryStats, String? lastGift,Map<String,int>? modeBests,ArenaProgress? progress,List<String>? missedIds,int? avatar,Map<String,List<int>>? dailyStats}) => PlayerData(
      xp: xp ?? this.xp, coins: coins ?? this.coins, games: games ?? this.games,
      correct: correct ?? this.correct, answered: answered ?? this.answered, best: best ?? this.best,
      dark: dark ?? this.dark, categoryStats: categoryStats ?? this.categoryStats,
      lastGift: lastGift ?? this.lastGift,modeBests:modeBests??this.modeBests,progress:progress??this.progress,missedIds:missedIds??this.missedIds,avatar:avatar??this.avatar,dailyStats:dailyStats??this.dailyStats);
  PlayerData touch(DateTime when)=>copyWith(progress:progress.roll(when));
  PlayerData claimTask(TaskSpec task,DateTime now){
    final p=progress.roll(now).claim(task);
    return copyWith(progress:p,xp:xp+task.xp,coins:coins+task.coins);
  }
  PlayerData claimGift(DateTime now){
    final p=progress.roll(now);
    return copyWith(progress:p.claimGift(now),coins:coins+p.nextGift,lastGift:dayKey(now));
  }
  PlayerData giftBonus(DateTime now){
    final p=progress.roll(now);
    return copyWith(progress:p.claimGiftBonus(now),coins:coins+p.n('lastGiftValue'));
  }
  PlayerData spinWheel(DateTime now,int prize,{required bool bonus}){
    if(!wheelRewards.contains(prize))throw ArgumentError('Geçersiz çark ödülü');
    return copyWith(progress:progress.roll(now).spin(now,bonus:bonus),coins:coins+prize);
  }
  PlayerData buyShield(DateTime now){
    if(coins<100)throw StateError('100 jeton gerekli.');
    return copyWith(progress:progress.roll(now).buyShield(),coins:coins-100);
  }
  PlayerData record(RoundResult result) {
    final daily=result.mode==GameMode.daily&&result.total==10;
    if(result.mode==GameMode.daily&&(!daily||!progress.canArena(result.date)))return this;
    final stats = categoryStats.map((k,v) => MapEntry(k,List<int>.of(v)));
    for (var i=0;i<result.questions.length;i++) {
      final q = result.questions[i];
      final entry = stats.putIfAbsent(q.category, () => [0,0]);
      entry[0] += result.answers[i] == q.answer ? 1 : 0;
      entry[1] += 1;
    }
    final missed=missedIds.toSet();
    for(var i=0;i<result.questions.length;i++){
      final q=result.questions[i];
      if(result.answers[i]==q.answer){missed.remove(q.id);}else{missed.add(q.id);}
    }
    final days=dailyStats.map((k,v)=>MapEntry(k,List<int>.of(v)));
    if(result.total>0){
      final entry=days.putIfAbsent(dayKey(result.date),()=>[0,0,0,0]);
      entry[0]++;entry[1]+=result.correct;entry[2]+=result.total;entry[3]+=result.xp;
      final keys=days.keys.toList()..sort();
      for(final key in keys.take(max(0,keys.length-366))){days.remove(key);}
    }
    final records=Map<String,int>.from(modeBests);
    records[result.mode.name]=max(modeBest(result.mode),result.recordScore);
    return copyWith(xp: xp + result.xp, coins: coins + result.coins, games: games + 1,
      correct: correct + result.correct, answered: answered + result.total,
      best:result.mode==GameMode.classic?max(best,result.correct):best,categoryStats:stats,modeBests:records,progress:progress.record(result.correct,result.date,arena:daily,played:result.total>0),missedIds:missed.toList()..sort(),dailyStats:days);
  }
  Map<String,dynamic> toJson() => {'xp':xp,'coins':coins,'games':games,'correct':correct,
    'answered':answered,'best':best,'dark':dark,'categoryStats':categoryStats,'lastGift':lastGift,'modeBests':modeBests,'progress':progress.toJson(),'missedIds':missedIds,'avatar':avatar,'dailyStats':dailyStats};
  factory PlayerData.fromJson(Map<String,dynamic> j) => PlayerData(
    xp: j['xp'] as int? ?? 0, coins: j['coins'] as int? ?? 0,
    games:j['games'] as int? ?? 0, correct:j['correct'] as int? ?? 0,
    answered:j['answered'] as int? ?? 0, best:j['best'] as int? ?? 0,
    dark:j['dark'] as bool? ?? true, lastGift:j['lastGift'] as String? ?? '',
    modeBests: Map<String,int>.from(j['modeBests'] as Map? ?? {}),
    progress:ArenaProgress.fromJson(Map<String,dynamic>.from(j['progress'] as Map? ?? {})),
    missedIds:List<String>.from(j['missedIds'] as List? ?? []),
    avatar:j['avatar'] as int? ?? 0,
    dailyStats:(j['dailyStats'] as Map? ?? {}).map((k,v)=>MapEntry(k as String,List<int>.from(v as List))),
    categoryStats: (j['categoryStats'] as Map? ?? {}).map((k,v) => MapEntry(k as String,List<int>.from(v as List))),
  );
}
class BackupCodec {
  static String encode(PlayerData p)=>const JsonEncoder.withIndent('  ').convert({
    'app':'Quizvion','schema':1,'createdAt':DateTime.now().toIso8601String(),'player':p.toJson()
  });
  static PlayerData decode(String source){
    if(source.length>1024*1024)throw const FormatException('Yedek dosyası çok büyük.');
    final root=jsonDecode(source);
    if(root is! Map||(root['app']!='Quizvion'&&root['app']!='BilgiArena')||root['schema']!=1||root['player'] is! Map){
      throw const FormatException('Geçerli bir Quizvion veya BilgiArena JSON yedeği değil.');
    }
    final raw=Map<String,dynamic>.from(root['player'] as Map);
    for(final key in ['xp','coins','games','correct','answered','best']){
      if(raw[key] is! int)throw const FormatException('Eksik veya hatalı yedek alanı.');
    }
    if(raw['dark'] is! bool)throw const FormatException('Tema kaydı eksik.');
    final p=PlayerData.fromJson(raw);
    bool valid(int x)=>x>=0&&x<=2000000000;
    if(![p.xp,p.coins,p.games,p.correct,p.answered,p.best].every(valid)||p.correct>p.answered||p.best>10||
      p.categoryStats.values.any((v)=>v.length!=2||!v.every(valid)||v[0]>v[1])||
      p.modeBests.entries.any((e)=>!GameMode.values.any((m)=>m.name==e.key)||!valid(e.value)||e.value>100)||
      !p.progress.values.values.every(valid)||p.progress.n('shield')>1||
      p.progress.n('lastGiftValue')>120||
      p.avatar<0||p.avatar>=8||p.dailyStats.length>366||
      p.dailyStats.entries.any((e)=>!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(e.key)||DateTime.tryParse(e.key)==null||e.value.length!=4||!e.value.every(valid)||e.value[1]>e.value[2])||
      p.missedIds.length>3000||p.missedIds.any((id)=>id.isEmpty||id.length>128)||
      p.progress.dates.values.any((v)=>!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(v)||DateTime.tryParse(v)==null)){
      throw const FormatException('Yedek verisi doğrulanamadı.');
    }
    return p;
  }
}
class PlayerStore {
  final SharedPreferences prefs;
  static const key = 'quizvion_player_v1';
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
