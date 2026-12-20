import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/native_ad_tile.dart';
import '../../core/ads/rewarded_ad.dart';
import '../../core/billing/billing.dart';
import '../../core/config/app_config.dart';
import '../../core/monetization/free_tier.dart';
import '../../core/questions.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/mission_ui.dart';
import '../../l10n/app_localizations.dart';
import '../home/home_page.dart' show sectionTitle;
import '../quiz/quiz_page.dart';

/// Station briefing: the question list for one section. Every row is a
/// big tap target — a free question opens the drill at that question, a
/// locked question opens the paywall. This is the direct fix for
/// "I tap a question and nothing opens".
class SectionPage extends ConsumerWidget {
  const SectionPage({super.key, required this.section});

  final String section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final billing = ref.watch(billingProvider);
    final pro = billing.pro;
    final paid = billing.paidVerified;
    final rewarded = ref.watch(rewardedUnlocksProvider);
    final indexes = FreeTier.indexesOf(section);
    final openIndexes = FreeTier.openIndexes(section, rewarded, paid);
    final open = openIndexes.length;
    final locked = indexes.length - open;
    final number = FreeTier.sections.indexOf(section) + 1;

    return Scaffold(
      appBar: AppBar(title: Text(sectionTitle(l, section))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
        children: [
          Material(
            color: MissionColors.navy,
            shape: cutShape(cut: 24),
            clipBehavior: Clip.antiAlias,
            child: MissionMap(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        StencilTag(text: '${l.station(number)} • ${l.briefing}'),
                        const Spacer(),
                        const RankChevrons(count: 3, width: 38),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      sectionTitle(l, section),
                      style: const TextStyle(
                        color: MissionColors.paper,
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      locked == 0
                          ? l.allOpen
                          : '${l.freeOf(open, indexes.length)} • ${l.lockedCount(locked)}',
                      style: TextStyle(
                        color: MissionColors.paper.withValues(alpha: 0.88),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SegmentedProgress(
                      fraction:
                          indexes.isEmpty ? 0 : open / indexes.length,
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: MissionColors.gold,
                          foregroundColor: MissionColors.navy,
                        ),
                        icon: const Icon(Icons.play_arrow),
                        label: Text(l.startDrill),
                        onPressed: openIndexes.isEmpty
                            ? null
                            : () => context.push('/quiz',
                                extra: QuizArgs(
                                    indexes: openIndexes, mock: false)),
                      ),
                    ),
                    if (locked > 0) ...[
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: MissionColors.paper,
                            side: const BorderSide(
                                color: MissionColors.gold, width: 1.6),
                          ),
                          icon: const Icon(Icons.ondemand_video_outlined),
                          label: Text(l.watchAd),
                          onPressed: () async {
                            final earned =
                                await ref.read(rewardedAdRunnerProvider)();
                            if (!context.mounted) return;
                            if (earned) {
                              ref
                                  .read(rewardedUnlocksProvider.notifier)
                                  .add(section,
                                      AppConfig.rewardedUnlockCount);
                              ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(l.adUnlocked)));
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(l.adUnavailable)));
                            }
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            l.tapQuestion,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < indexes.length; i++) ...[
            _QuestionRow(
              position: i,
              bankIndex: indexes[i],
              isOpen: i < open,
              onOpen: () => context.push('/quiz',
                  extra: QuizArgs(
                      indexes: openIndexes, mock: false, startAt: i)),
              onLocked: () => context.push('/paywall'),
            ),
            if (i == 5 && !pro)
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: NativeAdTile(),
              ),
          ],
        ],
      ),
    );
  }
}

class _QuestionRow extends StatelessWidget {
  const _QuestionRow({
    required this.position,
    required this.bankIndex,
    required this.isOpen,
    required this.onOpen,
    required this.onLocked,
  });

  final int position;
  final int bankIndex;
  final bool isOpen;
  final VoidCallback onOpen;
  final VoidCallback onLocked;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final q = bank[bankIndex];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: MissionPlate(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        borderColor: isOpen
            ? MissionColors.olive.withValues(alpha: 0.55)
            : MissionColors.gold.withValues(alpha: 0.7),
        onTap: isOpen ? onOpen : onLocked,
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: ShapeDecoration(
                color: isOpen ? MissionColors.olive : MissionColors.navy,
                shape: cutShape(cut: 10),
              ),
              alignment: Alignment.center,
              child: Text(
                '${position + 1}',
                style: TextStyle(
                  color:
                      isOpen ? Colors.white : MissionColors.goldBright,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  q.q,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isOpen
                        ? null
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              children: [
                Icon(
                  isOpen ? Icons.play_circle_outline : Icons.lock_outline,
                  color: isOpen ? MissionColors.oliveDark : MissionColors.gold,
                ),
                const SizedBox(height: 2),
                Text(
                  isOpen ? l.freeTag : l.lockedTag,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                    color:
                        isOpen ? MissionColors.oliveDark : MissionColors.gold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
