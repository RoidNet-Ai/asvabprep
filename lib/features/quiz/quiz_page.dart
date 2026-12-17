import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/fullscreen_ads.dart';
import '../../core/answer_layout.dart';
import '../../core/config/app_config.dart';
import '../../core/questions.dart';
import '../../core/state/app_state.dart';
import '../../l10n/app_localizations.dart';
import '../home/home_page.dart' show sectionTitle;

class QuizArgs {
  const QuizArgs({required this.indexes, required this.mock});
  final List<int> indexes;
  final bool mock;
}

class QuizPage extends ConsumerStatefulWidget {
  const QuizPage({super.key, required this.args});
  final QuizArgs args;
  @override
  ConsumerState<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends ConsumerState<QuizPage> {
  int _i = 0;
  int _correct = 0;
  int? _picked;
  late int _left;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _left = widget.args.indexes.length * AppConfig.mockSecondsPerQuestion;
    if (widget.args.mock) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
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
    setState(() => _i = widget.args.indexes.length);
    // Natural break: one interstitial after a finished session.
    FullScreenAds.maybeShowInterstitial();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    if (_i >= widget.args.indexes.length) return _result(l);
    final bankIndex = widget.args.indexes[_i];
    final q = bank[bankIndex].laidOut(bankIndex);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.args.mock
            ? '${l.questionOf(_i + 1, widget.args.indexes.length)} • ${l.timeLeft}: ${_left ~/ 60}:${(_left % 60).toString().padLeft(2, '0')}'
            : l.questionOf(_i + 1, widget.args.indexes.length)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Chip(label: Text(sectionTitle(l, q.domain))),
          const SizedBox(height: 12),
          // Questions stay in English (the real ASVAB is in English).
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(q.q, style: Theme.of(context).textTheme.titleLarge),
          ),
          const SizedBox(height: 16),
          for (var c = 0; c < q.choices.length; c++) _choice(q, c, bankIndex),
          if (_picked != null && !widget.args.mock) ...[
            Card(
              color: _picked == q.answer
                  ? scheme.secondaryContainer
                  : scheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_picked == q.answer ? l.correct : l.wrongAnswer,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(q.why,
                          style: Theme.of(context).textTheme.bodyLarge),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (_picked != null)
            FilledButton(
              onPressed: () => setState(() {
                _i++;
                _picked = null;
                if (_i >= widget.args.indexes.length) _end();
              }),
              child: Text(_i + 1 >= widget.args.indexes.length
                  ? l.finish
                  : l.next),
            ),
          if (widget.args.mock) ...[
            const SizedBox(height: 8),
            OutlinedButton(onPressed: _end, child: Text(l.finish)),
          ],
        ],
      ),
    );
  }

  Widget _choice(Q q, int c, int bankIndex) {
    Color? bg;
    if (_picked != null && !widget.args.mock) {
      if (c == q.answer) bg = Colors.green.shade100;
      if (c == _picked && _picked != q.answer) bg = Colors.red.shade100;
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        ),
        onPressed: _picked != null
            ? null
            : () => setState(() {
                  _picked = c;
                  final ok = c == q.answer;
                  if (ok) _correct++;
                  ref.read(wrongProvider.notifier).record(bankIndex, ok);
                }),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Text(q.choices[c],
                style: const TextStyle(fontSize: 17)),
          ),
        ),
      ),
    );
  }

  Widget _result(AppLocalizations l) {
    final total = widget.args.indexes.length;
    final ratio = total == 0 ? 0.0 : _correct / total;
    final passed = ratio >= AppConfig.mockPassRatio;
    return Scaffold(
      appBar: AppBar(title: Text(l.score)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(passed ? Icons.emoji_events_outlined : Icons.school_outlined,
                  size: 64, color: const Color(0xFFF2A900)),
              const SizedBox(height: 16),
              Text('$_correct / $total',
                  style: const TextStyle(
                      fontSize: 34, fontWeight: FontWeight.bold)),
              Text('${(ratio * 100).round()}%',
                  style: const TextStyle(fontSize: 20)),
              if (widget.args.mock) ...[
                const SizedBox(height: 8),
                Text(passed ? l.passed : l.notYet,
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: passed ? Colors.green : Colors.orange)),
              ],
              const SizedBox(height: 24),
              FilledButton(
                  onPressed: () => context.go('/'), child: Text(l.restart)),
            ],
          ),
        ),
      ),
    );
  }
}
