# How this app's store captures are produced

**The gate first: `STORE_SHOTS=1`.** Every one of these sets was believed to need a device or a runner because the golden test is skipped unless `STORE_SHOTS=1` is set, and a skipped test reads in a CI log as "no tests" rather than "no device". It is a test gate, not a feature flag. Set it and the app's own pages render at phone size in about a minute, with no emulator and no store account.

Three things get called "a capture run", and only one of them needs a device.

1. **goldens written by a widget test** - the app's own pages rendered at phone
   size by `flutter test`, written straight into the repo with
   `matchesGoldenFile`. No emulator, no runner, no store account. Needs a Flutter
   SDK and about a minute.
2. **real captures from a running build** - an emulator or device, a capture
   define, and a CI job or a local run.
3. **no harness at all** - somebody drew the set by hand or from screenshots
   nobody kept, and it cannot be rebuilt.

The fleet spent a week treating every capture as type 2, mostly because ielts and
nclexrn gate their golden test behind `STORE_SHOTS=1` and it looks like a
feature flag rather than a test gate. It is a test gate: without it the test is
skipped, which reads in a CI log as "no tests" rather than "no device".

## This app

**Type:** real captures from a running build - the only one of the six

There is no `test/screenshot_test.dart`. The captures are `store/raw-captures-en-ar/phone` and `/tablet`, taken from an emulator run, and the panels are composed from them by the composer this lane added.

**Command:**

```
needs an emulator: no widget-test harness exists to write the frames
```

This is the one app where a capture run really does need a device or an emulator, and therefore the one app where the account-level Actions block actually bites.

**State, 2026-12-26:** The composer is `tools/frames_table.py` plus the compositor; the set is 15 panels.
