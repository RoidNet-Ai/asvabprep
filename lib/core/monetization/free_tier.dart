import 'dart:math';

import '../config/app_config.dart';
import '../questions.dart';

/// Free-tier rule (owner rule): 35% of every section is free, capped at
/// 100 open questions per section, whichever limit comes first. The free
/// set is the first questions of the section in bank order, so it is
/// deterministic. A rewarded ad unlocks 10 more in that section,
/// stackable up to the section size. Pro unlocks everything.
class FreeTier {
  FreeTier._();

  /// Section names in display order.
  static const List<String> sections = [
    'Arithmetic',
    'Math',
    'Word knowledge',
    'Paragraph',
    'Science',
    'Mechanical',
    'Electronics',
    'Auto',
    'Shop',
  ];

  /// Bank indexes of one section, in bank order.
  static List<int> indexesOf(String section) => [
        for (var i = 0; i < bank.length; i++)
          if (bank[i].domain == section) i,
      ];

  /// How many questions of [section] are free before rewarded unlocks.
  static int freeCount(String section) {
    final total = indexesOf(section).length;
    final byFraction = (total * AppConfig.freeFractionPerSection).floor();
    return min(byFraction, AppConfig.freeCapPerSection);
  }

  /// How many are open now: free + rewarded, capped at the section size.
  static int openCount(String section, int rewardedExtra, bool pro) {
    final total = indexesOf(section).length;
    if (pro) return total;
    return min(total, freeCount(section) + rewardedExtra);
  }

  /// True when bank index [index] is open for this user.
  static bool isOpen(int index, Map<String, int> rewarded, bool pro) {
    if (pro) return true;
    final section = bank[index].domain;
    final position = indexesOf(section).indexOf(index);
    return position < openCount(section, rewarded[section] ?? 0, false);
  }

  /// Open bank indexes of a section, in bank order.
  static List<int> openIndexes(
      String section, Map<String, int> rewarded, bool pro) {
    final all = indexesOf(section);
    return all.take(openCount(section, rewarded[section] ?? 0, pro)).toList();
  }

  /// Every open bank index across sections (mock exam pool).
  static List<int> openPool(Map<String, int> rewarded, bool pro) => [
        for (final s in sections) ...openIndexes(s, rewarded, pro),
      ];
}
