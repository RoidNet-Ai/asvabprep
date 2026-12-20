import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:asvabprep/l10n/app_localizations.dart';

/// The store harness renders whatever supportedLocales says, and writes the
/// result into a folder named after the language it meant to render. When the
/// two drift apart nothing fails: the fallback locale is rendered and labelled
/// with a language it does not contain. This test makes that drift loud.
void main() {
  test('every language file is in supportedLocales, and every entry has one',
      () {
    final files = Directory('lib/l10n')
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last)
        .where((n) => n.startsWith('app_') && n.endsWith('.arb'))
        .map((n) => n.substring('app_'.length, n.length - '.arb'.length))
        .toSet();
    final declared = AppLocalizations.supportedLocales
        .map((l) => l.languageCode)
        .toSet();
    expect(declared, equals(files),
        reason: 'lib/l10n files and supportedLocales have drifted apart');
  });
}
