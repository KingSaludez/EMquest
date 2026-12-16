import '../models/models.dart';
import 'quest_content.dart';

/// Built-in electromagnetism curriculum, seeded on first launch.
/// Teachers can enable/disable these and add their own material.

const List<Lesson> kLegacyLessons = [
  Lesson(
    id: 'lesson-charge',
    title: 'Electric Charge',
    emoji: '⚡',
    assessmentId: 'asm-charge',
    sections: [
      LessonSection(
        heading: 'What Is Charge?',
        body:
            'Charge is a basic property of matter. Protons carry positive charge, '
            'electrons carry negative charge, and neutrons carry none. Like charges '
            'repel each other; unlike charges attract. Charge is measured in '
            'coulombs (C), and the smallest free unit is the charge of one electron '
            '(about −1.6 × 10⁻¹⁹ C).',
      ),
      LessonSection(
        heading: "Coulomb's Law",
        body:
            'The force between two point charges grows with each charge and shrinks '
            'with distance: F = k·q₁q₂/r², where k ≈ 8.99 × 10⁹ N·m²/C². Doubling the '
            'distance between the charges makes the force one quarter as strong — '
            'the inverse-square law at work.',
      ),
      LessonSection(
        heading: 'Charge in the Real World',
        body:
            'Rub a balloon on your hair and it steals electrons, becoming negative '
            'enough to stick to a wall. On a much larger scale, charge separation '
            'inside storm clouds drives lightning — a giant spark across the air.',
      ),
    ],
  ),
  Lesson(
    id: 'lesson-fields',
    title: 'Electric Fields',
    emoji: '🌩️',
    assessmentId: 'asm-fields',
    sections: [
      LessonSection(
        heading: 'The Field Concept',
        body:
            'An electric field is the region around a charged object where other '
            'charges feel a force. By convention, field direction is the direction '
            'of the force on a small positive test charge — so field lines point '
            'away from positive charges and toward negative ones.',
      ),
      LessonSection(
        heading: 'Reading Field Lines',
        body:
            'Field lines never cross. Where lines are close together the field is '
            'strong; where they spread apart it is weak. Lines begin on positive '
            'charges and end on negative charges.',
      ),
      LessonSection(
        heading: 'Uniform Fields',
        body:
            'Two parallel charged plates create a nearly uniform field between them. '
            'Electrons fired into such a field bend upward like a ball arcing through '
            'the air — the principle behind old cathode-ray tube screens.',
      ),
    ],
  ),
  Lesson(
    id: 'lesson-circuits',
    title: 'Current, Voltage & Resistance',
    emoji: '💡',
    assessmentId: 'asm-circuits',
    sections: [
      LessonSection(
        heading: "Ohm's Law",
        body:
            'Voltage (V) drives current (I) through resistance (R): V = I·R. Voltage '
            'is measured in volts, current in amperes (A), and resistance in ohms (Ω). '
            'A 12 V battery pushing 3 A through a resistor means that resistor is 4 Ω.',
      ),
      LessonSection(
        heading: 'What Shapes Resistance',
        body:
            'A longer wire has more resistance; a thicker wire has less. The material '
            'matters too — copper conducts far better than nichrome — and resistance '
            'rises as the wire gets hotter.',
      ),
      LessonSection(
        heading: 'Power and Energy',
        body:
            'Electrical power is P = V·I = I²R. That is why a thick heating element '
            'glows red: high current through resistance turns electrical energy into '
            'heat and light at a rapid rate.',
      ),
    ],
  ),
  Lesson(
    id: 'lesson-magnetism',
    title: 'Magnetism & Induction',
    emoji: '🧲',
    assessmentId: 'asm-magnetism',
    sections: [
      LessonSection(
        heading: 'Magnetic Fields',
        body:
            'Magnets have north and south poles; field lines run from north to south '
            'outside the magnet. A current-carrying wire makes circular field lines '
            'around it — point your right thumb along the conventional current and '
            'your fingers curl in the direction of the field (right-hand grip rule). '
            'A tightly wound solenoid produces a field almost identical to a bar magnet.',
      ),
      LessonSection(
        heading: 'Electromagnetic Induction',
        body:
            'Michael Faraday discovered that a changing magnetic flux through a coil '
            'induces an emf. Move a magnet into a coil faster, or use more turns, and '
            'the induced emf grows. Lenz’s law tells us the induced current always '
            'opposes the change that created it — energy is never free.',
      ),
      LessonSection(
        heading: 'Transformers and Everyday EM',
        body:
            'Transformers use induction to step AC voltage up or down: Vₚ/Vₛ = Nₚ/Nₛ. '
            'They only work with changing current, not steady DC. The same principles '
            'power generators, electric motors, induction cooktops, and wireless '
            'charging pads.',
      ),
    ],
  ),
];

const List<Assessment> kLegacyAssessments = [
  Assessment(
    id: 'asm-charge',
    title: 'Electric Charge Check',
    questions: [
      QuizQuestion(
        question: 'What is the SI unit of electric charge?',
        options: ['Volt', 'Ampere', 'Coulomb', 'Ohm'],
        correctIndex: 2,
      ),
      QuizQuestion(
        question: 'Two positive charges placed near each other will…',
        options: ['Attract', 'Repel', 'Do nothing', 'Reverse polarity'],
        correctIndex: 1,
      ),
      QuizQuestion(
        question: "According to Coulomb's law, doubling the distance between two charges changes the force by a factor of…",
        options: ['2', '4', '½', '¼'],
        correctIndex: 3,
      ),
      QuizQuestion(
        question: 'The charge of a proton is…',
        options: ['−1.6 × 10⁻¹⁹ C', '+1.6 × 10⁻¹⁹ C', 'Zero', '+1 C'],
        correctIndex: 1,
      ),
      QuizQuestion(
        question:
            'A glass rod becomes positive after rubbing with silk because it…',
        options: [
          'Gains protons',
          'Loses electrons',
          'Gains neutrons',
          'Gains atoms',
        ],
        correctIndex: 1,
      ),
    ],
  ),
  Assessment(
    id: 'asm-fields',
    title: 'Electric Fields Check',
    questions: [
      QuizQuestion(
        question: 'Electric field direction is defined by the force on…',
        options: [
          'An electron',
          'A proton',
          'A negative test charge',
          'A positive test charge',
        ],
        correctIndex: 3,
      ),
      QuizQuestion(
        question: 'Field lines around an isolated positive charge point…',
        options: ['Inward', 'Outward', 'In circles', 'Parallel to the ground'],
        correctIndex: 1,
      ),
      QuizQuestion(
        question: 'Electric field lines…',
        options: [
          'Can cross each other',
          'End in empty space',
          'Start on positive charges and end on negative ones',
          'Are always straight',
        ],
        correctIndex: 2,
      ),
      QuizQuestion(
        question:
            'An electron between the plates of a uniform field feels a force…',
        options: [
          'Of zero magnitude',
          'Along the field direction',
          'Opposite to the field direction',
          'Only near the edges',
        ],
        correctIndex: 2,
      ),
      QuizQuestion(
        question: 'The electric field is strongest where the field lines are…',
        options: ['Densest', 'Sparsest', 'Longest', 'Curved'],
        correctIndex: 0,
      ),
    ],
  ),
  Assessment(
    id: 'asm-circuits',
    title: "Ohm's Law Check",
    questions: [
      QuizQuestion(
        question: "Which formula states Ohm's law?",
        options: ['V = I·R', 'I = V·R', 'R = V·I', 'V = I / R'],
        correctIndex: 0,
      ),
      QuizQuestion(
        question: 'The SI unit of resistance is the…',
        options: ['Volt', 'Ampere', 'Ohm', 'Watt'],
        correctIndex: 2,
      ),
      QuizQuestion(
        question: 'A 12 V battery drives a current of 3 A through a resistor. Its resistance is…',
        options: ['4 Ω', '36 Ω', '9 Ω', '0.25 Ω'],
        correctIndex: 0,
      ),
      QuizQuestion(
        question:
            'Doubling the voltage across a fixed resistor will double the…',
        options: ['Resistance', 'Current', 'Charge stored', 'Resistivity'],
        correctIndex: 1,
      ),
      QuizQuestion(
        question: 'A 2 Ω resistor carries 4 A. The power it dissipates is…',
        options: ['8 W', '16 W', '2 W', '32 W'],
        correctIndex: 1,
      ),
    ],
  ),
  Assessment(
    id: 'asm-magnetism',
    title: 'Magnetism & Induction Check',
    questions: [
      QuizQuestion(
        question: 'The SI unit of magnetic field strength is the…',
        options: ['Tesla', 'Henry', 'Coulomb', 'Watt'],
        correctIndex: 0,
      ),
      QuizQuestion(
        question:
            'The field inside a current-carrying solenoid resembles that of a…',
        options: [
          'Bar magnet',
          'Circular loop only',
          'Point charge',
          'Static wire',
        ],
        correctIndex: 0,
      ),
      QuizQuestion(
        question: 'In the right-hand grip rule, your thumb points along…',
        options: [
          'The north pole',
          'The conventional current',
          'Electron flow',
          'The core axis only',
        ],
        correctIndex: 1,
      ),
      QuizQuestion(
        question: 'Electromagnetic induction was discovered by…',
        options: ['Ohm', 'Faraday', 'Maxwell', 'Coulomb'],
        correctIndex: 1,
      ),
      QuizQuestion(
        question: "Lenz's law states that an induced current…",
        options: [
          'Increases the change in flux',
          'Opposes the change that produced it',
          'Flows independently of the change',
          'Always flows clockwise',
        ],
        correctIndex: 1,
      ),
      QuizQuestion(
        question: 'A transformer operates only with…',
        options: [
          'DC current',
          'AC current',
          'Either DC or AC',
          'Static charge',
        ],
        correctIndex: 1,
      ),
    ],
  ),
  Assessment(
    id: 'asm-grand',
    title: 'EM Grand Quiz',
    questions: [
      QuizQuestion(
        question: 'The SI unit of electric current is the…',
        options: ['Volt', 'Ampere', 'Coulomb', 'Tesla'],
        correctIndex: 1,
      ),
      QuizQuestion(
        question: 'Two charges feel force F at distance r. At distance 3r the force is…',
        options: ['3F', 'F/3', '9F', 'F/9'],
        correctIndex: 3,
      ),
      QuizQuestion(
        question: 'A material that lets charge flow easily is called a…',
        options: ['Insulator', 'Conductor', 'Dielectric', 'Superconductor'],
        correctIndex: 1,
      ),
      QuizQuestion(
        question:
            'If both current and resistance double, the power P = I²R becomes…',
        options: ['2P', '4P', '8P', '16P'],
        correctIndex: 2,
      ),
      QuizQuestion(
        question:
            'The induced emf in a coil increases when the magnet is moved…',
        options: [
          'Slower',
          'Faster',
          'Held still',
          'Perpendicular to the coil and held still',
        ],
        correctIndex: 1,
      ),
      QuizQuestion(
        question:
            'The magnetic field around a straight current-carrying wire forms…',
        options: [
          'Straight parallel lines',
          'Concentric circles',
          'A spiral',
          'No field',
        ],
        correctIndex: 1,
      ),
    ],
  ),
];

const List<Challenge> kChallenges = [
  Challenge(
    id: 'chal-units',
    title: 'Speed Drill: Units',
    description:
        'Match each quantity to its SI unit before the clock beats you.',
    difficulty: 1,
    questions: [
      QuizQuestion(
        question: 'Unit of electric charge?',
        options: ['Coulomb', 'Volt', 'Ampere', 'Ohm'],
        correctIndex: 0,
      ),
      QuizQuestion(
        question: 'Unit of electric current?',
        options: ['Watt', 'Tesla', 'Ampere', 'Henry'],
        correctIndex: 2,
      ),
      QuizQuestion(
        question: 'Unit of magnetic field strength?',
        options: ['Weber', 'Tesla', 'Gauss', 'Joule'],
        correctIndex: 1,
      ),
    ],
  ),
  Challenge(
    id: 'chal-coulomb',
    title: "Coulomb's Law Sprint",
    description: 'Quick ratio problems with the inverse-square law.',
    difficulty: 2,
    questions: [
      QuizQuestion(
        question: 'Distance doubles — force becomes…',
        options: ['Double', 'Half', 'A quarter', 'Four times'],
        correctIndex: 2,
      ),
      QuizQuestion(
        question: 'One charge doubles — force becomes…',
        options: ['Half', 'Double', 'Quadruple', 'Unchanged'],
        correctIndex: 1,
      ),
      QuizQuestion(
        question: 'Force between unlike charges is…',
        options: ['Repulsive', 'Attractive', 'Zero', 'Infinite'],
        correctIndex: 1,
      ),
    ],
  ),
  Challenge(
    id: 'chal-circuits',
    title: 'Circuit Quick-Fire',
    description: 'Rapid V = I·R computations under pressure.',
    difficulty: 2,
    questions: [
      QuizQuestion(
        question: '6 V across 3 Ω gives current…',
        options: ['0.5 A', '2 A', '9 A', '18 A'],
        correctIndex: 1,
      ),
      QuizQuestion(
        question: '4 A through 5 Ω drops…',
        options: ['1.25 V', '9 V', '20 V', '1.2 V'],
        correctIndex: 2,
      ),
      QuizQuestion(
        question: 'A 10 V supply drives 2 A — resistance is…',
        options: ['20 Ω', '5 Ω', '0.2 Ω', '12 Ω'],
        correctIndex: 1,
      ),
    ],
  ),
  Challenge(
    id: 'chal-faraday',
    title: "Faraday's Challenge",
    description: 'Induction, Lenz, and transformers — advanced drill.',
    difficulty: 3,
    questions: [
      QuizQuestion(
        question: 'More coil turns mean…',
        options: [
          'Less induced emf',
          'More induced emf',
          'No change',
          'Reverse current only',
        ],
        correctIndex: 1,
      ),
      QuizQuestion(
        question: "Lenz's law is a consequence of…",
        options: [
          "Coulomb's law",
          'Conservation of energy',
          "Ohm's law",
          'Superposition',
        ],
        correctIndex: 1,
      ),
      QuizQuestion(
        question: 'A step-up transformer has more turns on the…',
        options: [
          'Primary coil',
          'Secondary coil',
          'Both equally',
          'Iron core',
        ],
        correctIndex: 1,
      ),
    ],
  ),
];

/// The full built-in catalogue: legacy EM labs first, then the eight
/// campaign weeks. Appending keeps existing accounts and tests stable.
final List<Lesson> kLessons = List.unmodifiable([
  ...kLegacyLessons,
  ...kQuestLessons,
]);

final List<Assessment> kAssessments = List.unmodifiable([
  ...kLegacyAssessments,
  ...kQuestAssessments,
]);
