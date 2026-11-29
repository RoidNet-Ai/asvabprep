import 'package:flutter/material.dart';
import 'core/questions.dart';
import 'core/strings.dart';

void main() => runApp(const CnaApp());

class CnaApp extends StatelessWidget {
  const CnaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
    ),
    darkTheme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.teal,
        brightness: Brightness.dark,
      ),
    ),
    home: const QuizPage(),
  );
}

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});
  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  final s = S('en');
  late List<Q> quiz = [...bank]..shuffle();
  int i = 0;
  int correct = 0;
  int? picked;

  @override
  Widget build(BuildContext context) {
    if (i >= quiz.length) return _result();
    final q = quiz[i];
    return Scaffold(
      appBar: AppBar(title: Text('${s.t('app_name')}  ${i + 1}/${quiz.length}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Chip(label: Text(q.domain)),
          const SizedBox(height: 8),
          Text(q.q, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          for (var c = 0; c < q.choices.length; c++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _choice(q, c),
            ),
          if (picked != null) ...[
            Card(
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(q.why),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => setState(() {
                i++;
                picked = null;
              }),
              child: Text(s.t('next')),
            ),
          ],
        ],
      ),
    );
  }

  Widget _choice(Q q, int c) {
    final done = picked != null;
    final isRight = c == q.answer;
    final isPicked = c == picked;
    Color? bg;
    if (done && isRight) bg = Colors.green.withValues(alpha: 0.25);
    if (done && isPicked && !isRight) bg = Colors.red.withValues(alpha: 0.25);
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: bg,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.all(14),
      ),
      onPressed: done
          ? null
          : () => setState(() {
              picked = c;
              if (c == q.answer) correct++;
            }),
      child: Text(q.choices[c]),
    );
  }

  Widget _result() {
    final pct = (100 * correct / quiz.length).round();
    return Scaffold(
      appBar: AppBar(title: Text(s.t('app_name'))),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$pct%', style: const TextStyle(fontSize: 64, fontWeight: FontWeight.bold)),
            Text('$correct / ${quiz.length}'),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => setState(() {
                quiz = [...bank]..shuffle();
                i = 0;
                correct = 0;
                picked = null;
              }),
              child: Text(s.t('restart')),
            ),
          ],
        ),
      ),
    );
  }
}
