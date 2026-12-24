import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in main with the loaded instance.
final prefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('override in main'),
);

/// UI language code: 'en', 'ar', or 'es'. Persisted.
class LocaleNotifier extends Notifier<String> {
  static const _key = 'locale';
  @override
  String build() => ref.watch(prefsProvider).getString(_key) ?? 'en';
  void set(String code) {
    ref.read(prefsProvider).setString(_key, code);
    state = code;
  }
}

final localeProvider =
    NotifierProvider<LocaleNotifier, String>(LocaleNotifier.new);

/// Whether onboarding finished. The paywall shows once right after it.
class OnboardingNotifier extends Notifier<bool> {
  static const _key = 'onboarding_done';
  @override
  bool build() => ref.watch(prefsProvider).getBool(_key) ?? false;
  void complete() {
    ref.read(prefsProvider).setBool(_key, true);
    state = true;
  }
}

final onboardingProvider =
    NotifierProvider<OnboardingNotifier, bool>(OnboardingNotifier.new);

/// Questions answered wrong and not yet fixed, for mistakes review.
///
/// Keyed by [questionSignature], not by bank index. The old key held indexes, and
/// an index stops meaning the same question the moment the bank is reordered,
/// inserted into or trimmed - which is a normal content change. The first build
/// after this shipped drops the old key: a learner loses their review list once,
/// and in exchange it never again shows a question they were not asked. Scores,
/// streak and answered counts live under other keys and are untouched.
class WrongNotifier extends Notifier<Set<String>> {
  static const _key = 'wrong_v2';
  static const _legacyKey = 'wrong';
  @override
  Set<String> build() {
    final prefs = ref.watch(prefsProvider);
    if (prefs.containsKey(_legacyKey)) prefs.remove(_legacyKey);
    return (prefs.getStringList(_key) ?? []).toSet();
  }

  void record(String signature, bool correct) {
    final next = {...state};
    correct ? next.remove(signature) : next.add(signature);
    state = next;
    ref.read(prefsProvider).setStringList(_key, next.toList());
  }
}

final wrongProvider =
    NotifierProvider<WrongNotifier, Set<String>>(WrongNotifier.new);

/// Extra questions unlocked per section by rewarded ads (+10 each).
class RewardedUnlocksNotifier extends Notifier<Map<String, int>> {
  static const _prefix = 'rewarded_';
  @override
  Map<String, int> build() {
    final prefs = ref.watch(prefsProvider);
    return {
      for (final k in prefs.getKeys())
        if (k.startsWith(_prefix))
          k.substring(_prefix.length): prefs.getInt(k) ?? 0,
    };
  }

  void add(String section, int count) {
    final next = {...state, section: (state[section] ?? 0) + count};
    state = next;
    ref.read(prefsProvider).setInt('$_prefix$section', next[section]!);
  }
}

final rewardedUnlocksProvider =
    NotifierProvider<RewardedUnlocksNotifier, Map<String, int>>(
        RewardedUnlocksNotifier.new);
