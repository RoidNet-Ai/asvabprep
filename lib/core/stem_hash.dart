/// A stable 32-bit hash of a string, and a shuffle seeded by it.
///
/// Both are used to make the answer's position a function of the question
/// itself: the same question always shows the same layout, and nothing about
/// where the question sits in the bank, or which slot it used last time, can be
/// read off the screen.
library;

/// 32-bit FNV-1a over [s], then a final avalanche.
///
/// The 32-bit multiplication is split into 16-bit halves so the result is the
/// same on the VM and on the web, where ints are doubles and a plain 32x24 bit
/// product would lose the low bits.
int stemHash(String s) {
  var h = 0x811c9dc5;
  for (final c in s.codeUnits) {
    h = (h ^ c) & 0xFFFFFFFF;
    final lo = (h & 0xFFFF) * 0x01000193;
    final hi = (((h >> 16) * 0x01000193) & 0xFFFF) << 16;
    h = (lo + hi) & 0xFFFFFFFF;
  }
  h ^= h >> 13;
  final lo = (h & 0xFFFF) * 0x5bd1e995;
  final hi = (((h >> 16) * 0x5bd1e995) & 0xFFFF) << 16;
  h = (lo + hi) & 0xFFFFFFFF;
  h ^= h >> 15;
  return h & 0xFFFFFFFF;
}

/// A deterministic shuffle of `0..n-1` seeded by [seed].
///
/// The numeric question generators use this to emit their four values in an
/// order that does not encode the answer. Seeding on the stem means a
/// regenerated question keeps its order, and a learner reopening a question
/// does not see the choices move.
List<int> seededOrder(String seed, int n) {
  final order = List<int>.generate(n, (i) => i);
  var state = stemHash(seed) | 1;
  for (var i = n - 1; i > 0; i--) {
    state ^= (state << 13) & 0xFFFFFFFF;
    state ^= state >> 17;
    state ^= (state << 5) & 0xFFFFFFFF;
    state &= 0xFFFFFFFF;
    final j = state % (i + 1);
    final t = order[i];
    order[i] = order[j];
    order[j] = t;
  }
  return order;
}
