// Guard (Muhammad, 2026-12-20): the Apple discount identifiers
// pro_yearly_discount / pro_lifetime_discount are burned V1-only
// CREATED records. Apple must use the clean offer identifiers;
// Google Play keeps its discount identifiers.
import 'dart:io';

import 'package:asvabprep/core/billing/billing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Apple discount ids are the clean offer ids', () {
    expect(BillingConfig.discountYearlyApple, 'pro_yearly_offer');
    expect(BillingConfig.discountLifetimeApple, 'pro_lifetime_offer');
    expect(BillingConfig.discountYearlyPlay, 'pro_yearly_discount');
    expect(BillingConfig.discountLifetimePlay, 'pro_lifetime_discount');
  });

  test('burned ids appear only as Play constants in lib', () {
    final lib = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    for (final f in lib) {
      for (final line in f.readAsLinesSync()) {
        if (line.contains('pro_yearly_discount') ||
            line.contains('pro_lifetime_discount')) {
          expect(line.contains('Play'), isTrue,
              reason:
                  '${f.path}: burned Apple id outside a Play constant: $line');
        }
      }
    }
  });

  test('discount kinds are the two platform discount plans', () {
    expect(BillingConfig.discountKinds.length, 2);
    expect(BillingConfig.kinds.first, BillingConfig.discountYearly);
    expect(BillingConfig.kinds[1], BillingConfig.discountLifetime);
  });
}
