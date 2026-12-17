import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/billing/billing.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/mission_ui.dart';
import '../../l10n/app_localizations.dart';

/// Three simple pages, one idea per page. Finishing shows the paywall
/// once (never during onboarding, never to a subscriber), then home.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});
  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _controller = PageController();
  int _page = 0;

  Future<void> _finish() async {
    ref.read(onboardingProvider.notifier).complete();
    final billing = ref.read(billingProvider.notifier);
    // Wait briefly for the entitlement check so a subscriber never sees
    // the paywall; after the timeout the gate is fail-closed.
    try {
      await billing.ensureReady().timeout(const Duration(seconds: 3));
    } catch (_) {}
    if (!mounted) return;
    if (ref.read(billingProvider).pro) {
      context.go('/');
    } else {
      context.go('/');
      context.push('/paywall');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final pages = [
      (Icons.map_outlined, l.onboarding1Title, l.onboarding1Body),
      (Icons.assignment_outlined, l.onboarding2Title, l.onboarding2Body),
      (Icons.military_tech_outlined, l.onboarding3Title, l.onboarding3Body),
    ];
    return Scaffold(
      backgroundColor: MissionColors.navy,
      body: MissionMap(
        child: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(onPressed: _finish, style: TextButton.styleFrom(foregroundColor: MissionColors.goldBright), child: Text(l.skip)),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: pages.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const ShieldBadge(size: 92),
                      const SizedBox(height: 14),
                      Icon(pages[i].$1,
                          size: 40, color: MissionColors.goldBright),
                      const SizedBox(height: 28),
                      Text(pages[i].$2,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: MissionColors.paper,
                              fontSize: 28,
                              fontWeight: FontWeight.w900)),
                      const SizedBox(height: 12),
                      Text(pages[i].$3,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: MissionColors.paper
                                  .withValues(alpha: 0.88),
                              fontSize: 18,
                              height: 1.45)),
                    ],
                  ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < pages.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: RankChevrons(
                      count: i + 1,
                      width: 34,
                      color: i <= _page
                          ? MissionColors.goldBright
                          : MissionColors.paper.withValues(alpha: 0.3),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: MissionColors.gold,
                    foregroundColor: MissionColors.navy,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () {
                    if (_page == pages.length - 1) {
                      _finish();
                    } else {
                      _controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut);
                    }
                  },
                  child: Text(_page == pages.length - 1 ? l.start : l.next),
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}
