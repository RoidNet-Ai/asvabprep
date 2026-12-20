import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/billing/billing.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/mission_ui.dart';
import '../../core/widgets/roidnet_settings_section.dart';
import '../../l10n/app_localizations.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final locale = ref.watch(localeProvider);
    final billing = ref.watch(billingProvider);
    final pro = billing.pro;
    final paid = billing.paidVerified;
    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Material(
            color: MissionColors.navy,
            shape: cutShape(cut: 20),
            clipBehavior: Clip.antiAlias,
            child: MissionMap(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  const ShieldBadge(size: 44),
                  const SizedBox(width: 12),
                  StencilTag(text: l.missionTag),
                  const Spacer(),
                  const RankChevrons(count: 2, width: 36),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 14),
          ListTile(
            leading: const Icon(Icons.military_tech_outlined),
            title: Text(paid ? l.proOn : l.goPro),
            // The title already says the state; this line says what the
            // state means, rather than saying "Pro is active" a second time.
            subtitle: paid ? Text(l.proStateDetail) : null,
            trailing: const Icon(Icons.chevron_right),
            onTap: pro ? null : () => context.push('/paywall'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.language_outlined),
            title: Text(l.language),
          ),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'en', label: Text('English')),
              ButtonSegment(value: 'ar', label: Text('العربية')),
              ButtonSegment(value: 'es', label: Text('Español')),
            ],
            selected: {locale},
            onSelectionChanged: (s) =>
                ref.read(localeProvider.notifier).set(s.first),
          ),
          const SizedBox(height: 16),
          const RoidnetSettingsSection(),
        ],
      ),
    );
  }
}
