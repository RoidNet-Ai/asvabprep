// Original ASVAB-style questions added 2026-12-17 (owner order: more
// questions, higher quality, better than competitors). Design rules:
// - Fact questions use distractors from the same table, and the
//   explanation names what each wrong choice actually describes, so
//   every option is explained, not only the key.
// - Arithmetic, Math, Electronics and Mechanical numeric items are
//   computed from the same numbers that build the stem, the key and
//   the worked explanation, so a wrong key is impossible by
//   construction (the top competitor complaint is wrong answer keys).
// - Paragraph items mix main idea, detail, inference and purpose.
// - Shop Information is a new ninth section; Assembling Objects needs
//   figure items and stays excluded, stated honestly in the listing.
import 'numeric_question.dart';
import 'questions.dart';
import 'stem_hash.dart';

/// Builds fact questions; the explanation covers every choice.
List<Q> _facts(String domain, List<(String, String)> facts, String stem) {
  final out = <Q>[];
  final n = facts.length;
  for (var i = 0; i < n; i++) {
    final (term, meaning) = facts[i];
    final w1 = facts[(i + 3) % n];
    final w2 = facts[(i + 11) % n];
    final w3 = facts[(i + 23) % n];
    out.add(Q(
      domain,
      stem.replaceAll('{term}', term),
      [meaning, w1.$2, w2.$2, w3.$2],
      0,
      'Correct: $term — $meaning. The other choices describe '
      '${w1.$1.toLowerCase()}, ${w2.$1.toLowerCase()} and '
      '${w3.$1.toLowerCase()}, so they do not fit $term.',
    ));
  }
  return out;
}

/// Word Knowledge in context: the word inside a plain sentence.
List<Q> _wordContext() {
  const items = <(String, String, String, List<String>)>[
    ('The sergeant gave a TERSE order and the squad moved at once.', 'TERSE',
        'short and direct', ['loud and angry', 'long and detailed', 'soft and kind']),
    ('After weeks of training, her running time began to WANE.', 'WANE',
        'grow smaller or weaker', ['grow faster', 'stay the same', 'be measured']),
    ('The map was AMBIGUOUS, so two drivers took different roads.',
        'AMBIGUOUS', 'open to more than one meaning',
        ['drawn in color', 'very old', 'easy to fold']),
    ('He was RELUCTANT to sign before reading every page.', 'RELUCTANT',
        'unwilling or hesitant', ['eager and ready', 'forced by law', 'unable to read']),
    ('The bridge was STURDY enough for heavy trucks.', 'STURDY',
        'strong and solid', ['new and shiny', 'long and narrow', 'built of wood']),
    ('She gave a CANDID answer about her weak subjects.', 'CANDID',
        'honest and direct', ['rude and loud', 'short and unclear', 'written by hand']),
    ('The instructions were EXPLICIT, leaving no room for doubt.',
        'EXPLICIT', 'clearly stated', ['hard to find', 'very long', 'secret']),
    ('A VIGILANT guard noticed the open gate at once.', 'VIGILANT',
        'watchful and alert', ['tired and slow', 'new to the job', 'armed and tall']),
    ('The two plans were IDENTICAL in every detail.', 'IDENTICAL',
        'exactly the same', ['almost ready', 'both approved', 'easy to follow']),
    ('His argument was PLAUSIBLE, so the team tested it.', 'PLAUSIBLE',
        'seeming reasonable', ['proven false', 'very loud', 'hard to hear']),
    ('The old engine was OBSOLETE and parts were gone.', 'OBSOLETE',
        'out of date, no longer used', ['very powerful', 'recently repaired', 'made of steel']),
    ('She kept a METICULOUS log of every repair.', 'METICULOUS',
        'very careful about details', ['secret and locked', 'short and rough', 'written in pencil']),
    ('The road was TREACHEROUS after the ice storm.', 'TREACHEROUS',
        'dangerous and risky', ['closed to trucks', 'freshly paved', 'full of traffic']),
    ('He spoke in a MONOTONE that put listeners to sleep.', 'MONOTONE',
        'one flat tone with no change', ['very loud voice', 'foreign accent', 'fast whisper']),
    ('The supply room had AMPLE space for all the crates.', 'AMPLE',
        'plenty, more than enough', ['barely enough', 'no extra', 'locked and dark']),
    ('Her NOVEL idea solved a problem no one else could.', 'NOVEL',
        'new and original', ['written as a book', 'very simple', 'copied from others']),
    ('The deadline is IMMINENT, so finish the report today.', 'IMMINENT',
        'about to happen soon', ['already missed', 'not important', 'set by law']),
    ('He remained COMPOSED during the emergency drill.', 'COMPOSED',
        'calm and in control', ['silent and still', 'busy and rushed', 'angry but quiet']),
  ];
  return [
    for (final (sentence, word, meaning, wrong) in items)
      Q(
        'Word knowledge',
        '"$sentence" In this sentence, $word most nearly means:',
        [meaning, ...wrong],
        0,
        'In context, $word means: $meaning. The sentence shows it: '
        '"$sentence" The other choices do not fit that meaning.',
      ),
  ];
}

const _wordFacts2 = <(String, String)>[
  ('ABOLISH', 'to end or do away with'),
  ('ABSURD', 'ridiculous, making no sense'),
  ('ACCUMULATE', 'to gather or pile up'),
  ('ADEPT', 'skilled, very good at something'),
  ('ADJACENT', 'next to, adjoining'),
  ('ALERT', 'watchful and ready'),
  ('ALLEVIATE', 'to make less severe'),
  ('ANONYMOUS', 'without a known name'),
  ('APPREHENSIVE', 'worried about what may happen'),
  ('ARROGANT', 'thinking too highly of oneself'),
  ('ASCEND', 'to go up, to climb'),
  ('ASSESS', 'to judge or estimate value'),
  ('ASTONISH', 'to surprise greatly'),
  ('AUTHENTIC', 'real, genuine'),
  ('AVOID', 'to keep away from'),
  ('BARREN', 'empty, producing nothing'),
  ('BIASED', 'favoring one side unfairly'),
  ('BRIEF', 'short in time or length'),
  ('CAPABLE', 'able to do something'),
  ('CEASE', 'to stop'),
  ('COHERENT', 'clear and logically connected'),
  ('COMPEL', 'to force someone to act'),
  ('CONCEAL', 'to hide'),
  ('ELUSIVE', 'hard to catch or pin down'),
  ('CONFLICT', 'a serious disagreement or fight'),
  ('CONSENT', 'permission or agreement'),
  ('CONTEMPLATE', 'to think about deeply'),
  ('CONTRADICT', 'to say the opposite'),
  ('CONVINCE', 'to persuade someone to believe'),
  ('COURAGEOUS', 'brave'),
  ('CREDIBLE', 'believable, trustworthy'),
  ('DECLINE', 'to refuse, or to go down'),
  ('DEDICATE', 'to give time or effort to a purpose'),
  ('DELIBERATE', 'done on purpose, or to think carefully'),
  ('DEMAND', 'to ask for firmly'),
  ('DEMONSTRATE', 'to show clearly'),
  ('DENSE', 'thick, closely packed'),
  ('DEPRIVE', 'to take away from'),
  ('DESCEND', 'to go down'),
  ('DESPISE', 'to hate strongly, look down on'),
  ('DETECT', 'to notice or discover'),
  ('DETER', 'to discourage or prevent'),
  ('DEVASTATE', 'to destroy or ruin completely'),
  ('DIVERSE', 'varied, of many kinds'),
  ('DOMINANT', 'most powerful or controlling'),
  ('DREAD', 'great fear of what is coming'),
  ('EFFICIENT', 'working well without waste'),
  ('ELABORATE', 'detailed and complicated'),
];

const _scienceFacts2 = <(String, String)>[
  ('The nucleus of a cell', 'the part that controls the cell and holds DNA'),
  ('Chlorophyll', 'the green pigment plants use to catch sunlight'),
  ('A gene', 'a section of DNA that carries one trait'),
  ('The cell membrane', 'the thin layer that controls what enters a cell'),
  ('Cytoplasm', 'the jelly-like material inside a cell'),
  ('A predator', 'an animal that hunts other animals for food'),
  ('Prey', 'an animal hunted by another for food'),
  ('An ecosystem', 'living things and their environment together'),
  ('A habitat', 'the natural home of a plant or animal'),
  ('Extinction', 'when a species dies out completely'),
  ('A fossil', 'preserved remains or traces of ancient life'),
  ('The food chain', 'who eats whom in nature, in order'),
  ('An omnivore', 'an animal that eats plants and meat'),
  ('The ozone layer', 'the part of the atmosphere that blocks ultraviolet light'),
  ('The atmosphere', 'the layer of gases around Earth'),
  ('Carbon dioxide', 'the gas plants absorb and animals breathe out'),
  ('Oxygen', 'the gas animals need to breathe'),
  ('Nitrogen', 'the most common gas in Earth air'),
  ('An acid', 'a substance with a pH below 7'),
  ('A base', 'a substance with a pH above 7'),
  ('pH 7', 'neutral, neither acid nor base'),
  ('A neutron', 'a neutral particle in an atom nucleus'),
  ('A proton', 'a positive particle in an atom nucleus'),
  ('An electron', 'a negative particle moving around the nucleus'),
  ('The periodic table', 'the chart that organizes all chemical elements'),
  ('Iron, symbol Fe', 'a common metal that rusts and is magnetic'),
  ('Sodium, symbol Na', 'a soft metal found in table salt'),
  ('A chemical reaction', 'a change that forms new substances'),
  ('Melting', 'a solid turning into a liquid'),
  ('Freezing', 'a liquid turning into a solid'),
  ('Density', 'mass divided by volume'),
  ('Mass', 'the amount of matter in an object'),
  ('Weight', 'the pull of gravity on mass'),
  ('Inertia', 'the tendency of objects to resist change in motion'),
  ('A simple machine', 'a basic tool that changes force or direction'),
  ('Kinetic energy', 'the energy of a moving object'),
  ('Potential energy', 'stored energy, ready to be used'),
  ('A wave', 'a disturbance that carries energy'),
  ('Frequency of a wave', 'how many waves pass each second'),
  ('The speed of light', 'about 300,000 kilometers per second'),
  ('A convex lens', 'a lens thicker in the middle that focuses light'),
  ('Reflection', 'light bouncing off a surface'),
  ('Refraction', 'light bending as it passes into a new material'),
  ('An electric circuit', 'a closed path that current can flow through'),
  ('The Moon phases', 'the changing lit shapes of the Moon we see'),
  ('A solar eclipse', 'the Moon passing between Earth and the Sun'),
  ('A lunar eclipse', 'Earth passing between the Sun and the Moon'),
  ('The equator', 'the imaginary line around Earth middle'),
  ('A hemisphere', 'half of Earth, north or south'),
  ('Latitude', 'distance north or south of the equator'),
  ('Longitude', 'distance east or west of the prime meridian'),
  ('The water table', 'the level below which ground is soaked with water'),
  ('Erosion', 'wearing away of land by water, wind or ice'),
  ('A glacier', 'a huge slow-moving mass of ice'),
  ('Magma', 'hot melted rock under Earth surface'),
  ('Lava', 'melted rock that reaches the surface'),
  ('An earthquake fault', 'a crack in rock where movement happens'),
  ('The Richter scale', 'a scale that measures earthquake strength'),
  ('A hurricane', 'a huge rotating storm over warm ocean water'),
  ('Humidity', 'the amount of water vapor in the air'),
  ('The boiling point of water in Fahrenheit', '212 degrees at sea level'),
  ('The freezing point of water', '0 degrees Celsius, 32 Fahrenheit'),
  ('A mammal', 'a warm-blooded animal that feeds milk to its young'),
  ('An amphibian', 'an animal that lives in water and on land, like a frog'),
  ('A reptile', 'a cold-blooded animal with scales, like a snake'),
  ('The circulatory system', 'the heart and blood vessels that move blood'),
];

const _mechanicalFacts2 = <(String, String)>[
  ('A class 1 lever', 'a lever with the fulcrum between effort and load'),
  ('A wheelbarrow', 'a class 2 lever with the load between fulcrum and effort'),
  ('Tweezers', 'a class 3 lever with effort between fulcrum and load'),
  ('A block and tackle', 'pulleys combined to lift heavy loads with less force'),
  ('A movable pulley', 'a pulley that moves with the load and halves the force'),
  ('Gear teeth meshing', 'teeth fitting together so one gear drives another'),
  ('An idler gear', 'a gear between two others that reverses direction back'),
  ('A belt drive', 'a belt linking two pulleys to pass turning motion'),
  ('A chain drive', 'a chain linking sprockets, used on bicycles'),
  ('A shaft', 'a rotating rod that carries turning power'),
  ('A coupling', 'a part that joins two shafts together'),
  ('A clutch in a machine', 'a device that connects or disconnects rotating shafts'),
  ('A brake shoe', 'a part pressed against a drum to slow rotation'),
  ('Pressure', 'force spread over an area'),
  ('A hydraulic jack', 'a jack that lifts loads using liquid pressure'),
  ('Pascal principle', 'pressure in a fluid spreads equally in all directions'),
  ('Buoyancy', 'the upward force a fluid puts on an object'),
  ('Displacement of water', 'water pushed aside by an object placed in it'),
  ('A siphon', 'a tube that moves liquid over a high point by gravity'),
  ('Surface tension', 'the skin-like pull on a liquid surface'),
  ('Viscosity', 'how thick and slow-flowing a liquid is'),
  ('A thermometer', 'a tool that measures temperature'),
  ('Thermal expansion', 'materials growing larger when heated'),
  ('A bimetallic strip', 'two metals joined that bend when heated'),
  ('Convection', 'heat carried by moving liquid or gas'),
  ('Radiation of heat', 'heat traveling as waves, like from the Sun'),
  ('An insulator for heat', 'material that slows heat flow, like foam'),
  ('A conductor of heat', 'material that passes heat easily, like copper'),
  ('Static friction', 'friction that keeps a still object from moving'),
  ('Kinetic friction', 'friction between surfaces already sliding'),
  ('Rolling friction', 'friction of a wheel rolling, smaller than sliding'),
  ('A ball bearing', 'balls between rings that cut friction in rotation'),
  ('A grease fitting', 'a small port for pumping grease into a bearing'),
  ('Tensile strength', 'how much pulling force a material can take'),
  ('Shear force', 'a force that slides layers of material past each other'),
  ('A truss', 'a frame of triangles that carries loads in bridges'),
  ('A beam', 'a horizontal part that carries loads across a span'),
  ('A column', 'a vertical part that carries weight downward'),
  ('An arch', 'a curved structure that spreads load to its sides'),
  ('A spring', 'a part that stores energy by bending or coiling'),
  ('Spring rate', 'how much force it takes to compress a spring a set distance'),
  ('A damper', 'a device that slows motion and absorbs shock'),
  ('Centripetal force', 'the inward force that keeps objects moving in a circle'),
  ('Angular velocity', 'how fast something rotates, in turns per time'),
  ('A governor', 'a device that holds engine speed steady'),
  ('A carburetor', 'an older device that mixes fuel and air for an engine'),
  ('A piston', 'a part that moves up and down inside a cylinder'),
  ('A crankshaft', 'a shaft that turns piston motion into rotation'),
  ('A connecting rod', 'a rod linking a piston to the crankshaft'),
  ('Compression ratio', 'how much the fuel-air mix is squeezed in a cylinder'),
];

const _electronicsFacts2 = <(String, String)>[
  ('An ohmmeter', 'a tool that measures resistance only'),
  ('A voltmeter', 'a tool that measures voltage, connected in parallel'),
  ('An ammeter', 'a tool that measures current, connected in series'),
  ('An oscilloscope', 'a tool that shows voltage waves on a screen'),
  ('Capacitance', 'how much charge a capacitor can store, in farads'),
  ('Inductance', 'how much a coil resists current change, in henries'),
  ('An inductor', 'a coil of wire that stores energy in a magnetic field'),
  ('A rectifier', 'a circuit that changes AC into DC'),
  ('An inverter', 'a circuit that changes DC into AC'),
  ('A Zener diode', 'a diode that holds a steady voltage in reverse'),
  ('An LED driver', 'a circuit that limits current to an LED'),
  ('A photodiode', 'a diode that reacts to light'),
  ('A thermistor', 'a resistor whose value changes with temperature'),
  ('A potentiometer', 'a variable resistor used as a volume control'),
  ('A rheostat', 'a two-terminal variable resistor for current control'),
  ('A switch', 'a device that opens or closes a circuit by hand'),
  ('A push-button switch', 'a switch that works only while pressed'),
  ('A circuit board', 'a board that holds and connects electronic parts'),
  ('A trace on a board', 'a thin copper path that carries current'),
  ('A ground plane', 'a large copper area used as a common ground'),
  ('Static electricity', 'charge built up on a surface, released as a spark'),
  ('An ESD wrist strap', 'a strap that drains static charge to protect parts'),
  ('A battery in series', 'cells joined to add their voltages'),
  ('Batteries in parallel', 'cells joined to add capacity at the same voltage'),
  ('Ampere-hours', 'a measure of battery capacity over time'),
  ('A solar cell', 'a device that turns sunlight into electricity'),
  ('A generator', 'a machine that turns motion into electricity'),
  ('An electric motor', 'a machine that turns electricity into motion'),
  ('A solenoid', 'a coil that pulls a metal rod when powered'),
  ('An electromagnet', 'a magnet made by current in a coil, switchable'),
  ('A permanent magnet', 'a magnet that keeps its field without power'),
  ('Magnetic poles', 'the north and south ends of a magnet'),
  ('Like poles of magnets', 'they push each other away, they repel'),
  ('Unlike poles of magnets', 'they pull toward each other, they attract'),
  ('Hertz', 'the unit of frequency, cycles per second'),
  ('A waveform', 'the shape of a signal over time'),
  ('A sine wave', 'the smooth wave shape of household AC'),
  ('Amplitude', 'the height or strength of a wave'),
  ('Wavelength', 'the distance from one wave peak to the next'),
  ('An amplifier', 'a circuit that makes a signal stronger'),
  ('Gain', 'how much an amplifier increases a signal'),
  ('An oscillator', 'a circuit that produces a repeating signal'),
  ('A filter circuit', 'a circuit that passes some frequencies, blocks others'),
  ('An integrated circuit', 'many tiny parts built into one chip'),
  ('A microprocessor', 'a chip that carries out program instructions'),
  ('Digital signal', 'a signal with two states, on and off'),
  ('Analog signal', 'a signal that varies smoothly'),
  ('A coaxial cable', 'a cable with a center wire and shield, used for TV signals'),
  ('Fiber optic cable', 'a cable that carries light signals in glass strands'),
  ('A fuse rating', 'the current at which a fuse melts and opens'),
];

const _autoFacts2 = <(String, String)>[
  ('The engine block', 'the main metal body that holds the cylinders'),
  ('A cylinder head', 'the top part of the engine holding the valves'),
  ('Valves in an engine', 'parts that let fuel-air in and exhaust out'),
  ('A camshaft', 'a shaft whose lobes open the engine valves'),
  ('A head gasket', 'a seal between the engine block and cylinder head'),
  ('The oil pan', 'the pan under the engine that holds oil'),
  ('An oil filter', 'a filter that removes dirt from engine oil'),
  ('The fuel pump', 'the pump that moves fuel from tank to engine'),
  ('A fuel filter', 'a filter that cleans fuel before the engine'),
  ('The throttle', 'a valve that controls air entering the engine'),
  ('An exhaust manifold', 'pipes that collect exhaust from the cylinders'),
  ('The tailpipe', 'the pipe where exhaust leaves the car'),
  ('An oxygen sensor', 'a sensor that measures oxygen in exhaust gas'),
  ('The engine control unit', 'the computer that manages engine operation'),
  ('A drive shaft', 'a shaft that carries power to the rear wheels'),
  ('A CV joint', 'a joint that lets a drive axle bend while turning'),
  ('A universal joint', 'a joint that lets a shaft turn at an angle'),
  ('The flywheel in a car', 'a heavy wheel that smooths engine rotation'),
  ('A torque converter', 'a fluid coupling in an automatic transmission'),
  ('Gear oil', 'thick oil that lubricates transmission gears'),
  ('A disc brake', 'a brake where pads squeeze a spinning rotor'),
  ('A drum brake', 'a brake where shoes press inside a drum'),
  ('An anti-lock brake system', 'a system that stops wheels locking in hard braking'),
  ('A brake booster', 'a device that uses vacuum to ease pedal effort'),
  ('A master cylinder', 'the part that creates brake fluid pressure'),
  ('A wheel alignment', 'adjusting wheel angles so tires wear evenly'),
  ('Camber', 'the inward or outward tilt of a wheel top'),
  ('Toe-in', 'fronts of wheels pointing slightly toward each other'),
  ('A coil spring', 'a spring that supports the car weight'),
  ('A strut', 'a suspension part combining spring and shock absorber'),
  ('A sway bar', 'a bar that reduces body roll in turns'),
  ('Ball joints', 'pivots that let wheels steer and move up and down'),
  ('Tie rods', 'rods linking the steering gear to the wheels'),
  ('A rack and pinion', 'a steering gear turning wheel motion into side motion'),
  ('Tire pressure', 'air pressure inside a tire, checked with a gauge'),
  ('A spare tire', 'an extra tire carried for emergencies'),
  ('A car jack', 'a tool that lifts one corner of a car'),
  ('Jumper cables', 'cables used to start a car from another battery'),
  ('Battery terminals', 'the posts where cables connect to a battery'),
  ('Corrosion on terminals', 'crusty buildup that weakens battery contact'),
  ('A serpentine belt', 'one long belt driving several engine accessories'),
  ('A belt tensioner', 'a part that keeps a drive belt tight'),
  ('Coolant', 'the fluid that carries heat away from the engine'),
  ('A heater core', 'a small radiator that warms the car cabin'),
  ('An air conditioning compressor', 'the pump that pressurizes refrigerant'),
  ('Refrigerant', 'the fluid that carries heat in air conditioning'),
  ('A cabin air filter', 'a filter that cleans air entering the cabin'),
  ('Windshield wipers', 'blades that clear rain from the windshield'),
  ('A defroster', 'a system that clears fog or ice from glass'),
  ('Headlight aim', 'the direction headlights point, adjusted for safety'),
  ('A turn signal relay', 'a device that makes turn lights flash'),
  ('A car fuse box', 'a box holding fuses for car electrical circuits'),
  ('The ignition switch', 'the switch that starts the car electrical system'),
  ('A key fob', 'a remote that locks and unlocks the car'),
  ('Cruise control', 'a system that holds a set driving speed'),
  ('A tachometer', 'the gauge that shows engine revolutions per minute'),
];

const _shopFacts = <(String, String)>[
  ('A claw hammer', 'a hammer with a claw for pulling nails'),
  ('A ball-peen hammer', 'a hammer with a round end for shaping metal'),
  ('A mallet', 'a hammer with a soft head that will not mar surfaces'),
  ('A flathead screwdriver', 'a screwdriver with a single flat tip'),
  ('A Phillips screwdriver', 'a screwdriver with a cross-shaped tip'),
  ('A Torx driver', 'a driver with a star-shaped tip'),
  ('An Allen wrench', 'an L-shaped wrench for hex-socket screws'),
  ('A combination wrench', 'a wrench with open and box ends of one size'),
  ('An adjustable wrench', 'a wrench whose jaw size can be changed'),
  ('A socket wrench', 'a ratcheting handle used with sockets'),
  ('A torque wrench', 'a wrench that tightens to a set twisting force'),
  ('Pliers', 'a tool for gripping and turning small parts'),
  ('Needle-nose pliers', 'pliers with long thin jaws for tight spaces'),
  ('Locking pliers', 'pliers that clamp and stay locked on work'),
  ('Wire cutters', 'a tool for cutting wire cleanly'),
  ('A utility knife', 'a knife with a retractable replaceable blade'),
  ('A tape measure', 'a flexible ruler that retracts into a case'),
  ('A combination square', 'a tool for marking right angles and depths'),
  ('A level', 'a tool that shows if a surface is horizontal'),
  ('A plumb bob', 'a weight on a string that shows true vertical'),
  ('A chalk line', 'a string with chalk that snaps a straight line'),
  ('A handsaw', 'a saw worked by hand for cutting wood'),
  ('A crosscut saw', 'a saw for cutting across wood grain'),
  ('A rip saw', 'a saw for cutting along wood grain'),
  ('A coping saw', 'a thin saw for cutting curves and shapes'),
  ('A hacksaw', 'a saw with a fine blade for cutting metal'),
  ('A circular saw', 'a power saw with a round spinning blade'),
  ('A jigsaw', 'a power saw with a short blade for curves'),
  ('A table saw', 'a saw with a blade rising through a table'),
  ('A miter saw', 'a saw that cuts wood at set angles'),
  ('A band saw', 'a saw with a continuous loop blade'),
  ('A drill press', 'a fixed machine that drills straight holes'),
  ('A twist drill bit', 'a spiral bit for drilling holes'),
  ('A spade bit', 'a flat bit for large holes in wood'),
  ('A countersink', 'a tool that widens a hole top for a screw head'),
  ('A tap', 'a tool that cuts threads inside a hole'),
  ('A die', 'a tool that cuts threads on a rod or bolt'),
  ('A file', 'a tool with teeth for smoothing metal or wood'),
  ('A rasp', 'a coarse file for shaping wood quickly'),
  ('Sandpaper grit', 'a number for roughness; higher means finer'),
  ('A wood chisel', 'a sharp tool for carving and trimming wood'),
  ('A plane', 'a tool that shaves thin layers off wood'),
  ('A clamp', 'a device that holds work firmly in place'),
  ('A bench vise', 'a fixed clamp on a workbench for holding work'),
  ('Wood grain', 'the direction of fibers in a piece of wood'),
  ('Plywood', 'thin wood layers glued with grains crossed'),
  ('A board foot', 'a wood measure: 12 by 12 by 1 inch'),
  ('A nail set', 'a tool that drives a nail head below the surface'),
  ('A wood screw', 'a screw with threads that grip wood'),
  ('A lag bolt', 'a heavy screw for fastening thick wood'),
  ('A carriage bolt', 'a bolt with a smooth round head'),
  ('A washer', 'a flat ring that spreads load under a nut'),
  ('A lock washer', 'a washer that resists loosening from vibration'),
  ('A wing nut', 'a nut tightened by hand with two wings'),
  ('Galvanized steel', 'steel coated with zinc to resist rust'),
  ('Stainless steel', 'steel alloy that resists rust well'),
  ('Cast iron', 'iron cast in molds, strong but brittle'),
  ('A weld', 'a joint made by melting metals together'),
  ('Arc welding', 'welding with an electric arc to melt metal'),
  ('A soldering iron', 'a heated tool that melts solder for joints'),
  ('Flux', 'a substance that cleans metal so solder flows'),
  ('A pipe wrench', 'a wrench with teeth that grip round pipe'),
  ('Thread seal tape', 'tape wrapped on pipe threads to stop leaks'),
  ('A stud finder', 'a tool that locates framing behind a wall'),
  ('Drywall', 'gypsum panels used for interior walls'),
  ('A putty knife', 'a flat blade for spreading filler or scraping'),
  ('Wood glue', 'adhesive made for bonding wood joints'),
  ('Epoxy', 'a two-part glue that hardens very strong'),
  ('Safety glasses', 'eye protection worn when cutting or grinding'),
  ('Hearing protection', 'earplugs or muffs that guard against loud noise'),
  ('A dust mask', 'a mask that filters dust from breathing air'),
  ('Work gloves', 'gloves that protect hands from cuts and heat'),
  ('A fire extinguisher', 'a device that puts out small fires'),
  ('A ground fault outlet', 'an outlet that cuts power when current leaks'),
  ('A circuit tester', 'a tool that checks if a wire is live'),
  ('A wire stripper', 'a tool that removes insulation from wire ends'),
  ('Electrical tape', 'insulating tape for covering wire joints'),
  ('A stud', 'a vertical framing board inside a wall'),
];

/// A numeric question whose four choices are generated from [answer] and
/// [step], in an order seeded by the stem.
///
/// The values are the answer and three distinct distractors, but they are laid
/// out by [seededOrder], so the order carries no information about which value
/// is right and the same stem always produces the same order. Emitting them in
/// a fixed order and shuffling afterwards is what let the correct value be
/// found as "the second smallest" for a month.
/// Computed Arithmetic Reasoning word problems (9 families x 10).
List<Q> _arith2() {
  final out = <Q>[];
  const items = [
    'notebooks', 'water bottles', 'pairs of gloves', 'flashlights',
    'meal kits', 'tool sets', 'rain ponchos', 'first aid kits',
    'sleeping mats', 'backpacks',
  ];
  for (var i = 0; i < 10; i++) {
    // 1. Unit price total.
    final count = 6 + i * 2;
    final price = 7 + i * 3;
    final total = count * price;
    out.add(numQ(
      'Arithmetic',
      'A team buys $count ${items[i]} at \$$price each. What is the total cost?',
      total, price, '',
      'Multiply count by unit price: $count x \$$price = \$$total. '
        'Adding the price once more or once less gives the wrong choices.',
      wrap: (s) => '\$$s',
    ));
    // 2. Discount sale price.
    final base = 80 + i * 40;
    final pct = 10 + (i % 4) * 5;
    final sale = base - base * pct ~/ 100;
    out.add(numQ(
      'Arithmetic',
      'A jacket priced at \$$base is $pct% off. What is the sale price?',
      sale, base * pct ~/ 100, '',
      'Discount = $pct% of \$$base = \$${base * pct ~/ 100}. '
        'Sale price = \$$base - \$${base * pct ~/ 100} = \$$sale. '
        'The discount alone is not the sale price.',
      wrap: (s) => '\$$s',
    ));
    // 3. Tax added to a bill.
    final bill = 50 + i * 25;
    final taxPct = 4 + (i % 3) * 2;
    final tax = bill * taxPct ~/ 100;
    out.add(numQ(
      'Arithmetic',
      'A repair bill is \$$bill before $taxPct% tax. What is the total with tax?',
      bill + tax, tax, '',
      'Tax = $taxPct% of \$$bill = \$$tax. Total = \$$bill + \$$tax '
        '= \$${bill + tax}. Paying only the tax or skipping it is wrong.',
      wrap: (s) => '\$$s',
    ));
    // 4. Time from distance and speed.
    final speed = 30 + i * 5;
    // The answer still starts at 2 hours. Raising it would change the text under
    // a bank index, and answered history is stored by index, so the fix is to
    // give the pool fractional values below a small answer instead.
    final hours = 2 + (i % 5);
    final miles = speed * hours;
    out.add(labelledQ(
      'Arithmetic',
      'A convoy drives $miles miles at $speed mph. How many hours does the trip take?',
      hours,
      [
        (miles, '$miles is the distance, not the hours.'),
        (speed, '$speed is the speed, not the hours.'),
        (hours * 2, '${hours * 2} hours doubles the answer.'),
        (hours - 1, '${hours - 1} hours is one hour short.'),
        (hours * 0.5, '${hours * 0.5} hours is half the answer.'),
        (hours - 0.5, '${hours - 0.5} hours is half an hour short.'),
        (hours + 1, '${hours + 1} hours is one hour over.'),
      ],
      ' hours',
      lead: 'Time = distance / speed = $miles / $speed = $hours hours.',
    ));
    // 5. Inverse work rate.
    final workers = 4 + i;
    final days = 12;
    final work = workers * days;
    final fewer = workers - 2;
    final needDays = work ~/ fewer;
    if (work % fewer == 0) {
      // Drawn by rank from a pool rather than laid out as a step ladder: the crew
      // size, the original time and the total worker-days are the three numbers a
      // learner confuses here, and they sit on both sides of the answer.
      const rateAsks = [
        '#W# workers finish a job in #D# days. At the same rate, how long do #F# workers need?',
        'A crew of #W# takes #D# days to finish a job. With #F# workers at the same rate, how many days?',
        '#W# people do a job in #D# days. How many days would #F# people take at that rate?',
        'A job takes #W# workers #D# days. At the same rate, how long would #F# workers need?',
        'If #W# workers need #D# days, how many days do #F# workers need at the same rate?',
      ];
      out.add(labelledQ(
        'Arithmetic',
        rateAsks[i % rateAsks.length]
            .replaceAll('#W#', '$workers')
            .replaceAll('#D#', '$days')
            .replaceAll('#F#', '$fewer'),
        needDays,
        [
          (days, '$days days is what $workers workers need, not $fewer.'),
          (workers, '$workers is the crew size, not a time.'),
          (work, '$work is the total worker-days, not a number of days.'),
          (needDays + 1, '${needDays + 1} days is one over.'),
          (needDays - 1, '${needDays - 1} days is one short.'),
          (needDays * 2, '${needDays * 2} days doubles the answer.'),
        ],
        ' days',
        lead: 'Total work = $workers x $days = $work worker-days. '
            '$work / $fewer = $needDays days. Fewer workers need more days, '
            'not fewer.',
      ));
    } else {
      out.add(numQ(
        'Arithmetic',
        'A crew of $workers paints $work rooms in $days days, each worker painting at the same rate. How many rooms does one worker paint per day?',
        work ~/ (workers * days), 1, ' rooms',
        'Rooms per worker-day = $work / ($workers x $days) = '
          '${work ~/ (workers * days)} room. Divide by both workers and days.',
      ));
    }
    // 6. Ratio split.
    final r1 = 2 + (i % 4);
    final r2 = r1 + 3;
    final part = 15 + i * 5;
    final sum = (r1 + r2) * part;
    out.add(labelledQ(
      'Arithmetic',
      'Two units split \$$sum in the ratio $r1:$r2. How much does the larger unit get?',
      r2 * part,
      [
        (r1 * part, '\$${r1 * part} is the smaller share: $r1 parts, not $r2.'),
        (part, '\$$part is one part, not the larger share.'),
        (sum, '\$$sum is the whole amount, before the split.'),
        (r2 * part + part, '\$${r2 * part + part} is one part too many.'),
        (r2 * part - part, '\$${r2 * part - part} is one part too few.'),
        (r2 * part ~/ 2, '\$${r2 * part ~/ 2} is half the larger share.'),
      ],
      '',
      money: true,
      lead: 'Total parts = $r1 + $r2 = ${r1 + r2}. Each part = \$$sum / '
          '${r1 + r2} = \$$part, so the larger share is $r2 x \$$part = '
          '\$${r2 * part}.',
    ));
    // 7. Missing score for a target average.
    final a = 70 + i * 2;
    final b = 76 + i;
    final target = 80;
    final need = target * 3 - a - b;
    out.add(numQ(
      'Arithmetic',
      'Scores of $a and $b are recorded. What third score gives an average of $target?',
      need, 4, '',
      'Three scores must total $target x 3 = ${target * 3}. '
        '${target * 3} - $a - $b = $need. Averaging only two scores is '
        'the common trap.',
    ));
    // 8. Percent growth.
    final start = 400 + i * 200;
    final grow = 5 + (i % 4) * 5;
    final grown = start + start * grow ~/ 100;
    out.add(numQ(
      'Arithmetic',
      'A town of $start people grows by $grow%. What is the new population?',
      grown, start * grow ~/ 100, '',
      'Growth = $grow% of $start = ${start * grow ~/ 100}. '
        'New population = $start + ${start * grow ~/ 100} = $grown.',
    ));
    // 9. Fuel use and cost.
    final mpg = 20 + (i % 5) * 5;
    final gallons = 6 + i;
    final trip = mpg * gallons;
    out.add(labelledQ(
      'Arithmetic',
      'A truck uses 1 gallon every $mpg miles. How many gallons does a $trip-mile trip need?',
      gallons,
      [
        (trip, '$trip is the trip in miles, not gallons.'),
        (mpg, '$mpg is miles per gallon, not gallons.'),
        (gallons * 2, '${gallons * 2} gallons doubles the answer.'),
        (gallons - 2, '${gallons - 2} gallons is two short.'),
        (gallons ~/ 2, '${gallons ~/ 2} gallons is half the answer.'),
        (gallons - 3, '${gallons - 3} gallons is three short.'),
      ],
      ' gallons',
      lead: 'Gallons = miles / miles per gallon = $trip / $mpg = $gallons gallons.',
    ));
  }
  return out;
}

/// Computed Mathematics Knowledge items (9 families x 10).
List<Q> _math2() {
  final out = <Q>[];
  for (var i = 0; i < 10; i++) {
    // 1. Linear equation ax - b = c.
    final a = 3 + (i % 5);
    final x = 4 + i;
    final b = 5 + i * 2;
    final c = a * x - b;
    out.add(labelledQ(
      'Math',
      'Solve for x: ${a}x - $b = $c. What is x?',
      x,
      [
        (x + 1, 'x = ${x + 1} gives ${a * (x + 1) - b}, not $c.'),
        (x - 1, 'x = ${x - 1} gives ${a * (x - 1) - b}, not $c.'),
        (x + 2, 'x = ${x + 2} gives ${a * (x + 2) - b}, not $c.'),
        (x - 2, 'x = ${x - 2} gives ${a * (x - 2) - b}, not $c.'),
        (c + b, 'x = ${c + b} stops before dividing by $a.'),
        (x ~/ 2, 'x = ${x ~/ 2} gives ${a * (x ~/ 2) - b}, not $c.'),
      ],
      '',
      lead: 'Add $b to both sides: ${a}x = ${c + b}. Divide by $a: x = $x.',
      format: (v) => 'x = ${v == v.roundToDouble() ? v.toInt() : v}',
    ));
    // 2. System x + y and x - y. The four values used to be x, y, x+2 and x-2,
    //    which put x second smallest in all ten; the wrong values are drawn by rank
    //    from a pool on both sides now, and each one names the slip it represents.
    final sx = 9 + i * 2;
    final sy = 3 + i;
    const systems = [
      'If x + y = #SUM# and x - y = #DIFF#, what is x?',
      'Two numbers add to #SUM# and their difference is #DIFF#. What is the larger?',
      'The sum of two numbers is #SUM# and their difference is #DIFF#. What is the larger?',
      'Adding two numbers gives #SUM#; subtracting one from the other gives #DIFF#. What is the larger?',
    ];
    out.add(labelledQ(
      'Math',
      systems[i % systems.length]
          .replaceAll('#SUM#', '${sx + sy}')
          .replaceAll('#DIFF#', '${sx - sy}'),
      sx,
      [
        (sy, 'x = $sy is the smaller number, found by subtracting instead of adding.'),
        (sx + 2, 'x = ${sx + 2} is two over.'),
        (sx - 2, 'x = ${sx - 2} is two short.'),
        (sx + sy, 'x = ${sx + sy} is the sum, not either number.'),
        (sx - sy, 'x = ${sx - sy} is the difference, not either number.'),
        (sx * 2, 'x = ${sx * 2} doubles the larger number.'),
        (sx + 1, 'x = ${sx + 1} is one over.'),
      ],
      '',
      lead: 'Add the two equations: 2x = ${(sx + sy) + (sx - sy)}, so x = $sx. '
          'Then y = $sy, and $sx + $sy = ${sx + sy} checks out.',
      // The first phrasing names x, so its choices do; the other three ask for a
      // number and answer with one.
      format: (v) => i % systems.length == 0
          ? 'x = ${v == v.roundToDouble() ? v.toInt() : v}'
          : '${v == v.roundToDouble() ? v.toInt() : v}',
    ));
    // 3. Exponents.
    final base = 2 + (i % 3);
    final e1 = 2 + (i ~/ 3);
    final e2 = 1 + (i % 2);
    var val = 1;
    for (var k = 0; k < e1 + e2; k++) {
      val *= base;
    }
    out.add(labelledQ(
      'Math',
      'What is $base^$e1 x $base^$e2 as a single number?',
      val,
      [
        (val * base, '${val * base} multiplies by the base one more time.'),
        (val ~/ base, '${val ~/ base} divides by the base.'),
        (val + base, '${val + base} adds the base instead of multiplying.'),
        (base * (e1 + e2), '${base * (e1 + e2)} multiplies the exponents instead of adding them.'),
        (val ~/ 2, '${val ~/ 2} is half of $val.'),
        (val * 2, '${val * 2} doubles $val.'),
      ],
      '',
      lead: 'Same base: add the exponents, $base^${e1 + e2} = $val.',
    ));
    // 4. Rectangle area and perimeter mix. The four values used to be the
    //    perimeter, the area, the sum of the sides and twice one side plus the
    //    other, which put the perimeter second smallest in all ten items; the
    //    wrong values are drawn by rank from a pool on both sides now.
    final len = 9 + i * 2;
    final wid = 4 + (i % 6);
    final per = 2 * (len + wid);
    const rectThings = ['A rectangular panel', 'A rectangular sign',
                        'A rectangular board', 'A rectangular table top',
                        'A rectangular plot'];
    out.add(labelledQ(
      'Math',
      '${rectThings[i % rectThings.length]} is $len units long and $wid units '
          'wide. What is its perimeter?',
      per,
      [
        (len * wid, '${len * wid} is the area, not the perimeter.'),
        (len + wid, '${len + wid} is half the perimeter.'),
        (2 * len + wid, '${2 * len + wid} doubles only one of the sides.'),
        (per + 2, '${per + 2} is two units over.'),
        (per - 2, '${per - 2} is two units short.'),
        (2 * (len - wid).abs(),
            '${2 * (len - wid).abs()} doubles the difference between the sides.'),
      ],
      '',
      lead: 'Perimeter = 2 x ($len + $wid) = 2 x ${len + wid} = $per.',
    ));
    // 5. Pythagorean triple scaled.
    final scale = 1 + i;
    final legA = 3 * scale;
    final legB = 4 * scale;
    final hyp = 5 * scale;
    out.add(labelledQ(
      'Math',
      'A right triangle has legs $legA and $legB. What is the hypotenuse?',
      hyp,
      [
        (legA + legB, '${legA + legB} adds the legs, which is longer than the hypotenuse.'),
        (hyp + scale, '${hyp + scale} is one step over.'),
        (hyp - scale, '${hyp - scale} is one step short.'),
        (legA * legB, '${legA * legB} multiplies the legs instead of squaring them.'),
        (hyp * 2, '${hyp * 2} doubles the hypotenuse.'),
        (hyp ~/ 2, '${hyp ~/ 2} is half the hypotenuse.'),
      ],
      '',
      lead: 'By Pythagoras: $legA^2 + $legB^2 = ${legA * legA + legB * legB} '
          '= $hyp^2, so the hypotenuse is $hyp.',
    ));
    // 6. Slope from two points. The four values used to be the slope, run/rise,
    //    rise+run and rise+run+2, which put the answer second smallest every time,
    //    so the wrong values now come from a pool on both sides of it.
    final run = 1 + (i % 4);
    final k = 4 + (i % 5);
    final rise = run * k;
    final x1 = i;
    final y1 = 3 + i;
    final x2 = x1 + run;
    final y2 = y1 + rise;
    final stem = switch (i % 4) {
      0 => 'What is the slope of the line through ($x1, $y1) and ($x2, $y2)?',
      1 => 'A line passes through ($x1, $y1) and ($x2, $y2). What is its slope?',
      2 => 'What is the slope of the line that runs through ($x1, $y1) and ($x2, $y2)?',
      _ => 'A line goes through ($x1, $y1) and ($x2, $y2). What is its slope?',
    };
    out.add(labelledQ(
      'Math',
      stem,
      k,
      [
        (k + 1, '${k + 1} is one over.'),
        (k - 1, '${k - 1} is one short.'),
        (k - 2, '${k - 2} is two short.'),
        (run, '$run is the run, not the rise over it.'),
        (rise, '$rise is the rise, not the rise over the run.'),
        (k * 2, '${k * 2} doubles the slope.'),
        (rise + run, '${rise + run} adds the rise and the run instead of dividing.'),
        (k ~/ 2, '${k ~/ 2} is half the slope.'),
      ],
      '',
      lead: 'Slope = rise / run = ($y2 - $y1) / ($x2 - $x1) = $rise / $run = $k.',
    ));
    // 7. Roots of a quadratic. The four choices used to be the roots, the roots
    //    with both signs flipped, the sum and the product, and zero beside the sum:
    //    a fixed set in a fixed order, so the answer was the first choice and the
    //    smallest first number every time. The wrong pairs come from a pool of the
    //    mistakes this question invites, and which three appear, and where the right
    //    pair sits, are both drawn from the stem.
    final r1 = 2 + (i % 6);
    final r2 = 3 + (i % 5);
    final sum = r1 + r2;
    final prod = r1 * r2;
    final rootPair = 'x = $r1 and x = $r2';
    final quadPool = <(String, String)>[
      ('x = -$r1 and x = -$r2',
          'Both signs flipped: the factors are (x - $r1) and (x - $r2).'),
      ('x = $sum and x = $prod',
          '$sum and $prod are the sum and the product, not the roots.'),
      // No wrong pair contains a real root. Nudging one root leaves the other in
      // place, and a pair holding a true root is half right however it is explained;
      // nudging both, or using the sum and the product, keeps every element wrong.
      ('x = ${r1 + 1} and x = ${r2 + 1}',
          'Neither ${r1 + 1} nor ${r2 + 1} makes the expression zero.'),
      ('x = ${r1 - 1} and x = ${r2 - 1}',
          'Neither ${r1 - 1} nor ${r2 - 1} makes the expression zero.'),
      ('x = 0 and x = $sum', '0 is a root only when the constant term is 0.'),
      ('x = $prod and x = 1', '$prod is the product of the roots, not one of them.'),
      ('x = ${sum} and x = 0', '$sum is the sum of the roots, not one of them.'),
    ];
    // A wrong pair may not contain a real root. With adjacent roots any one-step
    // nudge lands on the other root, so the pool is filtered against the roots
    // themselves rather than trusted to be safe: a pair holding a true root is half
    // right however it is explained, and a learner who spots the root cannot tell
    // whether the item is testing them or broken.
    final roots = {r1, r2};
    final numberIn = RegExp(r'-?\d+');
    bool cleanPair(String pair) => !numberIn
        .allMatches(pair)
        .map((e) => int.parse(e[0]!))
        .any(roots.contains);
    final safePool = [for (final w in quadPool) if (cleanPair(w.$1)) w];
    final quadPicked = <(String, String)>[];
    final quadSeen = <String>{rootPair};
    for (final k in seededOrder('${'x^2 - ${sum}x + $prod'}#quad', safePool.length)) {
      if (quadPicked.length >= 3) break;
      if (!quadSeen.add(safePool[k].$1)) continue;
      quadPicked.add(safePool[k]);
    }
    final quadValues = [rootPair, for (final w in quadPicked) w.$1];
    final quadOrder = seededOrder('${'x^2 - ${sum}x + $prod'}#quadorder', 4);
    out.add(Q(
        'Math',
        'What are the solutions of x^2 - ${sum}x + $prod = 0?',
        [for (final k in quadOrder) quadValues[k]],
        quadOrder.indexOf(0),
        'Factor: (x - $r1)(x - $r2) = 0, because $r1 + $r2 = $sum and '
        '$r1 x $r2 = $prod. So x = $r1 or x = $r2. '
        '${[for (final w in quadPicked) w.$2].join(' ')}'));
    // 8. Inequality.
    final m = 2 + (i % 4);
    final bound = 5 + i;
    final rhs = m * bound;
    out.add(Q('Math', 'Solve the inequality: ${m}x < $rhs. The solution is:',
        ['x < $bound', 'x > $bound', 'x < $rhs', 'x > ${bound + m}'], 0,
        'Divide both sides by $m (positive, so the sign stays): '
        'x < $rhs / $m = $bound. The sign flips only when dividing by '
        'a negative number.'));
    // 9. Probability with a bag of marbles.
    final red = 3 + (i % 5);
    final blue = 5 + (i % 4);
    final totalM = red + blue;
    out.add(Q('Math',
        'A bag holds $red red and $blue blue marbles. What is the probability of drawing a red marble?',
        ['$red/$totalM', '$blue/$totalM', '$red/$blue', '1/$totalM'], 0,
        'Probability = favorable / total = $red / ($red + $blue) = '
        '$red/$totalM. Using only blue or only red in the denominator '
        'is the trap.'));
  }
  return out;
}

/// Computed Electronics items: Ohm law and power (16).
List<Q> _electronicsComputed() {
  final out = <Q>[];
  for (var i = 0; i < 8; i++) {
    final amps = 2 + i;
    final ohms = 3 + (i % 5) * 2;
    final volts = amps * ohms;
    out.add(numQ(
      'Electronics',
      'A $volts V source drives a $ohms ohm resistor. What current flows?',
      amps, 1, ' A',
      'Ohm law: I = V / R = $volts / $ohms = $amps A. Multiplying '
        'voltage by resistance would give a huge, wrong current.',
    ));
    final v2 = 6 + i * 3;
    final a2 = 2 + (i % 4);
    final watts = v2 * a2;
    out.add(numQ(
      'Electronics',
      'A device runs at $v2 V and draws $a2 A. How much power does it use?',
      watts, v2, ' W',
      'Power P = V x I = $v2 x $a2 = $watts W. Dividing voltage by '
        'current would give resistance, not power.',
    ));
  }
  return out;
}

/// Computed Mechanical items: torque, gears, pressure, work (16).
List<Q> _mechanicalComputed() {
  final out = <Q>[];
  for (var i = 0; i < 4; i++) {
    final force = 20 + i * 10;
    final arm = 2 + i;
    out.add(numQ(
      'Mechanical',
      'A force of $force N is applied $arm m from a pivot. What torque results?',
      force * arm, force, ' N-m',
      'Torque = force x lever arm = $force x $arm = ${force * arm} '
        'N-m. A longer arm gives more torque for the same force.',
    ));
    final teethA = 12 + i * 4;
    final teethB = teethA * 2;
    final rpmA = 200 + i * 50;
    out.add(numQ(
      'Mechanical',
      'A $teethA-tooth gear turning at $rpmA rpm drives a $teethB-tooth gear. How fast does the large gear turn?',
      rpmA ~/ 2, 25, ' rpm',
      'The large gear has twice the teeth, so it turns half as fast: '
        '$rpmA / 2 = ${rpmA ~/ 2} rpm, in the opposite direction.',
    ));
    final load = 400 + i * 200;
    final area = 4 + i * 2;
    out.add(numQ(
      'Mechanical',
      'A load of $load N rests on an area of $area square meters. What pressure does it apply?',
      load ~/ area, 10, ' Pa',
      'Pressure = force / area = $load / $area = ${load ~/ area} Pa. '
        'Spreading the same force over more area lowers pressure.',
    ));
    final push = 30 + i * 15;
    final dist = 4 + i * 2;
    out.add(numQ(
      'Mechanical',
      'You push with $push N of force over $dist m. How much work do you do?',
      push * dist, push, ' J',
      'Work = force x distance = $push x $dist = ${push * dist} J. '
        'Force alone, without distance, is not work.',
    ));
  }
  return out;
}

/// Paragraph Comprehension: main idea, detail, inference, purpose.
List<Q> _paragraphs2() {
  const items = <(String, String, String, List<String>, String)>[
    ('A first aid kit should hold bandages, antiseptic wipes, and gloves. Checking it every few months keeps supplies fresh and complete.',
     'The main idea is:', 'A first aid kit needs regular checks to stay ready.',
     ['Bandages are the only supply that matters.', 'Gloves are rarely used in first aid.', 'Kits should be checked once in a lifetime.'],
     'Both sentences are about keeping the kit stocked and checked.'),
    ('The ferry crosses the river every 30 minutes. On foggy mornings, crossings may be delayed until visibility improves.',
     'According to the passage, crossings are delayed when:',
     'fog makes it hard to see.',
     ['the river level is too low.', 'passengers arrive late.', 'the ferry needs fuel.'],
     'The passage names foggy mornings and poor visibility as the cause.'),
    ('Maria saved for a year to buy a used car. She compared prices at four lots before choosing one with low mileage.',
     'You can infer that Maria:', 'was careful with her money.',
     ['bought the first car she saw.', 'did not need a car at all.', 'worked at a car lot.'],
     'Saving a year and comparing four lots shows careful spending.'),
    ('To assemble the shelf, first lay out all boards and screws. Then attach the sides to the top before adding the back panel.',
     'The author purpose is to:', 'explain steps in order.',
     ['sell a new kind of shelf.', 'describe a finished room.', 'warn against using screws.'],
     'Words like first and then show a step-by-step order.'),
    ('Bees communicate the location of flowers by dancing. The angle of the dance shows direction, and its length shows distance.',
     'The dance of a bee tells other bees:', 'where flowers are located.',
     ['when rain is coming.', 'how many bees are nearby.', 'which flowers are poisonous.'],
     'Direction and distance together give the flower location.'),
    ('The old lighthouse still guides ships along the rocky coast. Its lamp, once oil-fed, now runs on solar power.',
     'The main idea is:', 'The lighthouse still works, with modern power.',
     ['Oil lamps are better than solar power.', 'Ships no longer need guidance.', 'The coast is too rocky for ships.'],
     'The passage stresses continued use with a power change.'),
    ('Regular oil changes remove dirt that builds up in an engine. Skipping them lets grit wear down moving parts.',
     'Skipping oil changes can cause:', 'extra wear inside the engine.',
     ['the fuel to burn faster.', 'the tires to lose air.', 'the battery to charge slowly.'],
     'Dirt and grit wearing parts is the stated result.'),
    ('The committee postponed the vote until Friday. Several members wanted more time to read the full report.',
     'The vote was postponed because:', 'members needed time to read the report.',
     ['the report was already approved.', 'Friday is a holiday.', 'no members attended.'],
     'The second sentence gives the reason directly.'),
    ('Desert nights can be very cold even after hot days. Dry air and clear skies let heat escape quickly after sunset.',
     'You can infer that desert heat:', 'does not stay long after sunset.',
     ['makes nights warmer than days.', 'comes only from the sand.', 'lasts all winter.'],
     'Heat escaping quickly means nights cool fast.'),
    ('A resume should use action verbs like led, built, and trained. Such words show results more clearly than vague duties.',
     'The author advises job seekers to:', 'use strong action verbs.',
     ['list every duty in detail.', 'avoid showing results.', 'write very long resumes.'],
     'The advice is to choose verbs that show results.'),
    ('The river flooded after three days of heavy rain. Sandbags along the bank kept most homes dry.',
     'Most homes stayed dry because:', 'sandbags held back the water.',
     ['the rain stopped at once.', 'homes were built on hills.', 'the river changed course.'],
     'Sandbags along the bank are credited in the passage.'),
    ('Photosynthesis needs sunlight, water, and carbon dioxide. A plant missing any one of these cannot make food.',
     'A plant cannot make food without:', 'sunlight, water, and carbon dioxide.',
     ['soil and fertilizer only.', 'insects and birds.', 'shade and cold air.'],
     'All three listed items are required.'),
    ('The coach benched the star player for missing practice. Teammates said the rule applied to everyone equally.',
     'You can infer the coach:', 'enforces rules fairly.',
     ['dislikes the star player.', 'never holds practice.', 'wants to lose the game.'],
     'Applying the rule to a star shows fairness.'),
    ('Turn off the water before replacing a faucet washer. This prevents flooding while the valve is open.',
     'The first step in the repair is to:', 'shut off the water supply.',
     ['open the valve fully.', 'replace the washer at once.', 'fill the sink with water.'],
     'The passage puts turning off water first.'),
    ('Libraries now lend e-books as well as printed ones. Readers can borrow from home at any hour.',
     'The main idea is:', 'Libraries offer digital borrowing too.',
     ['Printed books are being removed.', 'Readers must visit at night.', 'E-books cost more than print.'],
     'The passage adds e-books and home borrowing.'),
    ('The hikers carried extra water because the trail had no streams. By noon, the sun made the climb much harder.',
     'The hikers carried extra water because:', 'no water was available on the trail.',
     ['the sun was already hot at dawn.', 'water was sold at the top.', 'their bottles were empty at home.'],
     'The reason given is the lack of streams.'),
    ('A budget that ignores small daily costs often fails. Coffee, snacks, and fees can add up to a large monthly sum.',
     'The author warns that:', 'small costs can break a budget.',
     ['coffee should never be bought.', 'budgets are useless.', 'fees are always small.'],
     'Small daily costs adding up is the warning.'),
    ('The museum offers free entry on the first Sunday each month. Crowds are largest on those days, so arriving early helps.',
     'Visitors are advised to arrive early because:', 'free days draw large crowds.',
     ['the museum closes at noon.', 'tickets sell out online.', 'parking is free only early.'],
     'Largest crowds on free days is the reason.'),
    ('Steel expands slightly when heated. Bridge builders leave gaps so the structure can move without cracking.',
     'Gaps in bridges allow for:', 'expansion of steel in heat.',
     ['rain to drain away.', 'cars to pass faster.', 'workers to cross safely.'],
     'The gaps let heated steel expand without damage.'),
    ('The letter apologized for the delay and promised a refund. It also gave a phone number for further questions.',
     'The letter purpose was to:', 'apologize and offer a refund.',
     ['announce a new product.', 'ask for a payment.', 'close an account.'],
     'Apology, refund and contact number show the purpose.'),
    ('Ants leave scent trails that other ants follow to food. When the food is gone, the trail slowly fades.',
     'Ant scent trails:', 'guide ants to food and then fade.',
     ['last forever once made.', 'keep other ants away.', 'are made only in winter.'],
     'Following to food and fading is stated.'),
    ('The new bus route cuts travel time by 20 minutes. Riders who once drove now leave their cars at home.',
     'You can infer the new route:', 'attracted former drivers.',
     ['is slower than driving.', 'runs only at night.', 'costs more than a car.'],
     'Drivers leaving cars home shows the route won them over.'),
    ('Wash hands before handling food to remove germs. Clean surfaces also stop bacteria from spreading to meals.',
     'The passage is mainly about:', 'keeping food safe from germs.',
     ['cooking food quickly.', 'buying fresh vegetables.', 'storing food in freezers.'],
     'Handwashing and clean surfaces both target germs.'),
    ('The treaty ended a war that had lasted six years. Both sides agreed to withdraw troops from the border.',
     'Under the treaty, both sides would:', 'pull troops back from the border.',
     ['pay for the war damage.', 'share one army.', 'close the border forever.'],
     'Withdrawing troops is the stated agreement.'),
    ('Ice floats because it is less dense than liquid water. This lets fish survive under frozen lakes in winter.',
     'Fish can survive under ice because:', 'ice floats on top of the water.',
     ['lakes never fully freeze.', 'fish sleep all winter.', 'water is warmest at the surface.'],
     'Floating ice leaves liquid water below for fish.'),
    ('The instructor repeated the safety rules before every drill. New recruits soon knew them by heart.',
     'Repeating the rules helped recruits:', 'memorize them.',
     ['skip the drills.', 'finish faster.', 'avoid the instructor.'],
     'Knowing by heart means memorized.'),
    ('A smartphone battery drains faster in cold weather. Keeping the phone in an inside pocket helps it last longer.',
     'To save battery in cold weather, you should:', 'keep the phone warm near your body.',
     ['turn the screen brighter.', 'charge it outdoors.', 'use it more often.'],
     'The inside pocket keeps the phone warm.'),
    ('The novel opens with a storm at sea. By the second chapter, the crew reaches a strange island.',
     'The story begins:', 'with a storm during a voyage.',
     ['on a strange island.', 'in a quiet harbor town.', 'after the crew returns home.'],
     'The opening scene is the storm at sea.'),
    ('Farmers rotate crops to keep soil healthy. Planting beans one year returns nitrogen that corn used the year before.',
     'Crop rotation helps soil by:', 'replacing nutrients like nitrogen.',
     ['using more fertilizer.', 'keeping fields empty.', 'attracting more insects.'],
     'Beans returning nitrogen is the example given.'),
    ('The advertisement claimed the shoes made runners faster. No test results were shown to support the claim.',
     'The author suggests the claim:', 'lacks proof.',
     ['was proven by tests.', 'is true for all runners.', 'came from a doctor.'],
     'No test results means the claim is unsupported.'),
    ('A compass works poorly near large metal objects. The needle may point toward the metal instead of north.',
     'Near metal, a compass needle may:', 'point the wrong way.',
     ['spin without stopping.', 'point south always.', 'stop moving at all.'],
     'Pointing at metal instead of north is wrong direction.'),
    ('The town built a levee after the flood of 2010. Since then, high water has not reached the main street.',
     'The levee has:', 'kept floodwater from main street.',
     ['caused more flooding.', 'been removed twice.', 'moved the river.'],
     'High water not reaching the street shows it works.'),
    ('Practice with a metronome improves timing. Musicians start slow, then raise the speed as accuracy grows.',
     'Musicians raise speed only after:', 'accuracy improves at slow speed.',
     ['buying a new instrument.', 'memorizing the piece fully.', 'playing in public.'],
     'Speed rises as accuracy grows, in that order.'),
    ('The report blamed the accident on worn brakes. Inspectors found the pads thinner than the safety limit.',
     'The accident was blamed on:', 'brake pads worn too thin.',
     ['a wet road surface.', 'driver fatigue.', 'a broken headlight.'],
     'Thin pads below the limit are the cause named.'),
    ('Honey never spoils if kept sealed and dry. Archaeologists found edible honey in ancient tombs.',
     'The main idea is:', 'Sealed honey can last for ages.',
     ['Tombs are good places for food.', 'Honey must be refrigerated.', 'Ancient people ate only honey.'],
     'Edible ancient honey proves the long life.'),
    ('The workshop requires safety glasses at all times. Anyone without them must leave the work area.',
     'Workers without safety glasses must:', 'leave the work area.',
     ['borrow tools instead.', 'work only at night.', 'sign a form and stay.'],
     'Leaving is the stated rule.'),
    ('A young tree needs water deep at its roots. Light daily sprinkling keeps roots near the surface, where they dry out.',
     'Deep watering is better because:', 'it encourages roots to grow down.',
     ['it uses less water overall.', 'sprinkling harms leaves.', 'roots dislike surface soil.'],
     'Surface roots drying out is the problem avoided.'),
    ('The ferry crew announced a 15-minute delay. Passengers were offered coffee while they waited on deck.',
     'Passengers were given coffee because:', 'they had to wait during a delay.',
     ['the ferry had no seats.', 'coffee is always free.', 'the trip was cancelled.'],
     'Coffee during the wait follows the delay announcement.'),
    ('Volunteers planted 200 trees along the riverbank. The roots will hold soil and shade the water for fish.',
     'The trees will help by:', 'holding soil and shading the water.',
     ['blocking the river flow.', 'feeding the volunteers.', 'marking the town border.'],
     'Roots holding soil and shade are both named.'),
    ('The instructions warned against mixing the two cleaners. Together they release a gas that harms lungs.',
     'Mixing the cleaners is dangerous because:', 'it creates a harmful gas.',
     ['it stains surfaces.', 'it wastes both products.', 'it smells unpleasant.'],
     'Gas harming lungs is the danger stated.'),
  ];
  return [
    for (final (passage, ask, correct, wrong, why) in items)
      Q('Paragraph', 'Read: "$passage" $ask', [correct, ...wrong], 0,
          '$why The other choices are not supported by the passage.'),
  ];
}

/// Ratio shares, drawn from a pool instead of typed out one by one.
///
/// These eight items used to be hand-written, and in every one of them the first
/// squad's share sat second smallest of the four numbers on screen, because the
/// wrong values were always the other squad's share, one part, or the whole
/// delivery: values that fall on the same side of the answer every time. The pool
/// below carries wrong values on both sides, and the draw decides how many fall
/// below, so the answer's rank moves with the stem instead of with the family.
List<Q> _ratioShare() {
  final out = <Q>[];
  for (var i = 0; i < 8; i++) {
    final a = 2 + (i % 4);
    final b = a + 1 + (i % 3);
    final unit = 2 + (i % 5);
    final total = (a + b) * unit;
    final answer = a * unit;
    out.add(labelledQ(
      'Arithmetic',
      'Two squads share $total supply kits in the ratio $a:$b. '
          'How many kits does the first squad get?',
      answer,
      [
        (b * unit, '${b * unit} is the second squad\'s share.'),
        (unit, '$unit is one part, not the first squad\'s share.'),
        (total, '$total is the whole delivery, left undivided.'),
        (answer + unit, '${answer + unit} gives the first squad one part too many.'),
        (answer - unit, '${answer - unit} gives it one part too few.'),
        (a + b, '${a + b} adds the two ratio terms and stops there.'),
      ],
      '',
      lead: 'Total parts = $a + $b = ${a + b}; one part = $total / ${a + b} = '
          '$unit; first squad = $a x $unit = $answer.',
    ));
  }
  return out;
}

/// Linear equations, drawn from a pool instead of typed out one by one.
///
/// The eight hand-written items always offered the answer with its neighbours:
/// x-1, x, x+1, x+2, so the solution was the second smallest number every time and
/// a reader could find it without solving anything. The pool below carries wrong
/// values on both sides and names the mistake each one makes, and the draw decides
/// the rank.
List<Q> _solveForX() {
  final out = <Q>[];
  for (var i = 0; i < 8; i++) {
    final a = 2 + (i % 4);
    final x = 6 + (i % 8);
    final b = 3 + (i % 5) * 2;
    final c = a * x + b;
    out.add(labelledQ(
      'Math',
      'What is x if ${a}x + $b = $c?',
      x,
      [
        (x + 1, '${x + 1} is one more than the solution.'),
        (x - 1, '${x - 1} is one less than the solution.'),
        (x - a, '${x - a} subtracts the coefficient instead of the constant.'),
        (x - 2, '${x - 2} is two less than the solution.'),
        (x ~/ 2, '${x ~/ 2} halves the solution instead of checking it.'),
        (c - b, '${c - b} subtracts $b and never divides by $a.'),
        (c + b, '${c + b} adds $b instead of subtracting it.'),
        (x + a, '${x + a} adds the coefficient to the solution.'),
        (c, '$c is the right-hand side, not the solution.'),
      ],
      '',
      lead: 'Subtract $b: ${a}x = ${c - b}; divide by $a: x = $x.',
    ));
  }
  return out;
}

/// Every question in this expansion, grouped by section.
/// Damaged crates, drawn from a pool instead of typed out one by one.
///
/// The ten hand-written items always put the damaged count second smallest, because
/// the wrong values were the undamaged count, the percentage and the whole depot,
/// which all sit on the same side of the answer. The pool below has values on both
/// sides, each labelled with the mistake it represents.
List<Q> _damagedCrates() {
  final out = <Q>[];
  for (var i = 0; i < 10; i++) {
    final crates = 120 + i * 20;
    final pct = 15 + (i % 6) * 5;
    final answer = crates * pct ~/ 100;
    out.add(labelledQ(
      'Arithmetic',
      'A supply depot has $crates crates and $pct% are damaged. '
          'How many are damaged?',
      answer,
      [
        (answer + pct, '${answer + pct} adds the percentage to the count.'),
        (answer - pct, '${answer - pct} subtracts the percentage from it.'),
        (answer ~/ 2, '${answer ~/ 2} is half the damaged count.'),
        (crates ~/ 10,
            '${crates ~/ 10} is ten percent of the depot, not $pct percent.'),
        (crates - answer, '${crates - answer} is the number left undamaged.'),
        (crates, '$crates is the whole depot.'),
      ],
      '',
      lead: '$pct% of $crates = $pct/100 x $crates = $answer.',
    ));
  }
  return out;
}

/// Rectangle perimeters, drawn from a pool instead of typed out one by one.
///
/// The six hand-written items offered the perimeter beside area values and other
/// larger numbers, which left the perimeter the smallest number on screen in every
/// one of them. The pool below carries values on both sides of it.
List<Q> _rectanglePerimeter() {
  final out = <Q>[];
  const things = ['a rectangular lot', 'a rectangular room', 'a rectangular field',
                  'a rectangular yard', 'a rectangular deck', 'a rectangular garden'];
  for (var i = 0; i < 6; i++) {
    final l = 12 + i * 4;
    final w = 5 + i * 3;
    final p = 2 * (l + w);
    out.add(labelledQ(
      'Math',
      'What is the perimeter, in feet, of ${things[i]} $l ft long and $w ft wide?',
      p,
      [
        (l * w, '${l * w} is the area, not the perimeter.'),
        (l + w, '${l + w} is half the perimeter.'),
        (2 * l + w, '${2 * l + w} doubles only one of the sides.'),
        (p + 2, '${p + 2} is two feet over.'),
        (p - 2, '${p - 2} is two feet short.'),
        (2 * (l - w), '${2 * (l - w)} doubles the difference between the sides.'),
      ],
      '',
      lead: 'Perimeter = 2 x ($l + $w) = 2 x ${l + w} = $p.',
    ));
  }
  return out;
}

/// "1 hour", not "1 hours": a wrong value of one is common in this family.
String _hours(num v) => v == 1 ? '1 hour' : '$v hours';

/// Convoy travel time, drawn from a pool instead of typed out one by one.
///
/// The eight hand-written items offered the hours beside the distance and the
/// speed, which left the answer smallest or second smallest every time. The pool
/// below carries values on both sides, and the subject rotates so the ten draws are
/// not one draw repeated.
List<Q> _convoyTime() {
  final out = <Q>[];
  const subjects = ['A convoy', 'A supply truck', 'A transport', 'A fuel tanker',
                    'A recovery vehicle'];
  const asks = ['How many hours does the drive take?',
                'How long does the trip take, in hours?',
                'How many hours does the run take?',
                'What is the driving time in hours?'];
  for (var i = 0; i < 8; i++) {
    final speed = 40 + (i % 5) * 10;
    final hours = 3 + (i % 4);
    final miles = speed * hours;
    out.add(labelledQ(
      'Arithmetic',
      '${subjects[i % subjects.length]} covers $miles miles at a steady $speed mph. '
          '${asks[i % asks.length]}',
      hours,
      [
        (miles, '$miles is the distance, not the hours.'),
        (speed, '$speed is the speed, not the hours.'),
        (hours * 2, '${hours * 2} hours doubles the answer.'),
        (hours + 1, '${hours + 1} hours is one hour over.'),
        (hours - 1, '${hours - 1} hours is one hour short.'),
        (hours - 2, '${hours - 2} hours is two hours short.'),
        (miles - speed, '${miles - speed} subtracts the speed from the distance.'),
        (hours ~/ 2, '${hours ~/ 2} hours is half the answer.'),
      ],
      '',
      format: _hours,
      lead: 'Time = distance / speed = $miles / $speed = ${_hours(hours)}.',
    ));
  }
  return out;
}

/// Small powers, drawn from a pool instead of typed out one by one.
///
/// The six hand-written items offered the answer beside two values above it, so it
/// came out second smallest every time. The pool below carries the two mistakes
/// people actually make with a power - multiplying the base by the exponent, and
/// taking the exponent one too high or too low - and the draw decides the rank.
List<Q> _powers() {
  final out = <Q>[];
  const asks = [
    'What is #BASE#^#EXP#?',
    'What does #BASE#^#EXP# equal?',
    'Evaluate #BASE#^#EXP#:',
    '#BASE# raised to the power #EXP# is:',
    'What is the value of #BASE#^#EXP#?',
  ];
  for (var i = 0; i < 6; i++) {
    final base = 3 + (i % 4);
    final exp = 2 + (i % 2);
    var answer = 1;
    for (var k = 0; k < exp; k++) {
      answer *= base;
    }
    var below = 1;
    for (var k = 0; k < exp - 1; k++) {
      below *= base;
    }
    final above = answer * base;
    out.add(labelledQ(
      'Math',
      asks[i % asks.length]
          .replaceAll('#BASE#', '$base')
          .replaceAll('#EXP#', '$exp'),
      answer,
      [
        (base * exp, '${base * exp} multiplies $base by $exp instead of raising it.'),
        (below, '$below is $base to the power of ${exp - 1}.'),
        (above, '$above is $base to the power of ${exp + 1}.'),
        (answer + base, '${answer + base} is one more $base.'),
        (answer - base, '${answer - base} is one $base short.'),
        (base + exp, '${base + exp} adds the base and the exponent.'),
      ],
      '',
      lead: '$base^$exp = '
          '${[for (var k = 0; k < exp; k++) '$base'].join(' x ')} = $answer.',
    ));
  }
  return out;
}

/// Rectangle area and circle area, drawn from pools instead of typed out.
///
/// Both families offered the answer with the perimeter and a doubled value beside
/// it, which left the answer at one rank in every item. The pools carry the mistakes
/// people make with these two formulas - using the perimeter instead of the area,
/// forgetting to square the radius, using the diameter - on both sides of the answer.
List<Q> _rectangleArea() {
  final out = <Q>[];
  const things = ['a rectangular field', 'a rectangular yard', 'a rectangular lot',
                  'a rectangular floor', 'a rectangular court', 'a rectangular plot'];
  for (var i = 0; i < 6; i++) {
    final l = 14 + i * 5;
    final w = 6 + i * 2;
    final area = l * w;
    out.add(labelledQ(
      'Math',
      'What is the area, in square feet, of ${things[i]} $l ft long and $w ft wide?',
      area,
      [
        (2 * (l + w), '${2 * (l + w)} is the perimeter, not the area.'),
        (l + w, '${l + w} adds the sides instead of multiplying them.'),
        (area + l, '${area + l} is one length over.'),
        (area - w, '${area - w} is one width short.'),
        (l * w ~/ 2, '${l * w ~/ 2} is half the area.'),
        (l * w * 2, '${l * w * 2} doubles the area.'),
      ],
      '',
      lead: 'Area = length x width = $l x $w = $area.',
    ));
  }
  return out;
}

List<Q> _circleArea() {
  final out = <Q>[];
  const asks = [
    'A circle has a radius of #R#. What is its area divided by pi?',
    'What is the area of a circle with radius #R#, divided by pi?',
    'A circle of radius #R# has an area of how many pi?',
    'Dividing the area of a circle of radius #R# by pi gives:',
  ];
  for (var i = 0; i < 4; i++) {
    final r = 2 + i;
    final area = r * r;
    out.add(labelledQ(
      'Math',
      asks[i % asks.length].replaceAll('#R#', '$r'),
      area,
      [
        (2 * r, '${2 * r} is the diameter, not the area over pi.'),
        (r, '$r is the radius, not its square.'),
        (area + r, '${area + r} is one radius over.'),
        (area - r, '${area - r} is one radius short.'),
        (4 * r * r, '${4 * r * r} uses the diameter squared, which is four times the area.'),
        (area * 2, '${area * 2} doubles the area over pi.'),
      ],
      '',
      lead: 'Area = pi x r^2, so area / pi = $r^2 = $area.',
    ));
  }
  return out;
}

/// Hypotenuses of right triangles, drawn from a pool instead of typed out.
///
/// The five hand-written items offered the hypotenuse beside a leg and two values
/// just above it, so it was second smallest every time. The pool carries the two
/// mistakes this formula invites - adding the legs instead of squaring them, and
/// stopping at the square of the hypotenuse - on both sides of the answer.
List<Q> _hypotenuse() {
  final out = <Q>[];
  const triples = [(3, 4, 5), (6, 8, 10), (5, 12, 13), (9, 12, 15), (8, 15, 17)];
  const asks = [
    'A right triangle has legs of #A# and #B#. What is the length of the hypotenuse?',
    'A right triangle has legs #A# and #B# long. How long is the hypotenuse?',
    'What is the hypotenuse of a right triangle with legs #A# and #B#?',
    'The legs of a right triangle are #A# and #B#. The hypotenuse is:',
    'A right triangle measures #A# by #B# along its legs. What is the hypotenuse?',
  ];
  for (var i = 0; i < 5; i++) {
    final (a, b, c) = triples[i];
    out.add(labelledQ(
      'Math',
      asks[i % asks.length].replaceAll('#A#', '$a').replaceAll('#B#', '$b'),
      c,
      [
        (a + b, '${a + b} adds the legs instead of squaring them.'),
        (b, '$b is the longer leg, not the hypotenuse.'),
        (a * b, '${a * b} multiplies the legs, which is twice the area.'),
        (c + 1, '${c + 1} is one over.'),
        (c - 1, '${c - 1} is one short.'),
        (c + 2, '${c + 2} is two over.'),
      ],
      '',
      lead: 'c = sqrt($a^2 + $b^2) = sqrt(${a * a} + ${b * b}) = sqrt(${a * a + b * b}) = $c.',
    ));
  }
  return out;
}

/// Order of operations, drawn from a pool instead of typed out one by one.
///
/// The six hand-written items offered the answer beside values just above it, so it
/// came out second smallest every time. The pool carries the mistakes the order of
/// operations invites - adding before multiplying, dropping the subtraction, and
/// distributing the multiplier over only one term - on both sides of the answer.
List<Q> _orderOfOperations() {
  final out = <Q>[];
  const asks = [
    'What is the value of #A#(#B# + #C#) - #D#?',
    'Evaluate #A#(#B# + #C#) - #D#:',
    'Simplify #A#(#B# + #C#) - #D#:',
    'The value of #A#(#B# + #C#) - #D# is:',
    'Work out #A#(#B# + #C#) - #D#:',
    'What does #A#(#B# + #C#) - #D# come to?',
  ];
  for (var i = 0; i < 6; i++) {
    final a = 4 + (i % 3);
    final b = 5 + i;
    final c = 2 + (i % 4);
    final d = 3 + (i % 3);
    final inner = b + c;
    final answer = a * inner - d;
    out.add(labelledQ(
      'Math',
      asks[i % asks.length]
          .replaceAll('#A#', '$a')
          .replaceAll('#B#', '$b')
          .replaceAll('#C#', '$c')
          .replaceAll('#D#', '$d'),
      answer,
      [
        (a * b + c - d, '${a * b + c - d} multiplies only the first term inside the brackets.'),
        (a * inner, '${a * inner} never subtracts $d.'),
        (inner - d,
            '${inner - d} subtracts $d from $inner and drops the multiplier $a.'),
        (a * inner + d, '${a * inner + d} adds $d instead of subtracting it.'),
        (answer + 2, '${answer + 2} is two over.'),
        (answer - 2, '${answer - 2} is two short.'),
      ],
      '',
      lead: '$b + $c = $inner; $a x $inner = ${a * inner}; minus $d = $answer.',
    ));
  }
  return out;
}

final List<Q> moreBank = [
  ..._arith2(),
  ..._orderOfOperations(),
  ..._hypotenuse(),
  ..._rectangleArea(),
  ..._circleArea(),
  ..._powers(),
  ..._convoyTime(),
  ..._solveForX(),
  ..._ratioShare(),
  ..._damagedCrates(),
  ..._rectanglePerimeter(),
  ..._math2(),
  ..._wordContext(),
  ..._facts('Word knowledge', _wordFacts2, '{term} most nearly means:'),
  ..._paragraphs2(),
  ..._facts('Science', _scienceFacts2, 'Which best describes {term}?'),
  ..._facts('Mechanical', _mechanicalFacts2, 'Which best describes {term}?'),
  ..._mechanicalComputed(),
  ..._facts('Electronics', _electronicsFacts2, 'Which best describes {term}?'),
  ..._electronicsComputed(),
  ..._facts('Auto', _autoFacts2, 'Which best describes {term}?'),
  ..._facts('Shop', _shopFacts, 'Which best describes {term}?'),
];
