import '../models/models.dart';

/// The eight-week EMQuest curriculum, built from the class module.
///
/// Every week keeps the same flow:
///   Learn (lesson) → Explore (guided activity) → Simulate → Play (mission).
const List<Lesson> kQuestLessons = [
  Lesson(
    id: 'quest-w1-lesson',
    title: 'Welcome to the Electromagnetic Spectrum',
    emoji: '🌈',
    assessmentId: 'quest-w1-quiz',
    sections: [
      LessonSection(
        heading: 'What Is Electromagnetic Radiation?',
        body:
            'Electromagnetic radiation is energy that travels through space as '
            'electromagnetic waves. It carries energy from a source to another '
            'location or receiver. Sunlight warming Earth, visible light letting '
            'you see, and radio waves carrying music are all examples.',
      ),
      LessonSection(
        heading: 'The Seven Types',
        body:
            'The electromagnetic spectrum has seven main regions: radio waves, '
            'microwaves, infrared, visible light, ultraviolet (UV) rays, X-rays, '
            'and gamma rays. Radio waves carry communication signals, microwaves '
            'heat food, infrared is felt as heat, visible light is seen by eyes, '
            'UV causes sunburn, X-rays image bones, and gamma rays carry very '
            'high energy.',
      ),
      LessonSection(
        heading: 'One Continuous Family',
        body:
            'The seven types form one continuous spectrum ordered by wavelength '
            'and frequency. Radio waves have the longest wavelengths and lowest '
            'frequencies; gamma rays have the shortest wavelengths and highest '
            'frequencies. In a vacuum, all electromagnetic waves travel at the '
            'speed of light, about 3 × 10⁸ m/s.',
      ),
      LessonSection(
        heading: 'Energy, Not Matter',
        body:
            'Electromagnetic waves are transverse waves made of oscillating '
            'electric and magnetic fields. They transfer energy, not matter. '
            'That is why sunlight can cross space and still warm Earth.',
      ),
    ],
  ),
  Lesson(
    id: 'quest-w2-lesson',
    title: 'How Is Electromagnetic Radiation Produced?',
    emoji: '⚡',
    assessmentId: 'quest-w2-quiz',
    sections: [
      LessonSection(
        heading: 'Charged Particles',
        body:
            'Electric charge is a property of matter. Protons are positively '
            'charged and electrons are negatively charged. Because charged '
            'particles create electric fields, their motion affects the space '
            'around them.',
      ),
      LessonSection(
        heading: 'Vibration Creates Changing Fields',
        body:
            'Vibration is a repeated back-and-forth motion. When electrically '
            'charged particles vibrate, their electric and magnetic fields change '
            'over time. These changing fields propagate outward from the source '
            'as electromagnetic radiation.',
      ),
      LessonSection(
        heading: 'Energy Leaves the Source',
        body:
            'The radiation carries energy away from the vibrating source. A radio '
            'antenna, a glowing lamp, and the Sun all produce electromagnetic '
            'radiation through the motion of charged particles. The stronger the '
            'motion, the more energy the radiation can carry.',
      ),
    ],
  ),
  Lesson(
    id: 'quest-w3-lesson',
    title: 'Meet the Transverse Wave',
    emoji: '🌊',
    assessmentId: 'quest-w3-quiz',
    sections: [
      LessonSection(
        heading: 'A Transverse Wave',
        body:
            'In a transverse wave, the wave oscillates perpendicular to the '
            'direction in which it travels. Shake one end of a rope up and down '
            'and the wave moves sideways while the rope moves up and down. '
            'Electromagnetic radiation is a transverse wave.',
      ),
      LessonSection(
        heading: 'Parts of a Wave',
        body:
            'A crest is the highest point, a trough is the lowest point, and the '
            'equilibrium is the resting middle line. Wavelength is the distance '
            'between corresponding points on successive waves, such as crest to '
            'crest. Amplitude is the maximum displacement from equilibrium.',
      ),
      LessonSection(
        heading: 'Reading a Wave Diagram',
        body:
            'A longer wavelength means fewer cycles fit into the same distance. '
            'Amplitude tells you how tall the wave is, while wavelength tells you '
            'how long one cycle is. Frequency tells you how many cycles pass a '
            'point each second.',
      ),
    ],
  ),
  Lesson(
    id: 'quest-w4-lesson',
    title: 'Inside an Electromagnetic Wave',
    emoji: '🧲',
    assessmentId: 'quest-w4-quiz',
    sections: [
      LessonSection(
        heading: 'Two Fields, One Wave',
        body:
            'An electromagnetic wave has an electric field and a magnetic field. '
            'The electric field describes the electric influence produced by '
            'charges. The magnetic field describes magnetic effects in space. '
            'The two fields travel together as one electromagnetic wave.',
      ),
      LessonSection(
        heading: 'Always Perpendicular',
        body:
            'In a plane electromagnetic wave traveling through free space, the '
            'electric and magnetic fields oscillate perpendicular to each other. '
            'Both fields are also perpendicular to the direction in which the '
            'wave propagates.',
      ),
      LessonSection(
        heading: 'A 3D Picture',
        body:
            'Imagine the wave moving forward. The electric field arrows point up '
            'and down, the magnetic field arrows point left and right, and the '
            'wave travels straight ahead. All three directions are at right '
            'angles to one another.',
      ),
    ],
  ),
  Lesson(
    id: 'quest-w5-lesson',
    title: 'Waves That Travel Through Space',
    emoji: '🚀',
    assessmentId: 'quest-w5-quiz',
    sections: [
      LessonSection(
        heading: 'What Is a Vacuum?',
        body:
            'A vacuum is a region containing no matter, or extremely little '
            'matter compared with ordinary environments. Space between the Sun '
            'and Earth is mostly a vacuum.',
      ),
      LessonSection(
        heading: 'No Medium Needed',
        body:
            'Electromagnetic radiation does not require air, water, or another '
            'material medium to propagate. Sunlight crosses the vacuum of space '
            'and reaches Earth. Sound is different: in ordinary circumstances, '
            'sound needs a material medium such as air or water.',
      ),
      LessonSection(
        heading: 'Through Suitable Materials',
        body:
            'Electromagnetic radiation can also travel through materials that '
            'transmit it. Visible light passes through clear glass. Materials can '
            'transmit, absorb, or reflect different types of radiation. The '
            'result depends on both the radiation and the material.',
      ),
    ],
  ),
  Lesson(
    id: 'quest-w6-lesson',
    title: 'Understanding Wavelength and Frequency',
    emoji: '📏',
    assessmentId: 'quest-w6-quiz',
    sections: [
      LessonSection(
        heading: 'Wavelength (λ)',
        body:
            'Wavelength is the distance between corresponding points on '
            'successive waves, such as crest to crest. It is represented by the '
            'Greek letter lambda (λ). A longer wavelength means the wave repeats '
            'over a greater distance.',
      ),
      LessonSection(
        heading: 'Frequency (Hz)',
        body:
            'Frequency is the number of wave cycles that pass a point each '
            'second. Its unit is the hertz (Hz). A higher frequency means more '
            'cycles pass every second.',
      ),
      LessonSection(
        heading: 'The Inverse Relationship',
        body:
            'When wave speed is constant, wavelength and frequency are inversely '
            'related: v = f × λ. If wavelength increases, frequency decreases. '
            'If wavelength decreases, frequency increases. A shorter wavelength '
            'therefore corresponds to a higher frequency at constant speed.',
      ),
    ],
  ),
  Lesson(
    id: 'quest-w7-lesson',
    title: 'From Source to Receiver',
    emoji: '🔆',
    assessmentId: 'quest-w7-quiz',
    sections: [
      LessonSection(
        heading: 'Sources and Receivers',
        body:
            'A source is an object or device that produces or emits '
            'electromagnetic radiation. Examples include the Sun, lamps, radio '
            'transmitters, and microwave ovens. A receiver is an object or device '
            'that receives the radiation, such as eyes, a radio receiver, a '
            'television, or food absorbing microwave energy.',
      ),
      LessonSection(
        heading: 'Energy on the Move',
        body:
            'Electromagnetic radiation transfers energy from a source to a '
            'receiver. The radiation travels through space or through suitable '
            'materials before reaching the receiver. The source emits, the '
            'radiation travels along a pathway, and the receiver receives or '
            'absorbs the energy.',
      ),
      LessonSection(
        heading: 'Everyday Examples',
        body:
            'The Sun sends radiation through space to Earth. A lamp sends visible '
            'light to your eyes. A TV remote sends infrared radiation to a '
            'television. A microwave oven transfers microwave energy to food. A '
            'radio transmitter sends radio waves to a radio receiver.',
      ),
    ],
  ),
  Lesson(
    id: 'quest-w8-lesson',
    title: 'Build the Complete Model of Electromagnetic Radiation',
    emoji: '🧠',
    assessmentId: 'quest-w8-quiz',
    sections: [
      LessonSection(
        heading: 'Production',
        body:
            'Vibrating electrically charged particles undergo changing motion. '
            'Their changing electric and magnetic fields propagate outward from '
            'the source as electromagnetic radiation.',
      ),
      LessonSection(
        heading: 'Transverse Wave and Fields',
        body:
            'Electromagnetic radiation propagates as a transverse wave. Its basic '
            'properties include wavelength, frequency, amplitude, and direction '
            'of propagation. In a plane wave traveling through free space, the '
            'electric field and magnetic field oscillate perpendicular to one '
            'another and perpendicular to the direction of propagation.',
      ),
      LessonSection(
        heading: 'Energy Transfer and Propagation',
        body:
            'Electromagnetic radiation carries energy away from its source and '
            'can transfer it to a receiver. It does not require a material medium '
            'and can propagate through a vacuum or through suitable materials '
            'that transmit the radiation.',
      ),
      LessonSection(
        heading: 'The Complete Model',
        body:
            'Put it together: vibrating charged particles produce changing '
            'fields; the fields travel as a transverse wave; the wave carries '
            'energy from source to receiver; and it can move through a vacuum or '
            'a suitable material. All five ideas describe one process.',
      ),
    ],
  ),
];

const List<Assessment> kQuestAssessments = [
  Assessment(
    id: 'quest-w1-quiz',
    title: 'Week 1 · EM Spectrum Mission',
    questions: [
      QuizQuestion(
        question: 'What is electromagnetic radiation?',
        options: [
          'A type of living organism',
          'A form of energy that travels as electromagnetic waves',
          'A type of soil',
          'A form of liquid matter',
        ],
        correctIndex: 1,
        explanation:
            'Electromagnetic radiation transfers energy and travels in the form '
            'of electromagnetic waves.',
      ),
      QuizQuestion(
        question:
            'Which of the following is part of the electromagnetic spectrum?',
        options: [
          'Sound waves',
          'Water currents',
          'Radio waves',
          'Ocean tides',
        ],
        correctIndex: 2,
        explanation: 'Radio waves are one of the seven types of EM radiation.',
      ),
      QuizQuestion(
        question:
            'Which type of electromagnetic radiation can human eyes detect?',
        options: ['X-rays', 'Gamma rays', 'Radio waves', 'Visible light'],
        correctIndex: 3,
        explanation:
            'Visible light is the part of the spectrum that human eyes detect.',
      ),
      QuizQuestion(
        question: 'Which type of electromagnetic radiation is commonly used in medical imaging?',
        options: ['Radio waves', 'X-rays', 'Infrared radiation', 'Microwaves'],
        correctIndex: 1,
        explanation:
            'X-rays are used to produce images of structures inside the body.',
      ),
      QuizQuestion(
        question: 'What do all seven types of electromagnetic radiation have in common?',
        options: [
          'They all require air to travel.',
          'They can all be seen by human eyes.',
          'They are all electromagnetic waves that transfer energy.',
          'They are all sound waves.',
        ],
        correctIndex: 2,
        explanation:
            'All seven types belong to the EM spectrum and transfer energy.',
      ),
    ],
  ),
  Assessment(
    id: 'quest-w2-quiz',
    title: 'Week 2 · Charged Particle Mission',
    questions: [
      QuizQuestion(
        question:
            'Which particles are examples of electrically charged particles?',
        options: [
          'Neutrons and photons',
          'Electrons and protons',
          'Atoms and molecules',
          'Sound and water',
        ],
        correctIndex: 1,
        explanation:
            'Electrons and protons have electric charge and are examples of '
            'charged particles.',
      ),
      QuizQuestion(
        question: 'What is vibration?',
        options: [
          'A repeated back-and-forth motion',
          'A permanent change in position',
          'A type of electrical circuit',
          'A form of matter',
        ],
        correctIndex: 0,
        explanation:
            'Vibration is a repeated back-and-forth motion around a resting '
            'position.',
      ),
      QuizQuestion(
        question: 'What can vibrating electrically charged particles produce?',
        options: [
          'A magnetic pole only',
          'Changing electromagnetic fields that propagate as radiation',
          'Only sound waves',
          'Static water',
        ],
        correctIndex: 1,
        explanation:
            'Changing motion of charged particles produces changing electric and '
            'magnetic fields that propagate as electromagnetic radiation.',
      ),
      QuizQuestion(
        question: 'In which direction does electromagnetic radiation propagate from its source?',
        options: [
          'Inward toward the source',
          'Outward from the source',
          'Only downward',
          'Only through wires',
        ],
        correctIndex: 1,
        explanation:
            'Electromagnetic radiation propagates outward from its source.',
      ),
      QuizQuestion(
        question: 'What happens to energy when electromagnetic radiation is produced?',
        options: [
          'It disappears',
          'It is transferred away from its source',
          'It becomes mass',
          'It stops at the source',
        ],
        correctIndex: 1,
        explanation:
            'Electromagnetic radiation carries energy away from its source.',
      ),
    ],
  ),
  Assessment(
    id: 'quest-w3-quiz',
    title: 'Week 3 · Wave Builder Mission',
    questions: [
      QuizQuestion(
        question: 'Which point is the highest point of a transverse wave?',
        options: ['Crest', 'Trough', 'Wavelength', 'Equilibrium'],
        correctIndex: 0,
        explanation: 'The crest is the highest point of the wave.',
      ),
      QuizQuestion(
        question: 'Which point is the lowest point of a transverse wave?',
        options: ['Crest', 'Amplitude', 'Trough', 'Frequency'],
        correctIndex: 2,
        explanation: 'The trough is the lowest point of the wave.',
      ),
      QuizQuestion(
        question: 'What does wavelength measure?',
        options: [
          'Distance between corresponding points on successive waves',
          'The height of the wave only',
          'The number of waves per second',
          'The speed of light',
        ],
        correctIndex: 0,
        explanation:
            'Wavelength is the distance between corresponding points, such as '
            'crest to crest.',
      ),
      QuizQuestion(
        question: 'What is amplitude?',
        options: [
          'The distance between crests',
          'The maximum displacement from equilibrium',
          'The number of cycles per second',
          'The direction of travel',
        ],
        correctIndex: 1,
        explanation:
            'Amplitude is the maximum displacement from the equilibrium '
            'position.',
      ),
      QuizQuestion(
        question: 'In a transverse wave, the oscillation is …',
        options: [
          'Parallel to the direction of propagation',
          'Perpendicular to the direction of propagation',
          'Always circular',
          'Always zero',
        ],
        correctIndex: 1,
        explanation:
            'Transverse-wave oscillation is perpendicular to the direction in '
            'which the wave propagates.',
      ),
    ],
  ),
  Assessment(
    id: 'quest-w4-quiz',
    title: 'Week 4 · Field Finder Mission',
    questions: [
      QuizQuestion(
        question: 'What does an electric field describe?',
        options: [
          'Electric influence produced by electric charges',
          'The mass of an object',
          'The color of light',
          'The temperature of a material',
        ],
        correctIndex: 0,
        explanation:
            'An electric field describes the electric influence produced by '
            'electric charges.',
      ),
      QuizQuestion(
        question: 'What does a magnetic field describe?',
        options: [
          'The speed of sound',
          'Magnetic effects in space',
          'Electric charge only',
          'The color of light',
        ],
        correctIndex: 1,
        explanation: 'A magnetic field describes magnetic effects in space.',
      ),
      QuizQuestion(
        question: 'How do the electric and magnetic fields oscillate in a plane electromagnetic wave?',
        options: [
          'Parallel to each other',
          'Perpendicular to each other',
          'In the same direction as propagation',
          'Only when the wave stops',
        ],
        correctIndex: 1,
        explanation:
            'The electric and magnetic fields oscillate perpendicular to one '
            'another.',
      ),
      QuizQuestion(
        question: 'Both fields are perpendicular to the …',
        options: [
          'Direction of propagation',
          "The source's mass",
          'Screen border',
          "The wave's color",
        ],
        correctIndex: 0,
        explanation:
            'Both field directions are perpendicular to the direction in which '
            'the wave propagates.',
      ),
      QuizQuestion(
        question: 'Which statement about an electromagnetic wave is correct?',
        options: [
          'It has only an electric field.',
          'It has only a magnetic field.',
          'It has both electric and magnetic fields.',
          'Its fields never change.',
        ],
        correctIndex: 2,
        explanation: 'An electromagnetic wave contains both electric and magnetic fields.',
      ),
    ],
  ),
  Assessment(
    id: 'quest-w5-quiz',
    title: 'Week 5 · Vacuum Voyager Mission',
    questions: [
      QuizQuestion(
        question: 'What is a vacuum?',
        options: [
          'A region with no matter or extremely little matter',
          'A region full of air',
          'A type of solid material',
          'A kind of sound wave',
        ],
        correctIndex: 0,
        explanation:
            'A vacuum contains no matter, or extremely little matter compared '
            'with ordinary environments.',
      ),
      QuizQuestion(
        question:
            'Does electromagnetic radiation need a material medium to travel?',
        options: [
          'Yes, always',
          'No, it can travel through a vacuum',
          'Only through solids',
          'Only through water',
        ],
        correctIndex: 1,
        explanation:
            'Electromagnetic radiation can propagate through a vacuum without a '
            'material medium.',
      ),
      QuizQuestion(
        question: 'How does sunlight reach Earth?',
        options: [
          'By traveling through space, which is mostly a vacuum',
          'By traveling only through air',
          'By sound waves',
          'By conduction through the ground',
        ],
        correctIndex: 0,
        explanation:
            'The space between the Sun and Earth is mostly a vacuum, and '
            'sunlight can travel through it without a material medium.',
      ),
      QuizQuestion(
        question: 'How is electromagnetic radiation different from sound?',
        options: [
          'EM radiation can travel through a vacuum; sound requires a material medium.',
          'Sound can travel through a vacuum; EM radiation cannot.',
          'They are exactly the same.',
          'Both require water.',
        ],
        correctIndex: 0,
        explanation:
            'Electromagnetic radiation does not require a material medium; sound '
            'propagates through vibrations in a material medium.',
      ),
      QuizQuestion(
        question:
            'What can happen when electromagnetic radiation meets a material?',
        options: [
          'It always passes through unchanged.',
          'It may be transmitted, absorbed, or reflected.',
          'It always turns into sound.',
          'It always stops instantly.',
        ],
        correctIndex: 1,
        explanation:
            'Materials differ in how they transmit, absorb, or reflect different '
            'types of electromagnetic radiation.',
      ),
    ],
  ),
  Assessment(
    id: 'quest-w6-quiz',
    title: 'Week 6 · Wave Mechanic Mission',
    questions: [
      QuizQuestion(
        question: 'What does wavelength measure?',
        options: [
          'The distance between corresponding points on successive waves',
          'The mass of the source',
          'The color of the wave',
          'The temperature of the environment',
        ],
        correctIndex: 0,
        explanation:
            'Wavelength is the distance between corresponding points, such as '
            'crest to crest.',
      ),
      QuizQuestion(
        question: 'What does frequency measure?',
        options: [
          'The height of the crest only',
          'The number of wave cycles passing a point each second',
          'The distance between two objects',
          'The mass of the wave',
        ],
        correctIndex: 1,
        explanation:
            'Frequency describes how many cycles pass a point each second. Its '
            'unit is the hertz (Hz).',
      ),
      QuizQuestion(
        question:
            'When wave speed is constant and wavelength increases, frequency …',
        options: [
          'Decreases',
          'Increases',
          'Must remain the same',
          'Becomes zero',
        ],
        correctIndex: 0,
        explanation:
            'Wavelength and frequency are inversely related when wave speed is '
            'constant.',
      ),
      QuizQuestion(
        question:
            'When wave speed is constant and wavelength decreases, frequency …',
        options: ['Decreases', 'Increases', 'Disappears', 'Becomes unrelated'],
        correctIndex: 1,
        explanation:
            'A shorter wavelength corresponds to a higher frequency when wave '
            'speed is constant.',
      ),
      QuizQuestion(
        question: 'Which equation represents the relationship between wave speed, frequency, and wavelength?',
        options: ['v = f + λ', 'v = f × λ', 'v = f − λ', 'v = f ÷ λ'],
        correctIndex: 1,
        explanation:
            'The equation v = f × λ describes the relationship between wave '
            'speed, frequency, and wavelength.',
      ),
    ],
  ),
  Assessment(
    id: 'quest-w7-quiz',
    title: 'Week 7 · Energy Transfer Mission',
    questions: [
      QuizQuestion(
        question: 'In the example of sunlight reaching Earth, what is the source of electromagnetic radiation?',
        options: ['Earth', 'The Sun', 'The Moon', 'The clouds'],
        correctIndex: 1,
        explanation:
            'The Sun is the source of electromagnetic radiation that travels '
            'through space and reaches Earth.',
      ),
      QuizQuestion(
        question: 'In the example of a lamp helping a person see, what receives the visible light?',
        options: [
          "The person's eyes",
          'The floor',
          'The lamp switch',
          'The wall only',
        ],
        correctIndex: 0,
        explanation:
            'The eyes receive visible light from the lamp, allowing a person to '
            'see.',
      ),
      QuizQuestion(
        question: 'What type of electromagnetic radiation is commonly used by a TV remote?',
        options: [
          'X-rays',
          'Gamma rays',
          'Infrared radiation',
          'Ultraviolet rays',
        ],
        correctIndex: 2,
        explanation:
            'Many TV remotes use infrared radiation to send commands to a '
            'television.',
      ),
      QuizQuestion(
        question: 'How does a microwave oven transfer energy to food?',
        options: [
          'By using sound waves',
          'By using microwaves',
          'By using water currents',
          'By using visible light only',
        ],
        correctIndex: 1,
        explanation: 'Microwaves transfer energy to food and help heat it.',
      ),
      QuizQuestion(
        question: 'Which statement best describes energy transfer by electromagnetic radiation?',
        options: [
          'Energy travels from a source to a receiver through space or suitable materials.',
          'Energy can travel only through solid objects.',
          'Electromagnetic radiation cannot reach a receiver.',
          'Electromagnetic radiation always requires air.',
        ],
        correctIndex: 0,
        explanation:
            'Electromagnetic radiation carries energy from its source to a '
            'receiver through space or suitable materials.',
      ),
    ],
  ),
  Assessment(
    id: 'quest-w8-quiz',
    title: 'Week 8 · Final Mission',
    questions: [
      QuizQuestion(
        question: 'Which process can produce electromagnetic radiation?',
        options: [
          'Freezing water alone',
          'Breaking a rock alone',
          'Vibrating electrically charged particles undergoing changing motion',
          'Mixing soil and sand',
        ],
        correctIndex: 2,
        explanation:
            'Vibrating electrically charged particles can produce electromagnetic '
            'radiation through their changing motion.',
      ),
      QuizQuestion(
        question: 'What type of wave is electromagnetic radiation?',
        options: [
          'Sound wave only',
          'Transverse wave',
          'Water wave only',
          'Longitudinal wave only',
        ],
        correctIndex: 1,
        explanation:
            'Electromagnetic radiation propagates as a transverse wave.',
      ),
      QuizQuestion(
        question: 'What does wavelength measure?',
        options: [
          'The mass of the source',
          'The color of a material',
          'The temperature of a room',
          'The distance between corresponding points on successive waves',
        ],
        correctIndex: 3,
        explanation:
            'Wavelength is the distance between corresponding points, such as '
            'crest to crest.',
      ),
      QuizQuestion(
        question: 'In a plane electromagnetic wave traveling through free space, the electric and magnetic fields are …',
        options: [
          'Always parallel',
          'Identical in direction',
          'Perpendicular to one another',
          'Unrelated to the wave',
        ],
        correctIndex: 2,
        explanation:
            'The electric and magnetic fields oscillate perpendicular to each '
            'other.',
      ),
      QuizQuestion(
        question: 'Both fields are perpendicular to the …',
        options: [
          "The source's mass",
          'Direction of propagation',
          'Screen border',
          "The wave's color",
        ],
        correctIndex: 1,
        explanation:
            'Both field directions are perpendicular to the direction in which '
            'the wave propagates.',
      ),
      QuizQuestion(
        question: 'What does electromagnetic radiation carry from its source?',
        options: ['Energy', 'Soil', 'Solid matter', 'Sound'],
        correctIndex: 0,
        explanation:
            'Electromagnetic radiation carries energy away from its source and '
            'can transfer it to a receiver.',
      ),
      QuizQuestion(
        question: 'Does electromagnetic radiation require a material medium to travel?',
        options: [
          'Yes, always',
          'No, it can travel through a vacuum',
          'Only through solid materials',
          'Only through water',
        ],
        correctIndex: 1,
        explanation:
            'Electromagnetic radiation can propagate through a vacuum without a '
            'material medium.',
      ),
      QuizQuestion(
        question: 'Which statement correctly describes the propagation of electromagnetic radiation?',
        options: [
          'It can travel through a vacuum and through suitable materials that transmit it.',
          'It always requires air.',
          'It can travel only through solid materials.',
          'It cannot travel through space.',
        ],
        correctIndex: 0,
        explanation:
            'Electromagnetic radiation does not require a material medium and can '
            'also travel through materials that transmit it.',
      ),
    ],
  ),
];

const List<QuestWeek> kQuestWeeks = [
  QuestWeek(
    id: 'quest-w1',
    number: 1,
    title: 'Welcome to the EM Spectrum',
    emoji: '🌈',
    competency:
        'Describe electromagnetic radiation as a form of energy transfer and '
        'identify the seven types of electromagnetic waves.',
    objective:
        'Explain electromagnetic radiation as energy transfer and identify the '
        'seven types of EM waves with at least 80% accuracy.',
    lessonId: 'quest-w1-lesson',
    assessmentId: 'quest-w1-quiz',
    badgeName: 'EM Spectrum Explorer',
    badgeEmoji: '🪐',
    exploreTitle: 'Discover the Seven Types',
    exploreIntro:
        'Your mission: build the electromagnetic spectrum from the longest '
        'wavelength to the shortest, then match each wave to a real-world use.',
    exploreSteps: [
      'Name the seven regions of the electromagnetic spectrum.',
      'Put them in order from longest wavelength to shortest wavelength.',
      'Match each region to one everyday use.',
      'Explain why visible light is only a small part of the spectrum.',
    ],
    exploreChecks: [
      QuestCheck(
        question: 'Which wave has the longest wavelength?',
        answer: 'Radio waves have the longest wavelengths and the lowest frequencies.',
      ),
      QuestCheck(
        question: 'Which type can human eyes detect?',
        answer:
            'Visible light is the part of the spectrum human eyes can detect.',
      ),
      QuestCheck(
        question: 'Which has a higher frequency: X-rays or radio waves?',
        answer: 'X-rays have a much higher frequency than radio waves.',
      ),
      QuestCheck(
        question: 'What do all seven types carry?',
        answer: 'They are all electromagnetic waves that transfer energy.',
      ),
    ],
    simulateTitle: 'EM Spectrum Explorer',
    simulateIntro:
        'Use the EM Simulator or the spectrum model in the lesson to compare '
        'wavelength, frequency, and real-world uses.',
    simulatePrompts: [
      'Order the seven waves from longest to shortest wavelength.',
      'Which end of the spectrum has the highest energy?',
      'Where does visible light sit in the spectrum?',
      'Give one use for infrared, X-rays, and radio waves.',
    ],
  ),
  QuestWeek(
    id: 'quest-w2',
    number: 2,
    title: 'How Radiation Is Produced',
    emoji: '⚡',
    competency:
        'Explain how vibrating electrically charged particles produce '
        'electromagnetic radiation.',
    objective:
        'Describe the production of EM radiation by vibrating charged particles '
        'with at least 80% accuracy.',
    lessonId: 'quest-w2-lesson',
    assessmentId: 'quest-w2-quiz',
    badgeName: 'Charged Particle Pilot',
    badgeEmoji: '⚡',
    exploreTitle: 'Follow the Vibrating Particle',
    exploreIntro:
        'Trace the chain from a charged particle to a wave that leaves the '
        'source. Look for the changing fields at every step.',
    exploreSteps: [
      'Pick a charged particle: an electron or a proton.',
      'Move it back and forth.',
      'Observe the changing electric and magnetic fields.',
      'Follow the fields as they propagate outward.',
    ],
    exploreChecks: [
      QuestCheck(
        question: 'Which particles have electric charge?',
        answer: 'Electrons and protons have electric charge.',
      ),
      QuestCheck(
        question: 'What is vibration?',
        answer: 'A repeated back-and-forth motion around a resting position.',
      ),
      QuestCheck(
        question: 'What do the changing fields become?',
        answer: 'They propagate outward as electromagnetic radiation carrying energy.',
      ),
      QuestCheck(
        question: 'Which way does the radiation travel?',
        answer: 'Outward from its source.',
      ),
    ],
    simulateTitle: 'Charge and Radiation',
    simulateIntro:
        'Use the Field Explorer to observe how charged particles create fields. '
        'Then describe what would happen if the charge vibrated.',
    simulatePrompts: [
      'Place a positive and a negative charge in the Field Explorer.',
      'Predict the force on a small positive test charge.',
      'Explain why changing motion changes the fields.',
      'Trace how energy could leave the source.',
    ],
  ),
  QuestWeek(
    id: 'quest-w3',
    number: 3,
    title: 'Meet the Transverse Wave',
    emoji: '🌊',
    competency:
        'Identify and describe the parts and properties of a transverse wave.',
    objective:
        'Label a transverse wave and explain its parts and properties with at '
        'least 80% accuracy.',
    lessonId: 'quest-w3-lesson',
    assessmentId: 'quest-w3-quiz',
    badgeName: 'Wave Builder',
    badgeEmoji: '🌊',
    exploreTitle: 'Build and Label a Wave',
    exploreIntro:
        'Sketch one wave cycle and label the crest, trough, wavelength, '
        'amplitude, and equilibrium.',
    exploreSteps: [
      'Draw a horizontal equilibrium line.',
      'Draw one complete wave cycle above and below it.',
      'Label the crest and the trough.',
      'Mark the wavelength and amplitude.',
    ],
    exploreChecks: [
      QuestCheck(
        question: 'Which point is the highest?',
        answer: 'The crest is the highest point of the wave.',
      ),
      QuestCheck(
        question: 'Which point is the lowest?',
        answer: 'The trough is the lowest point of the wave.',
      ),
      QuestCheck(
        question: 'How is wavelength measured?',
        answer: 'From one crest to the next crest, or any two corresponding points.',
      ),
      QuestCheck(
        question: 'What is amplitude?',
        answer: 'The maximum displacement from equilibrium.',
      ),
    ],
    simulateTitle: 'EMQuest Wave Builder',
    simulateIntro:
        'Adjust the wave and watch how wavelength and amplitude change. Keep the '
        'direction of propagation in view.',
    simulatePrompts: [
      'Make the wavelength longer without changing the height.',
      'Make the amplitude larger without changing the wavelength.',
      'Is the wave oscillation parallel or perpendicular to propagation?',
      'Which part of the wave is the equilibrium line?',
    ],
  ),
  QuestWeek(
    id: 'quest-w4',
    number: 4,
    title: 'Inside an EM Wave',
    emoji: '🧲',
    competency:
        'Describe the electric and magnetic fields in an electromagnetic wave '
        'and their orientations.',
    objective:
        'Explain the perpendicular orientation of the electric field, magnetic '
        'field, and direction of propagation with at least 80% accuracy.',
    lessonId: 'quest-w4-lesson',
    assessmentId: 'quest-w4-quiz',
    badgeName: 'Field Finder',
    badgeEmoji: '🧭',
    exploreTitle: 'Align the Fields',
    exploreIntro:
        'Build a 3D picture of an electromagnetic wave. The fields and the '
        'direction of travel must all be at right angles.',
    exploreSteps: [
      'Point the wave direction straight forward.',
      'Draw electric-field arrows up and down.',
      'Draw magnetic-field arrows left and right.',
      'Check that all three directions are perpendicular.',
    ],
    exploreChecks: [
      QuestCheck(
        question: 'What does the electric field describe?',
        answer: 'The electric influence produced by electric charges.',
      ),
      QuestCheck(
        question: 'What does the magnetic field describe?',
        answer: 'Magnetic effects in space.',
      ),
      QuestCheck(
        question: 'How are the two fields oriented?',
        answer: 'They oscillate perpendicular to each other.',
      ),
      QuestCheck(
        question: 'What are both fields perpendicular to?',
        answer: 'The direction of propagation.',
      ),
    ],
    simulateTitle: 'Field Alignment Challenge',
    simulateIntro:
        'Use the Field Explorer to watch charged particles respond to fields. '
        'Then imagine the field arrows rotating into a 3D EM wave.',
    simulatePrompts: [
      'Place two charges and observe the field pattern.',
      'Move a test charge through the field.',
      'Which direction is the force on a positive charge?',
      'How would you add the magnetic field to the model?',
    ],
  ),
  QuestWeek(
    id: 'quest-w5',
    number: 5,
    title: 'Waves Through Space',
    emoji: '🚀',
    competency:
        'Explain that electromagnetic radiation requires no material medium and '
        'can travel through a vacuum and suitable materials.',
    objective:
        'Explain propagation through a vacuum and through transmitting materials '
        'with at least 80% accuracy.',
    lessonId: 'quest-w5-lesson',
    assessmentId: 'quest-w5-quiz',
    badgeName: 'Vacuum Voyager',
    badgeEmoji: '🚀',
    exploreTitle: 'Space or Material?',
    exploreIntro:
        'Sort each journey by its pathway. Some radiation crosses a vacuum; some '
        'passes through a material that transmits it.',
    exploreSteps: [
      'Read the source and receiver in each example.',
      'Identify the pathway between them.',
      'Mark it as vacuum or material.',
      'Explain why sound could not use the same pathway.',
    ],
    exploreChecks: [
      QuestCheck(
        question: 'Does sunlight need air to reach Earth?',
        answer:
            'No. Space is mostly a vacuum, and EM radiation does not need a '
            'material medium.',
      ),
      QuestCheck(
        question: 'Can visible light pass through clear glass?',
        answer: 'Yes. Clear glass transmits visible light.',
      ),
      QuestCheck(
        question: 'Does sound travel through a vacuum?',
        answer: 'No. Sound ordinarily needs a material medium.',
      ),
      QuestCheck(
        question: 'Do all materials transmit every EM wave?',
        answer:
            'No. Materials can transmit, absorb, or reflect different types of '
            'radiation.',
      ),
    ],
    simulateTitle: 'The Journey of an EM Wave',
    simulateIntro:
        'Choose a pathway and follow the radiation from source to receiver. '
        'Compare a vacuum route with a material route.',
    simulatePrompts: [
      'Send sunlight from the Sun to Earth.',
      'Send visible light through a glass window.',
      'Try a pathway that blocks the wave.',
      'Explain why the wave can use one pathway and not another.',
    ],
  ),
  QuestWeek(
    id: 'quest-w6',
    number: 6,
    title: 'Wavelength and Frequency',
    emoji: '📏',
    competency:
        'Identify wavelength and frequency and describe their inverse '
        'relationship when wave speed is constant.',
    objective:
        'Identify wavelength and frequency and explain v = f × λ with at least '
        '80% accuracy.',
    lessonId: 'quest-w6-lesson',
    assessmentId: 'quest-w6-quiz',
    badgeName: 'Wave Mechanic',
    badgeEmoji: '📏',
    exploreTitle: 'Find Wavelength and Frequency',
    exploreIntro:
        'Compare two waves with the same speed. One has a longer wavelength; the '
        'other has more cycles passing each second.',
    exploreSteps: [
      'Find two successive crests in Wave A.',
      'Measure the distance between them.',
      'Count how many cycles pass a point each second.',
      'Repeat for Wave B and compare.',
    ],
    exploreChecks: [
      QuestCheck(
        question: 'What does wavelength measure?',
        answer:
            'The distance between corresponding points on successive waves.',
      ),
      QuestCheck(
        question: 'What does frequency measure?',
        answer: 'The number of wave cycles passing a point each second.',
      ),
      QuestCheck(
        question: 'What is the unit of frequency?',
        answer: 'The hertz (Hz).',
      ),
      QuestCheck(
        question: 'What happens to frequency when wavelength increases?',
        answer: 'Frequency decreases when wavelength increases at constant wave speed.',
      ),
    ],
    simulateTitle: 'Wave Comparison Challenge',
    simulateIntro:
        'Keep the wave speed constant. Change the wavelength and watch the '
        'frequency respond in the opposite direction.',
    simulatePrompts: [
      'Which wave has the longer wavelength?',
      'Which wave has the higher frequency?',
      'What happens to frequency when wavelength increases?',
      'What happens to frequency when wavelength decreases?',
    ],
  ),
  QuestWeek(
    id: 'quest-w7',
    number: 7,
    title: 'From Source to Receiver',
    emoji: '🔆',
    competency:
        'Use familiar examples to describe how electromagnetic radiation '
        'transfers energy from a source to a receiver.',
    objective:
        'Identify sources and receivers and describe energy transfer in familiar '
        'examples with at least 80% accuracy.',
    lessonId: 'quest-w7-lesson',
    assessmentId: 'quest-w7-quiz',
    badgeName: 'Energy Transfer Explorer',
    badgeEmoji: '🔆',
    exploreTitle: 'Source, Receiver, Pathway',
    exploreIntro:
        'Match each everyday example with its source, receiver, and pathway. '
        'Then explain how energy moves between them.',
    exploreSteps: [
      'Pick an example: Sun/Earth, lamp/eyes, remote/TV, oven/food, or radio.',
      'Identify the source that emits the radiation.',
      'Identify the receiver that receives or absorbs it.',
      'Describe the pathway and explain the energy transfer.',
    ],
    exploreChecks: [
      QuestCheck(
        question: 'What is a source?',
        answer: 'An object or device that produces or emits EM radiation.',
      ),
      QuestCheck(
        question: 'What is a receiver?',
        answer:
            'An object or device that receives EM radiation, such as eyes or a '
            'radio receiver.',
      ),
      QuestCheck(
        question: 'In the Sun/Earth example, what is the source?',
        answer: 'The Sun.',
      ),
      QuestCheck(
        question: 'How does a microwave oven transfer energy to food?',
        answer:
            'Microwaves are absorbed by the food and transfer energy to it.',
      ),
    ],
    simulateTitle: 'Source-to-Receiver Journey',
    simulateIntro:
        'Choose one of the five examples and trace the energy from the source, '
        'along the pathway, to the receiver.',
    simulatePrompts: [
      'What is the source in the selected scene?',
      'Which object receives the radiation?',
      'How does the radiation travel from source to receiver?',
      'Does the radiation transfer energy to the receiver?',
    ],
  ),
  QuestWeek(
    id: 'quest-w8',
    number: 8,
    title: 'Build the Complete Model',
    emoji: '🧠',
    competency:
        'Construct and explain a labeled model showing how vibrating charged '
        'particles produce EM radiation that carries energy through a vacuum or '
        'suitable material as a transverse wave.',
    objective:
        'Explain and connect all five ideas in the complete EM model, scoring at '
        'least 8/10 on the final mission.',
    lessonId: 'quest-w8-lesson',
    assessmentId: 'quest-w8-quiz',
    badgeName: 'EMQuest Master',
    badgeEmoji: '🏆',
    exploreTitle: 'Concept Connection Lab',
    exploreIntro:
        'Connect the five big ideas into one model: charged particles, '
        'production, transverse waves and fields, energy transfer, and '
        'propagation.',
    exploreSteps: [
      'Place the five concept cards in a logical order.',
      'Connect each cause to its effect.',
      'Explain how energy reaches a receiver.',
      'Choose a vacuum pathway and a material pathway.',
    ],
    exploreChecks: [
      QuestCheck(
        question: 'What produces EM radiation?',
        answer: 'Vibrating electrically charged particles undergoing changing motion.',
      ),
      QuestCheck(
        question: 'What type of wave is EM radiation?',
        answer: 'A transverse wave.',
      ),
      QuestCheck(
        question: 'How are the fields oriented?',
        answer:
            'The electric and magnetic fields are perpendicular to each other and '
            'to the direction of propagation.',
      ),
      QuestCheck(
        question: 'What carries energy to the receiver?',
        answer: 'The electromagnetic radiation carries energy from source to receiver.',
      ),
      QuestCheck(
        question: 'Where can EM radiation travel?',
        answer:
            'Through a vacuum and through suitable materials that transmit it.',
      ),
    ],
    simulateTitle: 'Build an EM Radiation Model',
    simulateIntro:
        'Assemble the complete model: a vibrating charge, a transverse wave, '
        'perpendicular fields, energy transfer, and two possible pathways.',
    simulatePrompts: [
      'Stage 1: Identify the source.',
      'Stage 2: Show the production of radiation.',
      'Stage 3: Label the transverse wave and its fields.',
      'Stage 4: Show energy transfer from source to receiver.',
      'Stage 5: Choose a vacuum or material pathway and explain it.',
    ],
    finalTask: FillBlankTask(
      title: 'Final Sentence Completion',
      prompt:
          'Vibrating {0} particles can produce electromagnetic radiation. The '
          'radiation propagates as a {1} wave, carries {2} from a source to a '
          'receiver, and can travel through a {3} or suitable materials.',
      choices: [
        'Electrically charged',
        'Uncharged',
        'Transverse',
        'Longitudinal',
        'Energy',
        'Sound',
        'Vacuum',
        'Solid only',
      ],
      answers: ['Electrically charged', 'Transverse', 'Energy', 'Vacuum'],
      points: 2,
      pointGroups: [
        [0, 1],
        [2, 3],
      ],
    ),
  ),
];
