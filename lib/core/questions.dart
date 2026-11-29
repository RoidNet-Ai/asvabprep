/// Original ASVAB-style practice questions written for this app.
/// Domains: Arithmetic Reasoning, Word Knowledge, Paragraph
/// Comprehension, Mathematics Knowledge, General Science. The ASVAB
/// format is described publicly by the DoD
/// (https://www.officialasvab.com/); these questions are original.
class Q {
  const Q(this.domain, this.q, this.choices, this.answer, this.why);
  final String domain;
  final String q;
  final List<String> choices;
  final int answer;
  final String why;
}

const bank = <Q>[
  Q('Arithmetic', 'A recruit buys 3 packs of socks at \$4.50 each. Total cost?',
      ['\$12.50', '\$13.50', '\$14.50', '\$15.00'],
      1, '3 packs x \$4.50 each = \$13.50 total.'),
  Q('Arithmetic', 'A 240-mile trip takes 4 hours. Average speed?',
      ['50 mph', '60 mph', '70 mph', '80 mph'],
      1, 'Speed = distance / time: 240 miles / 4 hours = 60 mph.'),
  Q('Arithmetic', 'If 5 workers finish a job in 12 days, how long for 6 workers (same rate)?',
      ['8 days', '10 days', '14 days', '15 days'],
      1, 'Work = 5 x 12 = 60 worker-days; 60 / 6 = 10 days.'),
  Q('Arithmetic', 'A tank holds 80 liters. It is 3/8 full. How many liters?',
      ['24', '30', '32', '36'],
      1, '80 liters x 3/8 = 30 liters in the tank.'),
  Q('Word knowledge', 'CANDID most nearly means:',
      ['shy', 'frank', 'cruel', 'clever'],
      1, 'Candid = open and honest, frank.'),
  Q('Word knowledge', 'ABRUPT most nearly means:',
      ['gradual', 'sudden', 'gentle', 'late'],
      1, 'Abrupt = sudden and unexpected.'),
  Q('Word knowledge', 'FEASIBLE most nearly means:',
      ['impossible', 'possible to do', 'expensive', 'required'],
      1, 'Feasible = capable of being done.'),
  Q('Word knowledge', 'The opposite of SPARSE is:',
      ['thin', 'dense', 'light', 'quick'],
      1, 'Sparse means thinly scattered; its opposite is dense.'),
  Q('Paragraph', 'The passage states: "Desert plants store water in thick tissues and drop leaves to reduce loss." The main idea is:',
      ['Deserts are hot', 'Desert plants adapt to save water', 'Leaves fall in autumn', 'Water is heavy'],
      1, 'Both details describe water-saving adaptations.'),
  Q('Paragraph', '"Regular maintenance extends vehicle life and prevents costly repairs." The author\'s point is:',
      ['Cars are expensive', 'Preventive care saves money over time', 'Mechanics are dishonest', 'New cars need no care'],
      1, 'The sentence links maintenance to longer life and avoided costs.'),
  Q('Math', 'Solve for x: 3x + 7 = 22. What is x?',
      ['x = 3', 'x = 5', 'x = 7', 'x = 9'],
      1, 'Subtract 7: 3x = 15, then divide by 3: x = 5.'),
  Q('Math', 'What is 15% of 240?',
      ['24', '30', '36', '48'],
      2, 'Percent means per hundred: 240 x 0.15 = 36.'),
  Q('Math', 'The area of a triangle with base 10 and height 6:',
      ['60', '30', '16', '36'],
      1, 'Area = (base x height) / 2 = 30.'),
  Q('Math', 'Simplify 4^3 / 4: what is the value?',
      ['4', '12', '16', '64'],
      2, '4^3 = 64; 64 / 4 = 16.'),
  Q('Science', 'The human body\'s basic unit of life is the:',
      ['organ', 'cell', 'tissue', 'atom'],
      1, 'Cells are the basic structural and functional units.'),
  Q('Science', 'Which planet is closest to the Sun?',
      ['Venus', 'Earth', 'Mercury', 'Mars'],
      2, 'Mercury is the innermost planet.'),
  Q('Science', 'Water boils at sea level at:',
      ['90 C', '100 C', '110 C', '120 C'],
      1, '100 C (212 F) at standard atmospheric pressure.'),
  Q('Science', 'The force that pulls objects toward Earth is:',
      ['friction', 'magnetism', 'gravity', 'inertia'],
      2, 'Gravity attracts masses toward each other.'),
];
