// Original ASVAB-style questions added 2026-12-17 to balance the sections
// that were thin (Paragraph had 6, Electronics and Auto had 13 each).
// Fact-table questions pick distractors from the same table, so every
// wrong choice is a real term with a different meaning, and the
// explanation restates the fact in plain words. Arithmetic and Math
// items are computed, so the key and the explanation always agree.
import 'numeric_question.dart';
import 'questions.dart';

/// Builds "what does X mean / what is X" questions from a fact table.
List<Q> _fromFacts(String domain, List<(String, String)> facts, String stem) {
  final out = <Q>[];
  for (var i = 0; i < facts.length; i++) {
    final (term, meaning) = facts[i];
    final w1 = facts[(i + 1) % facts.length];
    final w2 = facts[(i + 7) % facts.length];
    final w3 = facts[(i + 13) % facts.length];
    out.add(Q(
        domain,
        stem.replaceAll('{term}', term),
        [meaning, w1.$2, w2.$2, w3.$2],
        0,
        'Correct: $term — $meaning. The other choices describe '
        '${w1.$1.toLowerCase()}, ${w2.$1.toLowerCase()} and '
        '${w3.$1.toLowerCase()}, so they do not fit $term.'));
  }
  return out;
}

const _wordFacts = <(String, String)>[
  ('DILIGENT', 'hard-working and careful'),
  ('OBSCURE', 'hard to see or understand'),
  ('MELLOW', 'soft, smooth, and relaxed'),
  ('HASTY', 'done too quickly'),
  ('MODEST', 'not proud or showy'),
  ('RIGID', 'stiff and not bending'),
  ('FRAGILE', 'easily broken'),
  ('PLENTIFUL', 'existing in large amounts'),
  ('SCARCE', 'hard to find, in short supply'),
  ('TRANQUIL', 'calm and quiet'),
  ('FIERCE', 'very strong and violent'),
  ('GENEROUS', 'willing to give freely'),
  ('CAUTIOUS', 'careful to avoid danger'),
  ('BOLD', 'brave and confident'),
  ('TIMID', 'shy and easily frightened'),
  ('PRECISE', 'exact and accurate'),
  ('VAGUE', 'not clear or definite'),
  ('ANCIENT', 'very old'),
  ('MODERN', 'of the present time'),
  ('RAPID', 'very fast'),
  ('GRADUAL', 'slow and step by step'),
  ('FREQUENT', 'happening often'),
  ('RARE', 'not happening often'),
  ('ESSENTIAL', 'necessary, must have'),
  ('OPTIONAL', 'not required, your choice'),
  ('PERMANENT', 'lasting forever'),
  ('TEMPORARY', 'lasting a short time'),
  ('SIMPLE', 'easy to understand'),
  ('COMPLEX', 'made of many parts, hard'),
  ('ANXIOUS', 'worried and nervous'),
  ('CONFIDENT', 'sure of yourself'),
  ('POLITE', 'having good manners'),
  ('RUDE', 'having bad manners'),
  ('HONEST', 'truthful, does not lie'),
  ('DECEITFUL', 'dishonest, tricks others'),
];

const _scienceFacts = <(String, String)>[
  ('Photosynthesis', 'the process plants use to make food from sunlight'),
  ('Gravity', 'the force that pulls objects toward Earth'),
  ('Evaporation', 'liquid turning into vapor'),
  ('Condensation', 'vapor turning back into liquid'),
  ('An atom', 'the smallest unit of an element'),
  ('A molecule', 'two or more atoms joined together'),
  ('The mitochondria', 'the part of a cell that releases energy'),
  ('DNA', 'the material that carries inherited traits'),
  ('Friction', 'a force that slows moving objects that touch'),
  ('Velocity', 'speed in a given direction'),
  ('Acceleration', 'how fast velocity changes'),
  ('A conductor', 'a material that lets electricity pass easily'),
  ('An insulator', 'a material that blocks electricity or heat'),
  ('The boiling point of water at sea level', '100 degrees Celsius'),
  ('H2O', 'the chemical formula for water'),
  ('CO2', 'the chemical formula for carbon dioxide'),
  ('The largest planet', 'Jupiter'),
  ('The closest star to Earth', 'the Sun'),
  ('A herbivore', 'an animal that eats only plants'),
  ('A carnivore', 'an animal that eats other animals'),
  ('The powerhouse gas plants release', 'oxygen'),
  ('Acid rain', 'rain made harmful by pollution gases'),
  ('The water cycle', 'evaporation, condensation, then precipitation'),
  ('A solid', 'matter with a fixed shape and volume'),
  ('A gas', 'matter that expands to fill its container'),
  ('Magnetism', 'a force that attracts iron and some metals'),
  ('An orbit', 'the curved path of an object around another'),
  ('The seasons', 'caused by the tilt of Earth on its axis'),
  ('Bacteria', 'single-celled living things, some helpful, some harmful'),
  ('A vaccine', 'a substance that trains the body to fight a disease'),
];

const _mechanicalFacts = <(String, String)>[
  ('A lever', 'a bar that turns on a pivot to lift loads'),
  ('A fulcrum', 'the pivot point of a lever'),
  ('A pulley', 'a wheel with a rope that changes pull direction'),
  ('An inclined plane', 'a sloped surface that eases lifting'),
  ('Torque', 'a twisting force'),
  ('Horsepower', 'a unit for measuring power'),
  ('A gear ratio', 'how many turns one gear makes for another'),
  ('Hydraulics', 'using liquid pressure to move parts'),
  ('Pneumatics', 'using air pressure to move parts'),
  ('A spring scale', 'a tool that measures force by stretch'),
  ('Mechanical advantage', 'how much a machine multiplies force'),
  ('A wedge', 'a tool with a sloped edge that splits material'),
  ('A screw', 'an inclined plane wrapped around a cylinder'),
  ('Center of gravity', 'the point where weight balances'),
  ('Momentum', 'mass times velocity'),
  ('Work, in physics', 'force times distance'),
  ('A bearing', 'a part that reduces friction on a shaft'),
  ('Lubricant', 'a substance that reduces friction'),
  ('A cam', 'a shaped wheel that turns rotation into push'),
  ('Tension', 'a pulling force'),
  ('Compression', 'a squeezing force'),
  ('A valve', 'a device that controls flow of fluid or gas'),
  ('RPM', 'revolutions per minute'),
  ('A flywheel', 'a heavy wheel that stores turning energy'),
  ('Centrifugal effect', 'the outward push felt when spinning'),
  ('A ratchet', 'a device that allows motion in one direction only'),
];

const _electronicsFacts = <(String, String)>[
  ('Voltage', 'the electrical pressure that pushes current'),
  ('Current', 'the flow of electric charge, measured in amperes'),
  ('Resistance', 'opposition to current flow, measured in ohms'),
  ('A resistor', 'a part that limits current flow'),
  ('A capacitor', 'a part that stores electric charge'),
  ('A diode', 'a part that lets current flow one way only'),
  ('A transistor', 'a part that switches or amplifies signals'),
  ('AC', 'alternating current, which reverses direction'),
  ('DC', 'direct current, which flows one way'),
  ('A circuit breaker', 'a switch that opens when current is too high'),
  ('A fuse', 'a part that melts to stop excess current'),
  ('Ohm\'s law', 'voltage equals current times resistance'),
  ('A transformer', 'a device that raises or lowers AC voltage'),
  ('Ground, in a circuit', 'a safe path for current to Earth'),
  ('A short circuit', 'an unintended low-resistance path for current'),
  ('Watts', 'the unit of electrical power'),
  ('A battery cell', 'a unit that converts chemical energy to electricity'),
  ('An LED', 'a diode that gives off light'),
  ('Frequency', 'how many cycles happen each second, in hertz'),
  ('An antenna', 'a part that sends or receives radio waves'),
  ('A relay', 'an electrically operated switch'),
  ('Insulation on a wire', 'a coating that prevents unwanted contact'),
  ('A series circuit', 'parts connected in one single path'),
  ('A parallel circuit', 'parts connected in separate branches'),
  ('A multimeter', 'a tool that measures voltage, current, and resistance'),
  ('Solder', 'a metal that melts to join electrical parts'),
];

const _autoFacts = <(String, String)>[
  ('The alternator', 'the part that charges the battery while driving'),
  ('The radiator', 'the part that cools engine coolant with air'),
  ('A spark plug', 'the part that ignites the fuel-air mix'),
  ('The transmission', 'the part that changes gear ratios to the wheels'),
  ('Engine oil', 'the fluid that lubricates moving engine parts'),
  ('The brake pads', 'the parts that press on rotors to slow the car'),
  ('A thermostat in a car', 'a valve that controls coolant flow by temperature'),
  ('The catalytic converter', 'a part that cleans exhaust gases'),
  ('Tire tread', 'the grooved rubber that grips the road'),
  ('The starter motor', 'the motor that cranks the engine to start it'),
  ('Antifreeze', 'coolant additive that prevents freezing and boiling'),
  ('The fuel injector', 'a part that sprays fuel into the engine'),
  ('A timing belt', 'a belt that keeps valves and pistons in sync'),
  ('The clutch', 'the part that connects or disconnects engine power'),
  ('Brake fluid', 'the hydraulic fluid that carries pedal force'),
  ('The muffler', 'the part that reduces exhaust noise'),
  ('A shock absorber', 'a part that dampens suspension bounce'),
  ('The differential', 'gears that let wheels turn at different speeds'),
  ('Octane rating', 'a measure of fuel resistance to knocking'),
  ('The air filter', 'a filter that cleans air entering the engine'),
  ('A lug nut', 'a nut that holds a wheel to the hub'),
  ('The water pump', 'the pump that circulates coolant'),
  ('Power steering fluid', 'fluid that helps turn the steering wheel'),
  ('The odometer', 'the gauge that shows total miles driven'),
  ('A jump start', 'using another battery to start a dead car'),
  ('The parking brake', 'a brake that holds a stopped car in place'),
];

/// Short original passages with a main-idea question each.
const _paragraphs = <(String, String, List<String>)>[
  ('Sleep helps the brain store what you learned during the day. Students who sleep well after studying remember more on tests.',
   'Sleep improves memory after studying.',
   ['Tests are always in the morning.', 'Studying is not needed if you sleep.', 'The brain stops working at night.']),
  ('A budget lists money coming in and money going out. Seeing both sides helps a family avoid spending more than it earns.',
   'A budget helps control spending.',
   ['Families should never spend money.', 'Income is always larger than expenses.', 'Budgets are only for businesses.']),
  ('Regular exercise strengthens the heart and muscles. It also lowers stress and helps people sleep better at night.',
   'Exercise is good for body and mind.',
   ['Exercise is only for athletes.', 'Stress comes only from work.', 'Muscles grow without effort.']),
  ('Maps use symbols to stand for roads, rivers, and towns. A legend explains what each symbol means.',
   'Map symbols need a legend to be understood.',
   ['Rivers are always blue on maps.', 'Towns are larger than roads.', 'Legends tell stories about places.']),
  ('Plants need light, water, and air to grow. Without any one of these, most plants will die.',
   'Plants need several things to live.',
   ['Plants grow best in the dark.', 'Air is not needed by plants.', 'Water alone is enough for plants.']),
  ('Wearing a seat belt keeps a driver in place during a crash. This greatly lowers the chance of serious injury.',
   'Seat belts make crashes less deadly.',
   ['Crashes cannot be survived.', 'Drivers should sit loosely.', 'Injuries happen only at high speed.']),
  ('The library lends books for three weeks. Readers can renew online if no one else is waiting for the book.',
   'Library books can be renewed under a condition.',
   ['Books must be read in the library.', 'Renewing is never allowed.', 'Three weeks is too short to read.']),
  ('Ice melts faster in warm water than in cold air. Heat moves into the ice and breaks its solid form.',
   'Heat causes ice to melt.',
   ['Cold air melts ice fastest.', 'Ice is a gas when warm.', 'Water cannot hold heat.']),
  ('Teamwork divides a big job into smaller parts. Each person does one part, and the whole job finishes sooner.',
   'Teamwork makes big jobs easier.',
   ['One person should do every job.', 'Small parts are not important.', 'Jobs finish sooner alone.']),
  ('Saving a little money each week adds up over a year. Small regular deposits can grow into a useful sum.',
   'Regular small savings grow over time.',
   ['Only large deposits matter.', 'A year is too short to save.', 'Money grows without deposits.']),
  ('Volcanoes form where hot rock from deep in Earth rises. When it reaches the surface, it can erupt as lava.',
   'Volcanoes come from hot rock below the surface.',
   ['Lava comes from the ocean.', 'Earth is cold inside.', 'Eruptions happen every day.']),
  ('Reading labels helps shoppers compare foods. The label lists calories, salt, and sugar in each serving.',
   'Food labels help people choose.',
   ['All foods have the same calories.', 'Salt is not listed on labels.', 'Servings are always large.']),
  ('A compass needle points north because Earth acts like a magnet. Travelers used compasses long before satellites.',
   'Compasses work because of Earth magnetism.',
   ['Satellites invented the compass.', 'Needles point south.', 'Travelers never got lost.']),
  ('Practice tests show which topics need more study. Reviewing mistakes after each test fixes weak spots.',
   'Practice tests guide further study.',
   ['Mistakes should be ignored.', 'One test is always enough.', 'Weak spots fix themselves.']),
  ('Clean water prevents many diseases. Boiling water kills germs when safe water is not available.',
   'Clean water protects health.',
   ['Germs grow in boiling water.', 'Disease comes only from food.', 'Water is never unsafe.']),
  ('The Moon reflects sunlight; it makes no light of its own. Its phases change as it orbits Earth.',
   'Moonlight is reflected sunlight.',
   ['The Moon is a small star.', 'Phases are caused by clouds.', 'Earth orbits the Moon.']),
  ('Good posture keeps the back straight and shoulders relaxed. Sitting hunched for hours can cause pain.',
   'Good posture prevents back pain.',
   ['Pain comes from standing only.', 'Shoulders should be tense.', 'Posture does not matter.']),
  ('Recycling aluminum cans saves energy. Making new cans from old ones uses far less power than mining ore.',
   'Recycling cans saves energy.',
   ['Mining uses no energy.', 'Cans cannot be recycled.', 'Energy is unlimited.']),
  ('A resume should list skills and work history clearly. Employers scan it quickly, so short lines work best.',
   'A clear, short resume helps job seekers.',
   ['Employers read every word slowly.', 'Skills do not belong on resumes.', 'Long resumes always win.']),
  ('Tides rise and fall mainly because of the Moon gravity. Coastal towns plan fishing and shipping around them.',
   'The Moon causes tides.',
   ['Tides come from wind only.', 'Coastal towns ignore tides.', 'Gravity does not affect water.']),
  ('Learning a second language takes daily practice. Short sessions every day beat one long session each month.',
   'Daily practice is best for language learning.',
   ['Languages are learned in a day.', 'Monthly study is enough.', 'Practice does not help.']),
  ('Fire needs fuel, heat, and oxygen. Removing any one of these three stops the fire.',
   'Fire stops when one need is removed.',
   ['Fire burns without oxygen.', 'Heat alone makes fire.', 'Fuel is not needed.']),
  ('The heart pumps blood through the whole body. Valves inside it keep the blood moving one way.',
   'The heart circulates blood one way.',
   ['Blood moves without a pump.', 'Valves block all blood.', 'The heart is in the stomach.']),
  ('Weather forecasts use satellite pictures and ground sensors. Together they predict rain, wind, and temperature.',
   'Forecasts combine several data sources.',
   ['Satellites control the weather.', 'Sensors predict earthquakes.', 'Rain cannot be predicted.']),
];

List<Q> _paragraphQuestions() => [
      for (final (passage, main, wrong) in _paragraphs)
        Q('Paragraph',
            'Read: "$passage" The main idea is:',
            [main, ...wrong], 0, 'The passage mainly says: $main The other choices go beyond or against what the passage states.'),
    ];

/// Computed arithmetic word problems with exact keys.
/// Formats a value the way numQ does, so an explanation names what is on screen.
String _fmt(num v, String unit, bool money) {
  final s = v == v.roundToDouble() ? '${v.toInt()}' : '$v';
  return money ? '\$$s' : '$s$unit';
}

/// Why one drawn wrong value is wrong, in terms of the answer and the step.
String _wrongLabel(num v, num answer, num step, String unit,
    {bool money = false}) {
  final f = _fmt(v, unit, money);
  if (v == answer + step) return '$f is one step over the answer';
  if (v == answer - step) return '$f is one step short of the answer';
  if (v == answer + 2 * step) return '$f is two steps over the answer';
  if (v == answer - 2 * step) return '$f is two steps short of the answer';
  if (v == answer + 3 * step) return '$f is three steps over the answer';
  if (v == answer - 3 * step) return '$f is three steps short of the answer';
  if (v == answer * 2) return '$f doubles the answer';
  if (v == answer / 2) return '$f halves the answer';
  if (v == answer / 4) return '$f is a quarter of the answer';
  if (v == answer * 0.75) return '$f is three quarters of the answer';
  if (v == answer + 10) return '$f is ten over';
  if (v == answer - 10) return '$f is ten short';
  if (v == answer + 1) return '$f is one over';
  if (v == answer - 1) return '$f is one short';
  return '$f is not what the operation gives';
}

String _names(List<num> wrong, num answer, num step, String unit,
        {bool money = false}) =>
    wrong.map((v) => _wrongLabel(v, answer, step, unit, money: money)).join(', ');

List<Q> _computedArithmetic() {
  final out = <Q>[];
  for (var i = 0; i < 10; i++) {
    final price = 6 + i * 3;
    final count = 4 + i;
    final total = price * count;
    out.add(labelledQ(
      'Arithmetic',
      'A unit buys $count radios at \$$price each. What is the total cost?',
      total,
      [
        (total + price, '\$${total + price} is one radio more.'),
        (total - price, '\$${total - price} is one radio fewer.'),
        (total * 2, '\$${total * 2} doubles the total.'),
        (price, '\$$price is one radio, not all $count.'),
        (count + price,
            '\$${count + price} adds the count to the price instead of multiplying.'),
        (total ~/ 2, '\$${total ~/ 2} is half the total.'),
      ],
      '',
      money: true,
      lead: '$count radios x \$$price each = \$$total.',
    ));
    final miles = 120 + i * 40;
    final hours = 2 + (i % 4);
    final speed = miles ~/ hours;
    if (miles % hours == 0) {
      out.add(labelledQ(
        'Arithmetic',
        'A truck drives $miles miles in $hours hours. What is its average speed?',
        speed,
        [
          (speed + 5, '${speed + 5} mph is five over.'),
          (speed - 5, '${speed - 5} mph is five short.'),
          (speed * 2, '${speed * 2} mph doubles the answer.'),
          (miles - hours, '${miles - hours} subtracts the hours from the distance.'),
          (miles * hours, '${miles * hours} multiplies the distance by the hours.'),
          (speed ~/ 2, '${speed ~/ 2} mph is half the answer.'),
        ],
        ' mph',
        lead: 'Speed = distance / time = $miles / $hours = $speed mph.',
      ));
    }
    final pct = 10 + i * 5;
    final base = 200;
    final part = base * pct ~/ 100;
    out.add(labelledQ(
      'Arithmetic',
      'What is $pct% of $base?',
      part,
      [
        (part + 10, '${part + 10} is ten over.'),
        (part - 10, '${part - 10} is ten short.'),
        (part * 2, '${part * 2} doubles the part.'),
        (base, '$base is the whole amount, not the percentage.'),
        (pct, '$pct is the rate, not the amount.'),
        (part ~/ 2, '${part ~/ 2} is half the part.'),
        (part - 5, '${part - 5} is five short.'),
      ],
      '',
      lead: '$pct% of $base = $base x ${pct / 100} = $part.',
    ));
  }
  return out;
}

/// Computed math-knowledge items with exact keys.
List<Q> _computedMath() {
  final out = <Q>[];
  for (var i = 0; i < 10; i++) {
    final x = 3 + i;
    final a = 2 + (i % 5);
    final b = 5 + i;
    final c = a * x + b;
    out.add(labelledQ(
      'Math',
      'Solve for x: ${a}x + $b = $c. What is x?',
      x,
      [
        (x + 1, 'x = ${x + 1} gives ${a * (x + 1) + b}, not $c.'),
        (x - 1, 'x = ${x - 1} gives ${a * (x - 1) + b}, not $c.'),
        (x + 2, 'x = ${x + 2} gives ${a * (x + 2) + b}, not $c.'),
        (x * 2, 'x = ${x * 2} gives ${a * (x * 2) + b}, not $c.'),
        (c - b, 'x = ${c - b} stops before dividing by $a.'),
        (x - 2, 'x = ${x - 2} gives ${a * (x - 2) + b}, not $c.'),
        (x ~/ 2, 'x = ${x ~/ 2} gives ${a * (x ~/ 2) + b}, not $c.'),
      ],
      '',
      lead: 'Subtract $b: ${a}x = ${c - b}, then divide by $a: x = $x.',
      format: (v) => 'x = ${v == v.roundToDouble() ? v.toInt() : v}',
    ));
    final side = 5 + i;
    out.add(labelledQ(
      'Math',
      'What is the area of a square with side $side?',
      side * side,
      [
        (side * 4, '${side * 4} is the perimeter, not the area.'),
        (side * 2, '${side * 2} is twice the side.'),
        (side * side + side, '${side * side + side} is the area plus one side.'),
        (side * side - side, '${side * side - side} is the area minus one side.'),
        (side + side, '${side + side} adds two sides instead of multiplying them.'),
        (side * side - side * 2, '${side * side - side * 2} is the area minus two sides.'),
      ],
      '',
      lead: 'Area of a square = side x side = $side x $side = ${side * side}.',
    ));
    final n = 6 + i * 2;
    out.add(labelledQ(
      'Math',
      'What is the square root of ${n * n}?',
      n,
      [
        (n + 2, '${n + 2} squares to ${(n + 2) * (n + 2)}, not ${n * n}.'),
        (n - 2, '${n - 2} squares to ${(n - 2) * (n - 2)}, not ${n * n}.'),
        (n + 1, '${n + 1} squares to ${(n + 1) * (n + 1)}, not ${n * n}.'),
        (n * 2, '${n * 2} squares to ${n * n * 4}, not ${n * n}.'),
        (n * n, '${n * n} is the square itself, not its root.'),
        (n - 1, '${n - 1} squares to ${(n - 1) * (n - 1)}, not ${n * n}.'),
        (n ~/ 2, '${n ~/ 2} squares to ${(n ~/ 2) * (n ~/ 2)}, not ${n * n}.'),
      ],
      '',
      lead: '$n x $n = ${n * n}, so the square root is $n.',
    ));
  }
  return out;
}

/// Every added question, grouped by section like the main bank.
final List<Q> extraBank = [
  ..._fromFacts('Word knowledge', _wordFacts, '{term} most nearly means:'),
  ..._fromFacts('Science', _scienceFacts, 'Which best describes {term}?'),
  ..._fromFacts('Mechanical', _mechanicalFacts, 'Which best describes {term}?'),
  ..._fromFacts('Electronics', _electronicsFacts, 'Which best describes {term}?'),
  ..._fromFacts('Auto', _autoFacts, 'Which best describes {term}?'),
  ..._paragraphQuestions(),
  ..._computedArithmetic(),
  ..._computedMath(),
];
