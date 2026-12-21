import 'package:flutter/material.dart';

import 'avatar_outfit.dart';

/// Who a user is on EMQuest.
enum Role { student, teacher }

/// Optional theme headwear (astronaut helmet, robot band, ...).
enum AvatarStyle { astronaut, scientist, robot, alien, cyborg, explorer }

/// Available accessories for the avatar.
enum AvatarAccessory {
  none,
  goggles,
  headphones,
  antenna,
  visor,
  headset,
  bow,
  flower,
  catEars,
}

/// Hair style for the chibi character. The body itself is neutral, so
/// anyone can mix any hair with any outfit, skin tone and accessories.
enum AvatarHair { short, bob, long, ponytail, bun, curly, braids }

/// Scene background tiers for the character showcase — each step up
/// gets fancier: Basic → Good → Better → Amazing → Fabulous → and more.
enum AvatarBackground {
  none,
  basic,
  good,
  better,
  amazing,
  fabulous,
  epic,
  legendary,
}

/// A user account (stored locally in this mock "online" system).
class Account {
  const Account({
    required this.id,
    required this.username,
    required this.password,
    required this.displayName,
    required this.role,
    this.avatarStyle,
    this.avatarColor = 0xFF2F5FD0,
    this.avatarAccessory = AvatarAccessory.none,
    this.avatarHair = AvatarHair.short,
    this.avatarSkin = 0xFFF3D0B0,
    this.avatarHairColor = 0xFF2B2421,
    this.avatarTop = AvatarTop.tshirt,
    this.avatarBottom = AvatarBottom.shorts,
    this.avatarShoes = AvatarShoes.slippers,
    this.avatarBackpack = AvatarBackpack.none,
    this.avatarBackground = AvatarBackground.none,
    this.progressPoints = 0,
    this.ownedCosmetics = const <String>{},
  });

  final String id;
  final String username;
  final String
  password; // Mock system only — never do this with a real backend.
  final String displayName;
  final Role role;

  /// Optional theme headwear; null = plain character, no theme.
  final AvatarStyle? avatarStyle;
  final int avatarColor;
  final AvatarAccessory avatarAccessory;
  final AvatarHair avatarHair;
  final int avatarSkin;
  final int avatarHairColor;
  final AvatarTop avatarTop;
  final AvatarBottom avatarBottom;
  final AvatarShoes avatarShoes;
  final AvatarBackpack avatarBackpack;

  /// Scene background shown behind the character.
  final AvatarBackground avatarBackground;
  final int progressPoints;
  final Set<String> ownedCosmetics;

  Map<String, dynamic> toMap() => {
    'id': id,
    'username': username,
    'password': password,
    'displayName': displayName,
    'role': role.name,
    'avatarStyle': avatarStyle?.name,
    'avatarColor': avatarColor,
    'avatarAccessory': avatarAccessory.name,
    'avatarHair': avatarHair.name,
    'avatarSkin': avatarSkin,
    'avatarHairColor': avatarHairColor,
    'avatarTop': avatarTop.name,
    'avatarBottom': avatarBottom.name,
    'avatarShoes': avatarShoes.name,
    'avatarBackpack': avatarBackpack.name,
    'avatarBackground': avatarBackground.name,
    'progressPoints': progressPoints,
    'ownedCosmetics': ownedCosmetics.toList(),
  };

  factory Account.fromMap(Map<String, dynamic> m) => Account(
    id: m['id'] as String,
    username: m['username'] as String,
    password: m['password'] as String,
    displayName: m['displayName'] as String,
    role: Role.values.byName(m['role'] as String),
    avatarStyle: m['avatarStyle'] == null
        ? null
        : AvatarStyle.values.byName(m['avatarStyle'] as String),
    avatarColor: m['avatarColor'] as int? ?? 0xFF2F5FD0,
    avatarAccessory: AvatarAccessory.values.byName(
      m['avatarAccessory'] as String? ?? 'none',
    ),
    // Older saves stored a boy/girl flag instead of a hair style, so map it
    // across once: girls keep their long hair, boys keep the short cut.
    avatarHair: m['avatarHair'] != null
        ? AvatarHair.values.byName(m['avatarHair'] as String)
        : (m['avatarGender'] == 'girl' ? AvatarHair.long : AvatarHair.short),
    avatarSkin:
        m['avatarSkin'] as int? ??
        (m['avatarGender'] == 'girl' ? 0xFFF7DCC2 : 0xFFF3D0B0),
    avatarHairColor:
        m['avatarHairColor'] as int? ??
        (m['avatarGender'] == 'girl' ? 0xFF5C4130 : 0xFF2B2421),
    avatarTop: AvatarTop.values.byName(m['avatarTop'] as String? ?? 'tshirt'),
    avatarBottom: AvatarBottom.values.byName(
      m['avatarBottom'] as String? ?? 'shorts',
    ),
    avatarShoes: AvatarShoes.values.byName(
      m['avatarShoes'] as String? ?? 'slippers',
    ),
    avatarBackpack: AvatarBackpack.values.byName(
      m['avatarBackpack'] as String? ?? 'none',
    ),
    avatarBackground: AvatarBackground.values.byName(
      m['avatarBackground'] as String? ?? 'none',
    ),
    progressPoints: m['progressPoints'] as int? ?? 0,
    ownedCosmetics:
        (m['ownedCosmetics'] as List?)?.cast<String>().toSet() ??
        const <String>{},
  );

  Account copyWith({
    String? id,
    String? username,
    String? password,
    String? displayName,
    Role? role,
    AvatarStyle? avatarStyle,
    bool clearAvatarStyle = false,
    int? avatarColor,
    AvatarAccessory? avatarAccessory,
    AvatarHair? avatarHair,
    int? avatarSkin,
    int? avatarHairColor,
    AvatarTop? avatarTop,
    AvatarBottom? avatarBottom,
    AvatarShoes? avatarShoes,
    AvatarBackpack? avatarBackpack,
    AvatarBackground? avatarBackground,
    int? progressPoints,
    Set<String>? ownedCosmetics,
  }) => Account(
    id: id ?? this.id,
    username: username ?? this.username,
    password: password ?? this.password,
    displayName: displayName ?? this.displayName,
    role: role ?? this.role,
    // avatarStyle is nullable, so "leave it alone" and "set it to none"
    // need separate signals.
    avatarStyle: clearAvatarStyle ? null : (avatarStyle ?? this.avatarStyle),
    avatarColor: avatarColor ?? this.avatarColor,
    avatarAccessory: avatarAccessory ?? this.avatarAccessory,
    avatarHair: avatarHair ?? this.avatarHair,
    avatarSkin: avatarSkin ?? this.avatarSkin,
    avatarHairColor: avatarHairColor ?? this.avatarHairColor,
    avatarTop: avatarTop ?? this.avatarTop,
    avatarBottom: avatarBottom ?? this.avatarBottom,
    avatarShoes: avatarShoes ?? this.avatarShoes,
    avatarBackpack: avatarBackpack ?? this.avatarBackpack,
    avatarBackground: avatarBackground ?? this.avatarBackground,
    progressPoints: progressPoints ?? this.progressPoints,
    ownedCosmetics: ownedCosmetics ?? this.ownedCosmetics,
  );
}

/// A multiple-choice question used by quizzes, practice, and sessions.
class QuizQuestion {
  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    this.explanation,
  });

  final String question;
  final List<String> options;
  final int correctIndex;

  /// Optional feedback shown to the student after answering.
  final String? explanation;

  String get correctAnswer => options[correctIndex];

  Map<String, dynamic> toMap() => {
    'question': question,
    'options': options,
    'correctIndex': correctIndex,
    'explanation': explanation,
  };

  factory QuizQuestion.fromMap(Map<String, dynamic> m) => QuizQuestion(
    question: m['question'] as String,
    options: (m['options'] as List).cast<String>(),
    correctIndex: m['correctIndex'] as int,
    explanation: m['explanation'] as String?,
  );
}

/// A section of lesson content.
class LessonSection {
  const LessonSection({
    required this.heading,
    required this.body,
    this.imageUrl,
    this.videoUrl,
  });

  final String heading;
  final String body;

  /// Optional public image URL shown under the section text.
  final String? imageUrl;

  /// Optional video URL opened by the student.
  final String? videoUrl;

  Map<String, dynamic> toMap() => {
    'heading': heading,
    'body': body,
    'imageUrl': imageUrl,
    'videoUrl': videoUrl,
  };

  factory LessonSection.fromMap(Map<String, dynamic> m) => LessonSection(
    heading: m['heading'] as String,
    body: m['body'] as String,
    imageUrl: m['imageUrl'] as String?,
    videoUrl: m['videoUrl'] as String?,
  );
}

/// A lesson: title, emoji icon, and written sections.
class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.emoji,
    required this.sections,
    required this.assessmentId,
    this.enabled = true,
    this.isCustom = false,
  });

  final String id;
  final String title;
  final String emoji;
  final List<LessonSection> sections;

  /// Quiz attached to this lesson (null for custom lessons without one).
  final String? assessmentId;

  final bool enabled;
  final bool isCustom;

  Lesson copyWith({
    String? title,
    String? emoji,
    List<LessonSection>? sections,
    String? assessmentId,
    bool? enabled,
  }) => Lesson(
    id: id,
    title: title ?? this.title,
    emoji: emoji ?? this.emoji,
    sections: sections ?? this.sections,
    assessmentId: assessmentId ?? this.assessmentId,
    enabled: enabled ?? this.enabled,
    isCustom: isCustom,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'emoji': emoji,
    'sections': sections.map((s) => s.toMap()).toList(),
    'assessmentId': assessmentId,
    'enabled': enabled,
    'isCustom': isCustom,
  };

  factory Lesson.fromMap(Map<String, dynamic> m) => Lesson(
    id: m['id'] as String,
    title: m['title'] as String,
    emoji: m['emoji'] as String,
    sections: (m['sections'] as List)
        .map((s) => LessonSection.fromMap(s as Map<String, dynamic>))
        .toList(),
    assessmentId: m['assessmentId'] as String?,
    enabled: m['enabled'] as bool? ?? true,
    isCustom: m['isCustom'] as bool? ?? false,
  );
}

/// A teacher-managed quiz (assessment).
class Assessment {
  const Assessment({
    required this.id,
    required this.title,
    required this.questions,
    this.enabled = true,
    this.isCustom = false,
  });

  final String id;
  final String title;
  final List<QuizQuestion> questions;
  final bool enabled;
  final bool isCustom;

  Assessment copyWith({
    String? title,
    List<QuizQuestion>? questions,
    bool? enabled,
  }) => Assessment(
    id: id,
    title: title ?? this.title,
    questions: questions ?? this.questions,
    enabled: enabled ?? this.enabled,
    isCustom: isCustom,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'questions': questions.map((q) => q.toMap()).toList(),
    'enabled': enabled,
    'isCustom': isCustom,
  };

  factory Assessment.fromMap(Map<String, dynamic> m) => Assessment(
    id: m['id'] as String,
    title: m['title'] as String,
    questions: (m['questions'] as List)
        .map((q) => QuizQuestion.fromMap(q as Map<String, dynamic>))
        .toList(),
    enabled: m['enabled'] as bool? ?? true,
    isCustom: m['isCustom'] as bool? ?? false,
  );
}

/// A short practice drill created by the teacher.
class Challenge {
  const Challenge({
    required this.id,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.questions,
    this.enabled = true,
    this.isCustom = false,
  });

  final String id;
  final String title;
  final String description;
  final int difficulty; // 1..3 stars
  final List<QuizQuestion> questions;
  final bool enabled;
  final bool isCustom;

  Challenge copyWith({
    String? title,
    String? description,
    int? difficulty,
    List<QuizQuestion>? questions,
    bool? enabled,
  }) => Challenge(
    id: id,
    title: title ?? this.title,
    description: description ?? this.description,
    difficulty: difficulty ?? this.difficulty,
    questions: questions ?? this.questions,
    enabled: enabled ?? this.enabled,
    isCustom: isCustom,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'description': description,
    'difficulty': difficulty,
    'questions': questions.map((q) => q.toMap()).toList(),
    'enabled': enabled,
    'isCustom': isCustom,
  };

  factory Challenge.fromMap(Map<String, dynamic> m) => Challenge(
    id: m['id'] as String,
    title: m['title'] as String,
    description: m['description'] as String,
    difficulty: m['difficulty'] as int,
    questions: (m['questions'] as List)
        .map((q) => QuizQuestion.fromMap(q as Map<String, dynamic>))
        .toList(),
    enabled: m['enabled'] as bool? ?? true,
    isCustom: m['isCustom'] as bool? ?? false,
  );
}

/// A saved attempt by a student in any mode.
class ProgressEntry {
  const ProgressEntry({
    required this.id,
    required this.studentId,
    required this.activityTitle,
    required this.kind, // solo | practice | duo | group
    required this.score,
    required this.total,
    required this.when,
    this.withMembers = const [],
    this.activityId,
  });

  final String id;
  final String studentId;
  final String activityTitle;
  final String kind;
  final int score;
  final int total;
  final DateTime when;
  final List<String> withMembers;

  /// Links an attempt to a quest week (older saves leave this null).
  final String? activityId;

  double get fraction => total == 0 ? 0 : score / total;

  Map<String, dynamic> toMap() => {
    'id': id,
    'studentId': studentId,
    'activityTitle': activityTitle,
    'kind': kind,
    'score': score,
    'total': total,
    'when': when.toIso8601String(),
    'withMembers': withMembers,
    'activityId': activityId,
  };

  factory ProgressEntry.fromMap(Map<String, dynamic> m) => ProgressEntry(
    id: m['id'] as String,
    studentId: m['studentId'] as String,
    activityTitle: m['activityTitle'] as String,
    kind: m['kind'] as String,
    score: m['score'] as int,
    total: m['total'] as int,
    when: DateTime.parse(m['when'] as String),
    withMembers: (m['withMembers'] as List?)?.cast<String>() ?? const [],
    activityId: m['activityId'] as String?,
  );
}

/// One guided question in a quest's Explore stage.
class QuestCheck {
  const QuestCheck({required this.question, required this.answer});

  final String question;
  final String answer;
}

/// A sentence-completion task used by the Week 8 final mission.
class FillBlankTask {
  const FillBlankTask({
    required this.title,
    required this.prompt,
    required this.choices,
    required this.answers,
    this.points = 2,
    this.pointGroups = const [],
  });

  final String title;

  /// Use `{0}`, `{1}`, ... where each blank should appear.
  final String prompt;
  final List<String> choices;
  final List<String> answers;
  final int points;

  /// Blank indexes that must all be correct to earn a share of [points].
  final List<List<int>> pointGroups;

  int get blankCount => answers.length;

  int pointsFor(List<String?> selected) {
    if (selected.length != answers.length) return 0;
    if (pointGroups.isEmpty) {
      var correct = 0;
      for (var i = 0; i < answers.length; i++) {
        if (selected[i] == answers[i]) correct++;
      }
      return (correct / answers.length * points).round();
    }
    var earned = 0;
    final perGroup = points ~/ pointGroups.length;
    for (final group in pointGroups) {
      final allCorrect = group.every((i) => selected[i] == answers[i]);
      if (allCorrect) earned += perGroup;
    }
    return earned;
  }
}

/// One week in the EMQuest campaign. Each week follows the same
/// Learn → Explore → Simulate → Play flow as the class module.
class QuestWeek {
  const QuestWeek({
    required this.id,
    required this.number,
    required this.title,
    required this.emoji,
    required this.competency,
    required this.objective,
    required this.lessonId,
    required this.assessmentId,
    required this.badgeName,
    required this.badgeEmoji,
    required this.exploreTitle,
    required this.exploreIntro,
    required this.exploreSteps,
    required this.exploreChecks,
    required this.simulateTitle,
    required this.simulateIntro,
    required this.simulatePrompts,
    this.finalTask,
  });

  final String id;
  final int number;
  final String title;
  final String emoji;
  final String competency;
  final String objective;
  final String lessonId;
  final String assessmentId;
  final String badgeName;
  final String badgeEmoji;
  final String exploreTitle;
  final String exploreIntro;
  final List<String> exploreSteps;
  final List<QuestCheck> exploreChecks;
  final String simulateTitle;
  final String simulateIntro;
  final List<String> simulatePrompts;
  final FillBlankTask? finalTask;

  /// A student must reach this fraction to master the week and unlock
  /// the next one.
  static const masteryTarget = 0.8;
}

/// A teacher-made group of students that plays together.
class Group {
  const Group({required this.id, required this.name, required this.memberIds});

  final String id;
  final String name;
  final List<String> memberIds;

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'memberIds': memberIds,
  };

  factory Group.fromMap(Map<String, dynamic> m) => Group(
    id: m['id'] as String,
    name: m['name'] as String,
    memberIds: (m['memberIds'] as List).cast<String>(),
  );
}

/// Utility for star rows in the UI.
List<Widget> difficultyStars(int n, {double size = 14}) => List.generate(
  3,
  (i) => Icon(
    i < n ? Icons.star : Icons.star_border,
    size: size,
    color: const Color(0xFFFFC107),
  ),
);
