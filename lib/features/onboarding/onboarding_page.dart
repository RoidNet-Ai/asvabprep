import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/billing/billing.dart';
import '../../core/state/app_state.dart';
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
      (Icons.grid_view_outlined, l.onboarding1Title, l.onboarding1Body),
      (Icons.lightbulb_outline, l.onboarding2Title, l.onboarding2Body),
      (Icons.workspace_premium_outlined, l.onboarding3Title, l.onboarding3Body),
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(onPressed: _finish, child: Text(l.skip)),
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
                      CircleAvatar(
                        radius: 52,
                        backgroundColor: const Color(0xFF1B2A6B),
                        child: Icon(pages[i].$1,
                            size: 52, color: const Color(0xFFF2A900)),
                      ),
                      const SizedBox(height: 28),
                      Text(pages[i].$2,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 12),
                      Text(pages[i].$3,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge),
                    ],
                  ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < pages.length; i++)
                  Container(
                    margin: const EdgeInsets.all(4),
                    width: i == _page ? 22 : 9,
                    height: 9,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      color: i == _page
                          ? const Color(0xFFF2A900)
                          : Colors.grey.shade400,
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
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
    );
  }
}
