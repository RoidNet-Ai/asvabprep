class S {
  S(this.code);
  final String code;
  String t(String k) => const {
    'app_name': 'ASVAB Prep',
    'next': 'Next',
    'restart': 'New quiz',
  }[k] ?? k;
}
