import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/native_ad_tile.dart';
import '../../core/ads/rewarded_ad.dart';
import '../../core/billing/billing.dart';
import '../../core/config/app_config.dart';
import '../../core/monetization/free_tier.dart';
import '../../core/questions.dart';
import '../../core/question_signature.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/mission_ui.dart';
import '../../l10n/app_localizations.dart';
import '../quiz/quiz_page.dart';

const _sectionIcons = <String, IconData>{
  'Arithmetic': Icons.calculate_outlined,
  'Math': Icons.functions_outlined,
  'Word knowledge': Icons.menu_book_outlined,
  'Paragraph': Icons.article_outlined,
  'Science': Icons.science_outlined,
  'Mechanical': Icons.settings_suggest_outlined,
  'Electronics': Icons.electrical_services_outlined,
  'Auto': Icons.directions_car_outlined,
  'Shop': Icons.handyman_outlined,
};

String sectionTitle(AppLocalizations l, String section) => switch (section) {
      'Arithmetic' => l.sectionArithmetic,
      'Math' => l.sectionMath,
      'Word knowledge' => l.sectionWord,
      'Paragraph' => l.sectionParagraph,
      'Science' => l.sectionScience,
      'Mechanical' => l.sectionMechanical,
      'Electronics' => l.sectionElectronics,
      'Auto' => l.sectionAuto,
      'Shop' => l.sectionShop,
      _ => section,
    };

/// Home is a mission map, not a generic section list: a navy map panel
/// with the shield badge and the dashed enlistment route, then the 9
/// stations on a vertical route line. Tapping a station plate anywhere
/// opens its briefing with the question list.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final billing = ref.watch(billingProvider);
    final pro = billing.pro;
    // The paid state the screen may announce. [pro] alone can be a cached flag
    // on a build with no store behind it, and "All questions open" printed on
    // that basis is a promise the app cannot keep.
    final paid = billing.paidVerified;
    final rewarded = ref.watch(rewardedUnlocksProvider);
    final wrong = ref.watch(wrongProvider);
    final totalFree = FreeTier.sections
        .fold(0, (sum, s) => sum + FreeTier.openCount(s, rewarded[s] ?? 0, paid));

    return Scaffold(
      appBar: AppBar(
        title: Text(l.homeTitle),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 14),
            child: RankChevrons(count: 2, width: 34),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
        children: [
          Material(
            color: MissionColors.navy,
            shape: cutShape(cut: 26),
            clipBehavior: Clip.antiAlias,
            child: MissionMap(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const ShieldBadge(size: 58),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              StencilTag(text: l.missionTag),
                              const SizedBox(height: 10),
                              Text(
                                l.heroTitle,
                                style: const TextStyle(
                                  color: MissionColors.paper,
                                  fontSize: 25,
                                  fontWeight: FontWeight.w900,
                                  height: 1.15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l.heroSub,
                      style: TextStyle(
                        color: MissionColors.paper.withValues(alpha: 0.85),
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StencilTag(
                          text: paid
                              ? l.allOpen
                              : '${l.freeQuestions(totalFree)} • ${l.totalQuestions(bank.length)}',
                          background: MissionColors.olive,
                          foreground: Colors.white,
                        ),
                        const RankChevrons(count: 3, width: 40),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            icon: const Icon(Icons.timer_outlined),
            label: Text('${l.mockExam} • ${AppConfig.mockQuestionCount}'),
            onPressed: () {
              final pool = FreeTier.openPool(rewarded, pro)..shuffle();
              context.push('/quiz',
                  extra: QuizArgs(
                      indexes: pool.take(AppConfig.mockQuestionCount).toList(),
                      mock: true));
            },
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: Text(wrong.isEmpty
                      ? l.noMistakes
                      : '${l.mistakes} • ${l.mistakesSub(wrong.length)}'),
                  onPressed: wrong.isEmpty
                      ? null
                      : () => context.push('/quiz',
                          extra:
                              QuizArgs(
                                  indexes: [
                                    for (final sig in wrong)
                                      if (bankIndexBySignature[sig] != null)
                                        bankIndexBySignature[sig]!,
                                  ],
                                  mock: false)),
                ),
              ),
              if (!pro) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: MissionColors.gold,
                      foregroundColor: MissionColors.navy,
                    ),
                    icon: const Icon(Icons.military_tech_outlined),
                    label: Text(l.goPro),
                    onPressed: () => context.push('/paywall'),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 22),
          Text(l.routeTitle, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 2),
          Text(
            l.routeSub,
            style: TextStyle(
              fontSize: 15,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < FreeTier.sections.length; i++) ...[
            _StationRow(
              number: i + 1,
              section: FreeTier.sections[i],
              isLast: i == FreeTier.sections.length - 1,
            ),
            if (i == 2)
              const Padding(
                padding: EdgeInsetsDirectional.only(start: 44, bottom: 10),
                child: NativeAdTile(),
              ),
          ],
          const SizedBox(height: 6),
          Text(
            l.disclaimer,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// One station on the enlistment route: numbered star pin on the route
/// line, cut-corner plate, rank chevrons, segmented open-progress, and
/// the rewarded entry visible before the free part runs out. The whole
/// plate is the tap target.
class _StationRow extends ConsumerWidget {
  const _StationRow({
    required this.number,
    required this.section,
    required this.isLast,
  });

  final int number;
  final String section;
  final bool isLast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final paid = ref.watch(billingProvider).paidVerified;
    final rewarded = ref.watch(rewardedUnlocksProvider);
    final total = FreeTier.indexesOf(section).length;
    final open = FreeTier.openCount(section, rewarded[section] ?? 0, paid);
    final locked = total - open;
    final scheme = Theme.of(context).colorScheme;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 44,
            child: Column(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: const ShapeDecoration(
                    color: MissionColors.navy,
                    shape: StarBorder(points: 5, innerRadiusRatio: 0.72),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$number',
                    style: const TextStyle(
                      color: MissionColors.goldBright,
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: CustomPaint(
                      size: const Size(4, double.infinity),
                      painter: _RouteLinePainter(),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: MissionPlate(
                onTap: () => context.push('/section', extra: section),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: ShapeDecoration(
                            color: MissionColors.olive,
                            shape: cutShape(cut: 12),
                          ),
                          child: Icon(_sectionIcons[section],
                              color: Colors.white, size: 26),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${l.station(number)} • ${sectionTitle(l, section)}',
                                style:
                                    Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                locked == 0
                                    ? l.allOpen
                                    : '${l.freeOf(open, total)} • ${l.lockedCount(locked)}',
                                style:
                                    TextStyle(color: scheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        RankChevrons(
                          count: 1 + (number % 3),
                          color: MissionColors.olive,
                          width: 30,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SegmentedProgress(fraction: total == 0 ? 0 : open / total),
                    const SizedBox(height: 10),
                    // Two buttons in one row leave the primary about forty
                    // points of text at 390dp, and Arabic does not break at a
                    // space there: "افتح المحطة" comes out as "افتح / المح /
                    // طة". They stack instead, each full width, which needs no
                    // measurement and reads the same in every language.
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        icon: const Icon(Icons.play_arrow),
                        label: Text(l.practice),
                        onPressed: () =>
                            context.push('/section', extra: section),
                      ),
                    ),
                    if (locked > 0) ...[
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.lock_open_outlined),
                          label: Text(l.goPro),
                          onPressed: () => context.push('/paywall'),
                        ),
                      ),
                    ],
                    if (locked > 0)
                      TextButton.icon(
                        icon: const Icon(Icons.ondemand_video_outlined),
                        label: Text(l.watchAd),
                        onPressed: () async {
                          final earned =
                              await ref.read(rewardedAdRunnerProvider)();
                          if (!context.mounted) return;
                          if (earned) {
                            ref
                                .read(rewardedUnlocksProvider.notifier)
                                .add(section, AppConfig.rewardedUnlockCount);
                            ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(l.adUnlocked)));
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(l.adUnavailable)));
                          }
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = MissionColors.gold
      ..strokeWidth = 3;
    var y = 2.0;
    while (y < size.height) {
      canvas.drawLine(
          Offset(size.width / 2, y), Offset(size.width / 2, y + 8), paint);
      y += 14;
    }
  }

  @override
  bool shouldRepaint(_RouteLinePainter old) => false;
}
