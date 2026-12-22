// The listing carries two numbers - how many questions the app has and how many
// are free to start - and both come from the bank. This test fails on the
// commit that changes the bank while the listing still says the old figure,
// instead of letting the store show a number that was true last month.
//
// It reads the bank the way the app does: `bank` from lib/core/questions.dart
// and FreeTier.freeCount for the free split, so the test cannot disagree with
// what a shopper actually gets.
import 'dart:io';

import 'package:asvabprep/core/monetization/free_tier.dart';
import 'package:asvabprep/core/questions.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every integer in a listing string, thousands separators removed, so "1,104"
/// and "1104" read the same and an Arabic string with Latin digits reads too.
List<int> _numbers(String text) {
  final out = <int>[];
  for (final m in RegExp(r'\d[\d.,]*\d|\d').allMatches(text)) {
    final v = int.tryParse(m.group(0)!.replaceAll(RegExp(r'[.,]'), ''));
    if (v != null) out.add(v);
  }
  return out;
}

void main() {
  final total = bank.length;
  final free =
      FreeTier.sections.fold<int>(0, (sum, s) => sum + FreeTier.freeCount(s));

  test('the bank is not empty', () {
    expect(total, greaterThan(0));
  });

  test('every locale states the bank count and the free count', () {
    final dirs = Directory('fastlane/metadata/android')
        .listSync()
        .whereType<Directory>()
        .map((d) => d.path.split(Platform.pathSeparator).last)
        .toList()
      ..sort();
    expect(dirs, isNotEmpty, reason: 'no listing locales found');

    for (final locale in dirs) {
      for (final file in ['short_description.txt', 'full_description.txt']) {
        final path = File('fastlane/metadata/android/$locale/$file');
        if (!path.existsSync()) continue;
        final numbers = _numbers(path.readAsStringSync());
        expect(numbers, contains(total),
            reason: '$locale $file does not state $total questions '
                '(found $numbers)');
        expect(numbers, contains(free),
            reason: '$locale $file does not state $free free '
                '(found $numbers)');
      }
    }
  });
}
