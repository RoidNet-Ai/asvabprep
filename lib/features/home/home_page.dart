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
      _ => section,
    };

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final pro = ref.watch(billingProvider).pro;
    final rewarded = ref.watch(rewardedUnlocksProvider);
    final wrong = ref.watch(wrongProvider);
    final scheme = Theme.of(context).colorScheme;
    final totalFree = FreeTier.sections
        .fold(0, (sum, s) => sum + FreeTier.openCount(s, rewarded[s] ?? 0, pro));

    return Scaffold(
      appBar: AppBar(title: Text(l.homeTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Hero: navy gradient with a gold star, the app identity.
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [Color(0xFF1B2A6B), Color(0xFF2E4A9E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.star, color: Color(0xFFF2A900), size: 36),
                const SizedBox(height: 8),
                Text(l.heroTitle,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(l.heroSub,
                    style: const TextStyle(color: Colors.white70, fontSize: 16)),
                const SizedBox(height: 8),
                Chip(
                  label: Text(pro
                      ? l.allOpen
                      : '${l.freeQuestions(totalFree)} • ${l.totalQuestions(bank.length)}'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            icon: const Icon(Icons.timer_outlined),
            label: Text('${l.mockExam} • ${l.mockSub(AppConfig.mockQuestionCount)}'),
            onPressed: () {
              final pool = FreeTier.openPool(rewarded, pro)..shuffle();
              context.push('/quiz',
                  extra: QuizArgs(
                      indexes: pool.take(AppConfig.mockQuestionCount).toList(),
                      mock: true));
            },
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.refresh),
            label: Text(wrong.isEmpty
                ? l.noMistakes
                : '${l.mistakes} • ${l.mistakesSub(wrong.length)}'),
            onPressed: wrong.isEmpty
                ? null
                : () => context.push('/quiz',
                    extra: QuizArgs(indexes: wrong.toList(), mock: false)),
          ),
          if (!pro) ...[
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              icon: const Icon(Icons.workspace_premium_outlined),
              label: Text(l.goPro),
              onPressed: () => context.push('/paywall'),
            ),
          ],
          const SizedBox(height: 20),
          Text(l.sectionsTitle,
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          for (var i = 0; i < FreeTier.sections.length; i++) ...[
            _SectionCard(section: FreeTier.sections[i]),
            const SizedBox(height: 10),
            // One labelled native ad inside the list, after the 3rd section.
            if (i == 2) const NativeAdTile(),
          ],
          const SizedBox(height: 8),
          Text(l.disclaimer,
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _SectionCard extends ConsumerWidget {
  const _SectionCard({required this.section});
  final String section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final pro = ref.watch(billingProvider).pro;
    final rewarded = ref.watch(rewardedUnlocksProvider);
    final total = FreeTier.indexesOf(section).length;
    final open = FreeTier.openCount(section, rewarded[section] ?? 0, pro);
    final locked = total - open;
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                child: Icon(_sectionIcons[section],
                    color: scheme.onPrimaryContainer),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(sectionTitle(l, section),
                        style: Theme.of(context).textTheme.titleMedium),
                    Text(
                      locked == 0
                          ? l.allOpen
                          : '${l.freeOf(open, total)} • ${l.lockedCount(locked)}',
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              if (locked > 0) const Icon(Icons.lock_outline),
            ]),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: total == 0 ? 0 : open / total),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.play_arrow),
                  label: Text(l.practice),
                  onPressed: () => context.push('/quiz',
                      extra: QuizArgs(
                          indexes:
                              FreeTier.openIndexes(section, rewarded, pro),
                          mock: false)),
                ),
              ),
              if (locked > 0) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.lock_open_outlined),
                    label: Text(l.goPro),
                    onPressed: () => context.push('/paywall'),
                  ),
                ),
              ],
            ]),
            // Rewarded entry is visible before the free part runs out.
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
    );
  }
}
