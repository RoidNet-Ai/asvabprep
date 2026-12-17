import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/billing/billing.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/roidnet_settings_section.dart';
import '../../l10n/app_localizations.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final locale = ref.watch(localeProvider);
    final pro = ref.watch(billingProvider).pro;
    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.workspace_premium_outlined),
            title: Text(pro ? l.proOn : l.goPro),
            subtitle: pro ? Text(l.proActive) : null,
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
