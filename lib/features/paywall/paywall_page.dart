import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/billing/billing.dart';
import '../../core/billing/store.dart';
import '../../core/config/app_config.dart';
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
    String label(String kind) => switch (kind) {
          BillingConfig.weekly => l.weekly,
          BillingConfig.monthly => l.monthly,
          BillingConfig.yearly || BillingConfig.discountYearly => l.yearly,
          _ => l.lifetime,
        };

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
          const Icon(Icons.star, color: Color(0xFFF2A900), size: 48),
          const SizedBox(height: 12),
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
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: best ? scheme.primaryContainer : null,
      child: ListTile(
        title: Row(children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          if (best) ...[
            const SizedBox(width: 8),
            Chip(label: Text(bestLabel)),
          ],
        ]),
        trailing: Text(plan.priceString,
            style: Theme.of(context).textTheme.titleLarge),
        onTap: loading
            ? null
            : () async {
                final ok =
                    await ref.read(billingProvider.notifier).buy(plan);
                if (ok && context.mounted) context.go('/');
              },
      ),
    );
  }
}
