// Engine v2 for exam-prep apps: practice + timed mock + mistakes review
// + per-domain readiness. Locales: en/es (+ar where strings exist).
// Per-app config: APP_NAME key, seed color, examLength, passRatio.
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/answer_layout.dart';
import 'core/questions.dart';
import 'core/strings.dart';

import 'features/settings/settings_page.dart';
const seedColor = Color(0xFF33691E); // overridden per app
const examLength = 25;
const passRatio = 0.72; // 18/25
const secondsPerQ = 60;

const ui = <String, Map<String, String>>{
  'en': {
    'practice': 'Practice',
    'mock': 'Mock exam',
    'review': 'Review mistakes',
    'readiness': 'Readiness by section',
    'passed': 'PASSED',
    'failed': 'Not yet - keep going',
    'score': 'Score',
    'time': 'Time left',
    'next': 'Next',
    'finish': 'Finish',
    'restart': 'Restart',
    'no_mistakes': 'No mistakes yet - great!',
    'correct_of': 'correct',
    'disclaimer': 'Original practice questions - not official exam material.',
  },
  'es': {
    'practice': 'Práctica',
    'mock': 'Examen simulado',
    'review': 'Repasar errores',
    'readiness': 'Preparación por sección',
    'passed': 'APROBADO',
    'failed': 'Aún no - sigue practicando',
    'score': 'Puntuación',
    'time': 'Tiempo restante',
    'next': 'Siguiente',
    'finish': 'Terminar',
    'restart': 'Reiniciar',
    'no_mistakes': 'Sin errores aún - ¡bien!',
    'correct_of': 'correctas',
    'disclaimer': 'Preguntas de práctica originales - no material oficial.',
  },
  'ar': {
    'practice': 'تدريب',
    'mock': 'اختبار تجريبي',
    'review': 'مراجعة الأخطاء',
    'readiness': 'الجاهزية حسب القسم',
    'passed': 'ناجح',
    'failed': 'ليس بعد، واصل التدريب',
    'score': 'النتيجة',
    'time': 'الوقت المتبقي',
    'next': 'التالي',
    'finish': 'إنهاء',
    'restart': 'إعادة',
    'no_mistakes': 'لا أخطاء حتى الآن، أحسنت!',
    'correct_of': 'صحيحة',
    'disclaimer': 'أسئلة تدريب أصلية وليست مادة الاختبار الرسمية. الأسئلة بالإنجليزية. واجهة التطبيق بالعربية لم تُراجع من متحدث أصلي.',
  },
};

void main() => runApp(const ExamApp());

class ExamApp extends StatefulWidget {
  const ExamApp({super.key});
  @override
  State<ExamApp> createState() => _ExamAppState();
}

class _ExamAppState extends State<ExamApp> {
  String lang = 'en';
  String t(String k) => ui[lang]![k] ?? k;

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: seedColor)),
        darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
                seedColor: seedColor, brightness: Brightness.dark)),
        builder: (context, child) => Directionality(
            textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
            child: child!),
        home: HomePage(t: t, onLang: (l) => setState(() => lang = l), lang: lang),
      );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.t, required this.onLang, required this.lang});
  final String Function(String) t;
  final ValueChanged<String> onLang;
  final String lang;
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Set<int> _wrong = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() => _wrong = (p.getStringList('wrong') ?? []).map(int.parse).toSet());
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList('wrong', _wrong.map((e) => e.toString()).toList());
  }

  Map<String, ({int total, int wrong})> readiness() {
    final m = <String, ({int total, int wrong})>{};
    for (var idx = 0; idx < bank.length; idx++) {
      final d = bank[idx].domain;
      final cur = m[d] ?? (total: 0, wrong: 0);
      m[d] = (total: cur.total + 1, wrong: cur.wrong + (_wrong.contains(idx) ? 1 : 0));
    }
    return m;
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final r = readiness();
    return Scaffold(
      appBar: AppBar(title: Text(s[widget.lang]!['app_name'] ?? 'Exam Prep'), actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const RoidnetSettingsPage())),
          ),
        TextButton(
          onPressed: () => widget.onLang(
              widget.lang == 'en' ? 'es' : (widget.lang == 'es' ? 'ar' : 'en')),
          child: Text(
              widget.lang == 'en' ? 'ES' : (widget.lang == 'es' ? 'AR' : 'EN'),
              style: const TextStyle(color: Colors.white)),
        ),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(t('readiness'), style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        for (final e in r.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${e.key}  (${e.value.total - e.value.wrong}/${e.value.total})'),
              LinearProgressIndicator(
                value: e.value.total == 0
                    ? 0
                    : (e.value.total - e.value.wrong) / e.value.total,
              ),
            ]),
          ),
        const SizedBox(height: 16),
        FilledButton.icon(
          icon: const Icon(Icons.play_arrow),
          label: Text(t('practice')),
          onPressed: () => _start(practice: true),
        ),
        const SizedBox(height: 8),
        FilledButton.tonalIcon(
          icon: const Icon(Icons.timer),
          label: Text('${t('mock')} (${examLength > bank.length ? bank.length : examLength} q)'),
          onPressed: () => _start(practice: false),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.refresh),
          label: Text('${t('review')} (${_wrong.length})'),
          onPressed: _wrong.isEmpty
              ? null
              : () => _start(practice: true, only: _wrong.toList()),
        ),
        const SizedBox(height: 16),
        Text(t('disclaimer'),
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      ]),
    );
  }

  void _start({required bool practice, List<int>? only}) {
    final idx = only ?? (List.generate(bank.length, (i) => i)..shuffle());
    final qs = idx.map((i) => MapEntry(i, bank[i])).toList();
    final take = practice ? qs : qs.take(examLength.clamp(1, bank.length)).toList();
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => QuizPage(
        items: take,
        mock: !practice,
        t: widget.t,
        onResult: (qIdx, ok) {
          setState(() {
            ok ? _wrong.remove(qIdx) : _wrong.add(qIdx);
          });
          _save();
        },
      ),
    ));
  }
}

class QuizPage extends StatefulWidget {
  const QuizPage({super.key, required this.items, required this.mock, required this.t, required this.onResult});
  final List<MapEntry<int, Q>> items;
  final bool mock;
  final String Function(String) t;
  final void Function(int bankIndex, bool correct) onResult;
  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int i = 0;
  int correct = 0;
  int? picked;
  late int _left;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _left = widget.items.length * secondsPerQ;
    if (widget.mock) {
      _timer = Timer.periodic(const Duration(seconds: 1), (tm) {
        setState(() {
          _left--;
          if (_left <= 0) _end();
        });
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _end() {
    _timer?.cancel();
    setState(() => i = widget.items.length);
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    if (i >= widget.items.length) return _result();
    final q = widget.items[i].value.laidOut(widget.items[i].key);
    return Scaffold(
      appBar: AppBar(title: Text(
          '${i + 1}/${widget.items.length}${widget.mock ? '  -  ${t('time')}: ${_left ~/ 60}:${(_left % 60).toString().padLeft(2, '0')}' : ''}')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Chip(label: Text(q.domain)),
        const SizedBox(height: 8),
        Text(q.q, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        for (var c = 0; c < q.choices.length; c++) _choice(q, c),
        if (picked != null && !widget.mock) ...[
          Card(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: Padding(padding: const EdgeInsets.all(12), child: Text(q.why)),
          ),
          const SizedBox(height: 8),
        ],
        if (picked != null)
          FilledButton(
            onPressed: () => setState(() {
              i++;
              picked = null;
              if (i >= widget.items.length) _timer?.cancel();
            }),
            child: Text(i + 1 >= widget.items.length ? t('finish') : t('next')),
          ),
        if (widget.mock) ...[
          const SizedBox(height: 8),
          OutlinedButton(onPressed: _end, child: Text(t('finish'))),
        ],
      ]),
    );
  }

  Widget _choice(Q q, int c) {
    Color? bg;
    if (picked != null) {
      if (c == q.answer) bg = Colors.green.shade100;
      if (c == picked && picked != q.answer) bg = Colors.red.shade100;
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: bg),
        onPressed: picked != null
            ? null
            : () => setState(() {
                  picked = c;
                  final ok = c == q.answer;
                  if (ok) correct++;
                  widget.onResult(widget.items[i].key, ok);
                }),
        child: Align(
            alignment: Alignment.centerLeft,
            child: Text(q.choices[c], style: const TextStyle(fontSize: 15))),
      ),
    );
  }

  Widget _result() {
    final t = widget.t;
    final ratio = widget.items.isEmpty ? 0.0 : correct / widget.items.length;
    final passed = ratio >= passRatio;
    return Scaffold(
      appBar: AppBar(title: Text(t('score'))),
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('$correct / ${widget.items.length} ${t('correct_of')}',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          Text('${(ratio * 100).round()}%'),
          const SizedBox(height: 8),
          Text(widget.mock ? (passed ? t('passed') : t('failed')) : '',
              style: TextStyle(
                  fontSize: 20,
                  color: passed ? Colors.green : Colors.orange,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(t('restart'))),
        ]),
      ),
    );
  }
}
