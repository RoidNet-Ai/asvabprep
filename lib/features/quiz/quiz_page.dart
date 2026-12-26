import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/fullscreen_ads.dart';
import '../../core/answer_layout.dart';
import '../../core/config/app_config.dart';
import '../../core/questions.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/mission_ui.dart';
import '../../l10n/app_localizations.dart';
import '../home/home_page.dart' show sectionTitle;

class QuizArgs {
  const QuizArgs({required this.indexes, required this.mock, this.startAt = 0});
  final List<int> indexes;
  final bool mock;

  /// Position inside [indexes] to open first, so tapping a question in
  /// the station briefing opens exactly that question.
  final int startAt;
}

class QuizPage extends ConsumerStatefulWidget {
  const QuizPage({super.key, required this.args});
  final QuizArgs args;
  @override
  ConsumerState<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends ConsumerState<QuizPage> {
  late int _i;
  int _correct = 0;
  int? _picked;
  late int _left;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _i = widget.args.startAt.clamp(0, widget.args.indexes.length);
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
    final q = bank[bankIndex].laidOut();
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        // Mock mode shows progress and the countdown, and nothing else: the
        // localised sentence plus a "Time left" label overflowed the bar in all
        // three languages and the app clipped it with an ellipsis, so the time
        // left - the one thing a timed mock exists to show - was the part cut.
        // _left counts down from questions x 60 seconds (app_config.dart), so
        // this reads 25:00 at the start of a 25-question mock.
        title: Text(widget.args.mock
            ? '${_i + 1}/${widget.args.indexes.length} • ${_left ~/ 60}:${(_left % 60).toString().padLeft(2, '0')}'
            : l.questionOf(_i + 1, widget.args.indexes.length)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(children: [
            StencilTag(
              text: sectionTitle(l, q.domain).toUpperCase(),
              background: MissionColors.olive,
              foreground: Colors.white,
            ),
            const Spacer(),
            const RankChevrons(count: 2, color: MissionColors.olive, width: 34),
          ]),
          const SizedBox(height: 12),
          // Questions stay in English (the real ASVAB is in English).
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(q.q, style: Theme.of(context).textTheme.titleLarge),
          ),
          const SizedBox(height: 16),
          for (var c = 0; c < q.choices.length; c++) _choice(q, c, bankIndex),
          if (_picked != null && !widget.args.mock) ...[
            MissionPlate(
              color: _picked == q.answer
                  ? scheme.secondaryContainer
                  : scheme.errorContainer,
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
      if (c == q.answer) bg = const Color(0xFFDCE5C8);
      if (c == _picked && _picked != q.answer) bg = Colors.red.shade100;
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: MissionColors.ink,
          elevation: 0,
          shape: cutShape(
            cut: 12,
            side: const BorderSide(color: MissionColors.olive, width: 1.4),
          ),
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
          child: Row(children: [
            Container(
              width: 30,
              height: 30,
              decoration: ShapeDecoration(
                color: MissionColors.navy,
                shape: cutShape(cut: 8),
              ),
              alignment: Alignment.center,
              child: Text(
                'ABCD'[c],
                style: const TextStyle(
                  color: MissionColors.goldBright,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(q.choices[c],
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.bold)),
              ),
            ),
          ]),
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
              const ShieldBadge(size: 84),
              const SizedBox(height: 10),
              const RankChevrons(count: 3, width: 52),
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
                        color: passed ? MissionColors.oliveDark : MissionColors.gold)),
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
