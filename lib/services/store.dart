import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';
import '../data/em_content.dart';
import '../data/quest_content.dart';
import '../models/models.dart';

/// Local persistence backing the mock EMQuest "online system".
///
/// Everything is JSON-encoded into SharedPreferences so the whole
/// workflow (accounts, teacher-managed content, groups, scores)
/// survives restarts. Swap this class for a REST/Firebase client
/// later without touching the UI.
class AppStore {
  AppStore._();
  static final AppStore instance = AppStore._();

  static const _kAccounts = 'emq.accounts';
  static const _kProgress = 'emq.progress';
  static const _kGroups = 'emq.groups';
  static const _kLessons = 'emq.lessons';
  static const _kAssessments = 'emq.assessments';
  static const _kChallenges = 'emq.challenges';
  static const _kQuestStages = 'emq.questStages';
  static const _kSeeded = 'emq.seeded';
  static const _kContentVersion = 'emq.contentVersion';
  static const _currentContentVersion = 2;
  static const _kRememberedUsername = 'emq.rememberedUsername';
  static const _kThemeMode = 'emq.themeMode';
  static const _kSoundEnabled = 'emq.soundEnabled';
  static const _kMusicVolume = 'emq.musicVolume';

  late SharedPreferences _prefs;

  /// Current theme mode (light/dark/system)
  ThemeMode themeMode = ThemeMode.system;

  /// Whether sound effects are enabled
  bool soundEnabled = true;

  /// Background music volume, 0-100.
  double musicVolume = 40;

  /// Notifies the app whenever the theme mode changes.
  final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(
    ThemeMode.system,
  );

  List<Account> accounts = [];
  List<ProgressEntry> progress = [];
  List<Group> groups = [];
  List<Lesson> lessons = [];
  List<Assessment> assessments = [];
  List<Challenge> challenges = [];

  /// Completed quest stages, keyed by `studentId|weekId`.
  Map<String, Set<String>> questStages = {};

  /// Role of the signed-in account, set by AuthService.
  Role? currentRole;

  bool get cloudEnabled => AppConfig.hasSupabase;

  /// Loads stored data, seeding the demo curriculum and accounts once.
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();

    if (!(_prefs.getBool(_kSeeded) ?? false)) {
      lessons = List.of(kLessons);
      assessments = List.of(kAssessments);
      challenges = List.of(kChallenges);
      progress = [];
      groups = [];
      questStages = {};
      themeMode = ThemeMode.system;
      themeNotifier.value = ThemeMode.system;
      soundEnabled = true;
      musicVolume = 40;
      accounts = [
        Account(
          id: 'acc-teacher',
          username: 'teacher',
          password: 'quest123',
          displayName: 'Prof. Ampere',
          role: Role.teacher,
        ),
        for (final (i, name) in const ['Ada', 'Ben', 'Cleo', 'Dmitri'].indexed)
          Account(
            id: 'acc-student-$i',
            username: 'student${i + 1}',
            password: 'quest123',
            displayName: name,
            role: Role.student,
          ),
      ];
      await _persistAll();
      await _prefs.setBool(_kSeeded, true);
      await _prefs.setInt(_kContentVersion, _currentContentVersion);
      return;
    }

    accounts = _readList(_kAccounts, Account.fromMap);
    progress = _readList(_kProgress, ProgressEntry.fromMap);
    groups = _readList(_kGroups, Group.fromMap);
    lessons = _readList(_kLessons, Lesson.fromMap);
    assessments = _readList(_kAssessments, Assessment.fromMap);
    challenges = _readList(_kChallenges, Challenge.fromMap);
    questStages = _readQuestStages();

    // Existing installs get the campaign content once. A version marker
    // means deleted quests stay deleted instead of reappearing each launch.
    final contentVersion = _prefs.getInt(_kContentVersion) ?? 1;
    if (contentVersion < _currentContentVersion) {
      final lessonIds = lessons.map((l) => l.id).toSet();
      for (final lesson in kQuestLessons) {
        if (!lessonIds.contains(lesson.id)) lessons.add(lesson);
      }
      final assessmentIds = assessments.map((a) => a.id).toSet();
      for (final assessment in kQuestAssessments) {
        if (!assessmentIds.contains(assessment.id)) {
          assessments.add(assessment);
        }
      }
      await _persistAll();
      await _prefs.setInt(_kContentVersion, _currentContentVersion);
    }

    // Load theme and sound settings
    final themeIndex = _prefs.getInt(_kThemeMode);
    if (themeIndex != null) {
      themeMode = ThemeMode.values[themeIndex];
    }
    themeNotifier.value = themeMode;
    soundEnabled = _prefs.getBool(_kSoundEnabled) ?? true;
    musicVolume = (_prefs.getInt(_kMusicVolume) ?? 40).toDouble();
  }

  List<T> _readList<T>(String key, T Function(Map<String, dynamic>) from) {
    final raw = _prefs.getString(key);
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => from(e as Map<String, dynamic>))
        .toList();
  }

  Map<String, Set<String>> _readQuestStages() {
    final raw = _prefs.getString(_kQuestStages);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (key, value) => MapEntry(key, (value as List).cast<String>().toSet()),
    );
  }

  Future<void> _persistAll({bool content = false}) async {
    await _prefs.setString(
      _kAccounts,
      jsonEncode(accounts.map((a) => a.toMap()).toList()),
    );
    await _prefs.setString(
      _kProgress,
      jsonEncode(progress.map((p) => p.toMap()).toList()),
    );
    await _prefs.setString(
      _kGroups,
      jsonEncode(groups.map((g) => g.toMap()).toList()),
    );
    await _prefs.setString(
      _kLessons,
      jsonEncode(lessons.map((l) => l.toMap()).toList()),
    );
    await _prefs.setString(
      _kAssessments,
      jsonEncode(assessments.map((a) => a.toMap()).toList()),
    );
    await _prefs.setString(
      _kChallenges,
      jsonEncode(challenges.map((c) => c.toMap()).toList()),
    );
    await _prefs.setString(
      _kQuestStages,
      jsonEncode(
        questStages.map((key, value) => MapEntry(key, value.toList())),
      ),
    );
    await _prefs.setInt(_kThemeMode, themeMode.index);
    await _prefs.setBool(_kSoundEnabled, soundEnabled);
    await _prefs.setInt(_kMusicVolume, musicVolume.round());
    if (content) await _pushContent();
  }

  // ---- Supabase sync ------------------------------------------------------

  Future<void> refreshFromCloud() async {
    if (!cloudEnabled) return;
    final client = Supabase.instance.client;
    if (client.auth.currentUser == null) return;

    try {
      final profileRows = await client.from('profiles').select();
      final contentRows = await client
          .from('app_content')
          .select()
          .eq('id', 'default')
          .limit(1);
      final progressRows = await client.from('progress_entries').select();
      final stageRows = await client.from('quest_stages').select();

      if (profileRows.isNotEmpty) {
        accounts = profileRows
            .map((row) => accountFromProfile(Map<String, dynamic>.from(row)))
            .toList();
      }

      if (contentRows.isNotEmpty) {
        final row = contentRows.first;
        final cloudLessons = _parseList(row['lessons'], Lesson.fromMap);
        final cloudAssessments = _parseList(
          row['assessments'],
          Assessment.fromMap,
        );
        final cloudChallenges = _parseList(
          row['challenges'],
          Challenge.fromMap,
        );
        final hasContent =
            cloudLessons.isNotEmpty ||
            cloudAssessments.isNotEmpty ||
            cloudChallenges.isNotEmpty;
        if (hasContent) {
          lessons = cloudLessons;
          assessments = cloudAssessments;
          challenges = cloudChallenges;
        }
        groups = _parseList(row['groups'], Group.fromMap);
        if (!hasContent && currentRole == Role.teacher) {
          await _pushContent();
        }
      }

      final mergedProgress = {for (final entry in progress) entry.id: entry};
      for (final row in progressRows) {
        final entry = _progressFromRow(Map<String, dynamic>.from(row));
        mergedProgress[entry.id] = entry;
      }
      progress = mergedProgress.values.toList()
        ..sort((a, b) => b.when.compareTo(a.when));

      for (final row in stageRows) {
        final key = '${row['student_id']}|${row['week_id']}';
        questStages
            .putIfAbsent(key, () => <String>{})
            .add(row['stage'] as String);
      }

      await _persistAll();
    } catch (_) {
      // Offline or not authorized yet: keep the local cache.
    }
  }

  Account accountFromProfile(Map<String, dynamic> row) {
    final avatar = row['avatar'] is Map
        ? Map<String, dynamic>.from(row['avatar'] as Map)
        : <String, dynamic>{};
    avatar.addAll({
      'id': row['id'],
      'username': row['username'],
      'password': '',
      'displayName': row['display_name'],
      'role': row['role'],
      'progressPoints': row['progress_points'] ?? 0,
    });
    return Account.fromMap(avatar);
  }

  ProgressEntry _progressFromRow(Map<String, dynamic> row) {
    return ProgressEntry(
      id: row['id'] as String,
      studentId: row['student_id'] as String,
      activityTitle: row['activity_title'] as String,
      kind: row['kind'] as String,
      score: row['score'] as int,
      total: row['total'] as int,
      when: DateTime.parse(row['completed_at'] as String),
      withMembers: (row['with_members'] as List?)?.cast<String>() ?? const [],
      activityId: row['activity_id'] as String?,
    );
  }

  List<T> _parseList<T>(dynamic raw, T Function(Map<String, dynamic>) from) {
    if (raw is! List) return [];
    return raw
        .whereType<Map>()
        .map((item) => from(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<void> _pushAccount(Account account) async {
    if (!cloudEnabled) return;
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null || user.id != account.id) return;
    final avatar = account.toMap()..remove('password');
    try {
      await client
          .from('profiles')
          .update({
            'display_name': account.displayName,
            'avatar': avatar,
            'progress_points': account.progressPoints,
          })
          .eq('id', account.id);
    } catch (_) {
      // The local copy remains usable while offline.
    }
  }

  Future<void> _pushContent() async {
    if (!cloudEnabled || currentRole != Role.teacher) return;
    final client = Supabase.instance.client;
    if (client.auth.currentUser == null) return;
    try {
      await client
          .from('app_content')
          .update({
            'lessons': lessons.map((lesson) => lesson.toMap()).toList(),
            'assessments': assessments
                .map((assessment) => assessment.toMap())
                .toList(),
            'challenges': challenges
                .map((challenge) => challenge.toMap())
                .toList(),
            'groups': groups.map((group) => group.toMap()).toList(),
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', 'default');
    } catch (_) {
      // The teacher can retry while online; local edits are not lost.
    }
  }

  Future<void> _pushProgress(ProgressEntry entry) async {
    if (!cloudEnabled) return;
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null || entry.studentId != user.id) return;
    try {
      await client.from('progress_entries').upsert({
        'id': entry.id,
        'student_id': entry.studentId,
        'activity_title': entry.activityTitle,
        'kind': entry.kind,
        'score': entry.score,
        'total': entry.total,
        'completed_at': entry.when.toUtc().toIso8601String(),
        'with_members': entry.withMembers,
        'activity_id': entry.activityId,
      });
    } catch (_) {
      // The attempt stays in the local cache.
    }
  }

  Future<void> _pushQuestStage(String weekId, String stage) async {
    if (!cloudEnabled) return;
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) return;
    try {
      await client.from('quest_stages').insert({
        'student_id': user.id,
        'week_id': weekId,
        'stage': stage,
      });
    } catch (_) {
      // Already present remotely, or offline.
    }
  }

  // ---- Accounts -----------------------------------------------------------

  Account? findAccountByUsername(String username) {
    final q = username.trim().toLowerCase();
    for (final a in accounts) {
      if (a.username.toLowerCase() == q) return a;
    }
    return null;
  }

  List<Account> get students =>
      accounts.where((a) => a.role == Role.student).toList();

  Future<void> addAccount(Account account) async {
    accounts.add(account);
    await _persistAll();
  }

  Future<void> deleteAccount(String id) async {
    accounts.removeWhere((a) => a.id == id);
    for (var i = groups.length - 1; i >= 0; i--) {
      final remaining = groups[i].memberIds.where((m) => m != id).toList();
      if (remaining.isEmpty) {
        groups.removeAt(i);
      } else {
        groups[i] = Group(
          id: groups[i].id,
          name: groups[i].name,
          memberIds: remaining,
        );
      }
    }
    progress.removeWhere((entry) => entry.studentId == id);
    questStages.removeWhere((key, _) => key.startsWith('$id|'));
    await _persistAll(content: true);
  }

  // ---- Progress -----------------------------------------------------------

  List<ProgressEntry> progressFor(String studentId) =>
      progress.where((p) => p.studentId == studentId).toList()
        ..sort((a, b) => b.when.compareTo(a.when));

  Future<void> addProgress(ProgressEntry entry) async {
    progress.add(entry);
    await _persistAll();
    await _pushProgress(entry);
  }

  // ---- Quest stage progress ----------------------------------------------

  String _questStageKey(String studentId, String weekId) =>
      '$studentId|$weekId';

  Set<String> questStagesFor(String studentId, String weekId) =>
      Set.unmodifiable(
        questStages[_questStageKey(studentId, weekId)] ?? const <String>{},
      );

  bool isQuestStageComplete(String studentId, String weekId, String stage) =>
      questStagesFor(studentId, weekId).contains(stage);

  Future<void> completeQuestStage(
    String studentId,
    String weekId,
    String stage,
  ) async {
    final key = _questStageKey(studentId, weekId);
    final stages = questStages.putIfAbsent(key, () => <String>{});
    if (!stages.add(stage)) return;
    await _persistAll();
    await _pushQuestStage(weekId, stage);
  }

  // ---- Groups -------------------------------------------------------------

  Group? groupForStudent(String studentId) {
    for (final g in groups) {
      if (g.memberIds.contains(studentId)) return g;
    }
    return null;
  }

  Future<void> addGroup(Group group) async {
    groups.add(group);
    await _persistAll(content: true);
  }

  Future<void> updateGroup(Group group) async {
    final i = groups.indexWhere((g) => g.id == group.id);
    if (i == -1) return;
    groups[i] = group;
    await _persistAll(content: true);
  }

  Future<void> deleteGroup(String id) async {
    groups.removeWhere((g) => g.id == id);
    await _persistAll(content: true);
  }

  Future<void> updateGroupMembers(String id, List<String> memberIds) async {
    final i = groups.indexWhere((g) => g.id == id);
    if (i == -1) return;
    groups[i] = Group(id: id, name: groups[i].name, memberIds: memberIds);
    await _persistAll(content: true);
  }

  // ---- Remembered username -------------------------------------------------

  String? get rememberedUsername => _prefs.getString(_kRememberedUsername);

  Future<void> setRememberedUsername(String? username) async {
    if (username == null) {
      await _prefs.remove(_kRememberedUsername);
    } else {
      await _prefs.setString(_kRememberedUsername, username);
    }
  }

  // ---- Teacher content management ---------------------------------------

  Future<void> setLessonEnabled(String id, bool enabled) async {
    final i = lessons.indexWhere((l) => l.id == id);
    lessons[i] = lessons[i].copyWith(enabled: enabled);
    await _persistAll(content: true);
  }

  Future<void> addLesson(Lesson lesson) async {
    lessons.add(lesson);
    await _persistAll(content: true);
  }

  Future<void> updateLesson(Lesson lesson) async {
    final i = lessons.indexWhere((l) => l.id == lesson.id);
    if (i == -1) return;
    lessons[i] = lesson;
    await _persistAll(content: true);
  }

  Future<void> deleteLesson(String id) async {
    lessons.removeWhere((l) => l.id == id);
    await _persistAll(content: true);
  }

  Future<void> setAssessmentEnabled(String id, bool enabled) async {
    final i = assessments.indexWhere((a) => a.id == id);
    assessments[i] = assessments[i].copyWith(enabled: enabled);
    await _persistAll(content: true);
  }

  Future<void> addAssessment(Assessment assessment) async {
    assessments.add(assessment);
    await _persistAll(content: true);
  }

  Future<void> updateAssessment(Assessment assessment) async {
    final i = assessments.indexWhere((a) => a.id == assessment.id);
    if (i == -1) return;
    assessments[i] = assessment;
    await _persistAll(content: true);
  }

  Future<void> deleteAssessment(String id) async {
    assessments.removeWhere((a) => a.id == id);
    await _persistAll(content: true);
  }

  Future<void> setChallengeEnabled(String id, bool enabled) async {
    final i = challenges.indexWhere((c) => c.id == id);
    challenges[i] = challenges[i].copyWith(enabled: enabled);
    await _persistAll(content: true);
  }

  Future<void> addChallenge(Challenge challenge) async {
    challenges.add(challenge);
    await _persistAll(content: true);
  }

  Future<void> updateChallenge(Challenge challenge) async {
    final i = challenges.indexWhere((c) => c.id == challenge.id);
    if (i == -1) return;
    challenges[i] = challenge;
    await _persistAll(content: true);
  }

  Future<void> deleteChallenge(String id) async {
    challenges.removeWhere((c) => c.id == id);
    await _persistAll(content: true);
  }

  // ---- Account updates ----------------------------------------------------

  Future<void> updateAccount(Account account) async {
    final i = accounts.indexWhere((a) => a.id == account.id);
    if (i == -1) return;
    accounts[i] = account;
    await _persistAll();
    await _pushAccount(account);
  }

  Future<void> addProgressPoints(String studentId, int points) async {
    final i = accounts.indexWhere((a) => a.id == studentId);
    if (i == -1) return;
    accounts[i] = accounts[i].copyWith(
      progressPoints: accounts[i].progressPoints + points,
    );
    await _persistAll();
    await _pushAccount(accounts[i]);
  }

  // ---- Theme & Sound settings ---------------------------------------------

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    themeNotifier.value = mode;
    await _prefs.setInt(_kThemeMode, mode.index);
  }

  Future<void> setSoundEnabled(bool enabled) async {
    soundEnabled = enabled;
    await _prefs.setBool(_kSoundEnabled, enabled);
  }

  Future<void> setMusicVolume(double volume) async {
    musicVolume = volume.clamp(0, 100);
    await _prefs.setInt(_kMusicVolume, musicVolume.round());
  }

  String newId(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}';
}
