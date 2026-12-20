import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/billing/billing.dart';
import '../../core/billing/store.dart';
import '../../core/config/app_config.dart';
import '../../core/widgets/mission_ui.dart';
import '../../l10n/app_localizations.dart';

/// Paywall with real store prices only. Closing the first paywall opens
/// the discount offer (real discount products); closing that goes home.
/// When no store is configured (no RevenueCat key yet) the page says so
/// plainly instead of inventing prices.
class PaywallPage extends ConsumerWidget {
  const PaywallPage({super.key, this.discount = false});
  final bool discount;

  void _close(BuildContext context) {
    if (!discount) {
      context.pushReplacement('/paywall', extra: 'discount');
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final billing = ref.watch(billingProvider);
    final offerings = discount ? billing.welcome : billing.current;
    final plans = offerings?.plans ?? const <StorePlan>[];
    final order = discount
        ? BillingConfig.discountKinds
        : const [
            BillingConfig.weekly,
            BillingConfig.monthly,
            BillingConfig.yearly,
            BillingConfig.lifetime,
          ];
    String label(String kind) {
      if (kind == BillingConfig.weekly) return l.weekly;
      if (kind == BillingConfig.monthly) return l.monthly;
      if (kind == BillingConfig.yearly ||
          kind == BillingConfig.discountYearly) {
        return l.yearly;
      }
      return l.lifetime;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(discount ? l.discountTitle : l.paywallTitle),
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: l.close,
          onPressed: () => _close(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Material(
            color: MissionColors.navy,
            shape: cutShape(cut: 24),
            clipBehavior: Clip.antiAlias,
            child: MissionMap(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(children: [
                  const ShieldBadge(size: 56),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StencilTag(
                            text: discount
                                ? l.discountTitle.toUpperCase()
                                : l.missionTag),
                        const SizedBox(height: 8),
                        const RankChevrons(count: 3, width: 42),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(discount ? l.discountSub : l.paywallSub,
              style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 20),
          if (billing.pro)
            Card(
              child: ListTile(
                leading: const Icon(Icons.verified_outlined),
                title: Text(l.proActive),
              ),
            )
          else if (plans.isEmpty)
            Card(
              child: ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(l.plansUnavailable),
              ),
            )
          else
            for (final kind in order)
              if (offerings!.byKind(kind) != null)
                _PlanCard(
                  plan: offerings.byKind(kind)!,
                  label: label(kind),
                  best: kind == BillingConfig.yearly ||
                      kind == BillingConfig.discountLifetime,
                  bestLabel: l.bestValue,
                  loading: billing.loading,
                ),
          if (billing.error != null) ...[
            const SizedBox(height: 12),
            Text(l.purchaseFailed,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: 16),
          TextButton(
            onPressed: billing.loading
                ? null
                : () async {
                    final ok =
                        await ref.read(billingProvider.notifier).restore();
                    if (ok && context.mounted) context.go('/');
                  },
            child: Text(l.restore),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () => launchUrl(Uri.parse(AppConfig.termsOfUseUrl),
                    mode: LaunchMode.externalApplication),
                child: Text(l.terms),
              ),
              TextButton(
                onPressed: () =>
                    launchUrl(Uri.parse(AppConfig.privacyPolicyUrl),
                        mode: LaunchMode.externalApplication),
                child: Text(l.privacy),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends ConsumerWidget {
  const _PlanCard({
    required this.plan,
    required this.label,
    required this.best,
    required this.bestLabel,
    required this.loading,
  });
  final StorePlan plan;
  final String label;
  final bool best;
  final String bestLabel;
  final bool loading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: MissionPlate(
        color: best ? MissionColors.navy : null,
        borderColor: best ? MissionColors.gold : null,
        padding: EdgeInsets.zero,
        onTap: loading
            ? null
            : () async {
                final ok =
                    await ref.read(billingProvider.notifier).buy(plan);
                if (ok && context.mounted) context.go('/');
              },
        child: ListTile(
        title: Row(children: [
          Text(label,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: best ? MissionColors.paper : null,
              )),
          if (best) ...[
            const SizedBox(width: 8),
            StencilTag(text: bestLabel.toUpperCase()),
          ],
        ]),
        trailing: Text(plan.priceString,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: best ? MissionColors.goldBright : null,
            )),
        ),
      ),
    );
  }
}
