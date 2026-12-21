# EMQuest AI Handoff Prompt

## 1. Your role

You are an expert Flutter engineer, UX designer, and STEM curriculum developer working on **EMQuest**, an electromagnetism learning app for students and teachers. Make changes that fit the existing architecture and visual language, preserve the progression rules, add tests where behavior changes, and leave the project with a clean `flutter analyze` and a passing `flutter test`.

Working directory: `C:\comscie projects\flutter educ`

## 2. Product summary

EMQuest teaches electricity, magnetism, waves, and the electromagnetic spectrum through an eight-week campaign. Each week follows the same learning loop:

**Learn -> Explore -> Simulate -> Play**

- **Learn:** a short multi-section lesson.
- **Explore:** a guided activity with steps and reveal-answer checks.
- **Simulate:** guided prompts that connect the lesson to the EM Simulator.
- **Play:** a mission quiz. A week is mastered at **80%**. The Week 8 mission also has a 2-point sentence-completion task.

Students earn badges, keep their best attempt, and can replay missions. Teachers manage lessons, assessments, practice drills, teams, monitoring, and reports. Data is local to the device through a mock backend that is designed to be swapped for a real one later.

The app is used on Android phones/tablets, in a web browser, and on Windows desktop for development. The interface is portrait everywhere except the EM Simulator, which switches to landscape and restores portrait on exit.

## 3. Technology and project setup

- Flutter with Material 3, Dart SDK constraint `^3.13.4`.
- Dependencies: `shared_preferences`, `cupertino_icons`; dev: `flutter_test`, `flutter_lints`.
- No backend server. Persistence is JSON in SharedPreferences.
- Assets live in `assets/images/`.
- App name/package: `educ_app`; display name **EMQuest**.
- Current version: `1.0.0-beta.20+21`.
- Seed theme color: `Color(0xFF3949AB)` with light and dark ColorSchemes generated from it.
- Entry point: `lib/main.dart`; it locks portrait, initializes `AppStore.instance`, then runs `EmQuestApp`.

Useful commands:

```powershell
flutter analyze --no-pub
flutter test --no-pub
flutter build apk --release --no-pub
flutter build web --release --no-pub
```

For web preview, prefer a release build served statically. The DWDS debug connection has been unreliable in this environment.

## 4. Demo accounts

| Role | Username | Password |
| --- | --- | --- |
| Teacher | `teacher` | `quest123` |
| Students | `student1` ... `student4` | `quest123` |

The teacher display name is **Prof. Ampere**. Student display names are Ada, Ben, Cleo, and Dmitri.

## 5. Critical progression rules

Do not simplify these rules without an explicit request.

### Dashboard

- A new student sees **Quests** as the only open learning tool.
- **Learn, Assessment, Practice, and Simulation** stay locked until **Week 1 is mastered**.
- A locked pill shows a lock icon and explains the requirement when tapped.
- The dashboard is stateful so it refreshes after returning from the quest map.

### Campaign weeks

- Week 1 is always open.
- Week N+1 unlocks only after Week N reaches **80% mastery**.
- The best attempt for a week determines mastery.
- A mastered week can be replayed.

### Stages inside a week

The stages unlock in order:

1. **Learn** is open when the week is open.
2. **Explore** unlocks after Learn is completed.
3. **Simulate** unlocks after Explore is completed.
4. **Play** unlocks after Simulate is completed.

- Learn is marked complete when the student returns from the lesson reader.
- Explore and Simulate are marked complete when the student taps the completion button on their stage screen.
- Play mastery comes from the saved quiz attempt, not a separate stage flag.
- For an already-mastered week, all stages are treated as complete and can be replayed.
- Stage completion is stored per student and per week in `AppStore.questStages`, keyed as `studentId|weekId`, with values `learn`, `explore`, and `simulate`.
- Stage progress persists across restarts.

### Attempt data

`ProgressEntry.activityId` links an attempt to a campaign week. Quest progress uses it to find the best attempt. Older saved entries may have `activityId == null` and should remain backward compatible.

## 6. Campaign content

There are 8 campaign weeks, 8 campaign lessons, and 8 campaign assessments.

| Week | Title | Badge | Questions |
| --- | --- | --- | --- |
| 1 | Welcome to the EM Spectrum | EM Spectrum Explorer | 5 |
| 2 | How Radiation Is Produced | Charged Particle Pilot | 5 |
| 3 | Meet the Transverse Wave | Wave Builder | 5 |
| 4 | Inside an EM Wave | Field Finder | 5 |
| 5 | Waves Through Space | Vacuum Voyager | 5 |
| 6 | Wavelength and Frequency | Wave Mechanic | 5 |
| 7 | From Source to Receiver | Energy Transfer Explorer | 5 |
| 8 | Build the Complete Model | EMQuest Master | 8 + final task |

- **43 multiple-choice questions total.**
- Week 8 adds a sentence-completion task worth **2 points**; mastery there is **8/10**.
- The final sentence has four blanks: electrically charged, transverse, energy, vacuum.
- Every MCQ has four options, a correct index, and an explanation.
- Campaign lessons are prefixed in spirit by their week; assessments are titled `Week N · ... Mission`.
- The quest map shows all eight weeks, the badge case, best-attempt progress, and lock state.

The content is defined in `lib/data/quest_content.dart`, while the legacy EM labs and the combined built-in catalogue are in `lib/data/em_content.dart`.

## 7. Content management

Teachers can manage content at runtime:

- Add, edit, publish/unpublish, delete, and restore lessons.
- Add, edit, enable/disable, delete, and restore assessments.
- Add, edit, enable/disable, delete, and restore practice drills/challenges.
- Edit multi-section lessons in a full-screen editor.
- Restore built-in content through the management screens.

Rules:

- Keep content creation **manual**. Do not reintroduce DOCX, file, or clipboard importing; the user explicitly removed it.
- Teachers see campaign lessons and assessments alongside the core labs.
- A teacher may delete quest content; a content-version marker prevents deleted content from reappearing on every launch. Restore built-ins is the deliberate way to bring it back.
- Do not break the `restore built-ins` behavior.

## 8. Architecture map

```text
lib/
  main.dart
  data/
    em_content.dart          # legacy EM labs + combined built-in catalogue
    quest_content.dart       # 8 campaign lessons, 8 assessments, QuestWeek metadata
  models/
    avatar_outfit.dart        # avatar clothing/accessory enums
    models.dart               # Account, Lesson, Assessment, QuizQuestion, Challenge,
                              # ProgressEntry, Group, QuestCheck, FillBlankTask, QuestWeek
  services/
    auth_service.dart         # mock sign-in/create-account with simulated latency
    quest_progress.dart       # best attempt, mastery, week unlock helpers
    store.dart                # SharedPreferences JSON persistence and content CRUD
  screens/
    welcome_screen.dart       # cosmic artwork + Get Started
    login_screen.dart         # student/teacher tabs, login/create
    character_creator_page.dart
    student/
      student_dashboard.dart  # hub; dashboard locks; stateful
      quest_map_screen.dart   # 8-week map, badge case, week cards
      quest_week_screen.dart  # stage sequence, lesson/explore/simulate/play actions
      quest_stage_screen.dart # guided Explore/Simulate stage
      lessons_screen.dart     # lesson list + reader
      quiz_runner_screen.dart # quiz engine, timer, mastery, badge, final task, retry
      practice_screen.dart
      mode_screen.dart        # Duo/Group entry
      simulator_screen.dart   # landscape electric-field and Ohm's law sim
      scores_screen.dart
      profile_screen.dart
    teacher/
      teacher_dashboard.dart
      manage_lessons_screen.dart
      lesson_editor_screen.dart
      manage_assessments_screen.dart
      assessment_builder_screen.dart
      manage_challenges_screen.dart
      groups_screen.dart
      monitor_screen.dart
      reports_screen.dart
  widgets/
    app_backdrop.dart
    avatar_backgrounds.dart
    character_avatar.dart
    confirm_delete.dart
    question_editor.dart
    settings_sheet.dart
```

## 9. Persistence

`AppStore` is a singleton backed by SharedPreferences. Keys include:

- `emq.accounts`
- `emq.progress`
- `emq.groups`
- `emq.lessons`
- `emq.assessments`
- `emq.challenges`
- `emq.seeded`
- `emq.contentVersion`
- `emq.rememberedUsername`
- `emq.themeMode`
- `emq.soundEnabled`
- `emq.questStages`

Important behavior:

- The whole workflow survives restarts.
- `_currentContentVersion` is currently `2`; existing installs receive campaign content once through a migration.
- `AppStore.init()` must reset all in-memory collections on a fresh seed, including progress, groups, quest stages, theme, and sound, so tests and reinitialization behave correctly.
- `ProgressEntry` serializes an optional `activityId`.
- `QuestWeek`, `QuestCheck`, and `FillBlankTask` are runtime constants; they do not need JSON serialization.
- Data is per device. It does not sync between browser, phone, and Windows.
- The intended swap seams are `AuthService` and `AppStore`. A future REST/Firebase/Supabase backend should not require redesigning the UI.

## 10. Design system and UI

- **Dark mode:** deep blue cosmic/night-sky backdrop on branded screens.
- **Light mode:** white surface with a faint diamond lattice on the same screens.
- **Welcome screen:** keeps its original cosmic artwork in both modes; do not replace it casually.
- **Avatar studio:** intentionally stays on a dark design canvas (`AppBackdrop(forceDark: true)`).
- The login screen adapts text, borders, and field fills to the theme.
- The student dashboard adapts avatar label colors to the theme.
- Most standard screens use the Material surface from the light/dark ColorScheme.
- Vivid gradient menu pills are a core visual motif. Locked pills use a muted slate gradient with a lock.
- Avatars are gender-neutral chibi/Roblox/Adopt-Me inspired and customizable.
- Portrait everywhere except the simulator.
- Keep layouts responsive: a compact phone view and a wide desktop view exist for the dashboards.
- Use rounded cards, soft shadows, and clear hierarchy rather than dense enterprise UI.
- Settings are in a bottom sheet: Auto, Light, Dark appearance plus sound effects.

## 11. Quiz engine details

`QuizRunnerScreen` supports:

- Solo, Duo, and Group modes.
- A 30-second countdown in untimed practice mode disabled.
- Immediate correct/wrong feedback and explanations.
- Group answer feed semantics: first submitted answer becomes the group answer.
- Optional `activityId`, `badgeName`, `masteryTarget`, and `finalTask`.
- Final score including the bonus task.
- Badge unlock feedback and mastery-target feedback.
- Retry missed questions in solo mode.
- Saving a `ProgressEntry` and awarding progress points.

When adding a final task or another question type, keep the scoring consistent: the denominator is the number of MCQ points plus bonus points, and mastery is a fraction of that total.

## 12. Testing guidance

Tests live in `test/`. They cover accounts and avatar migration, content management, portrait layouts, the quiz/final task flow, quest progression, dashboard locks, and the full welcome -> login -> dashboard workflow.

- Test phone layouts at **360x800** or **390x844**.
- Flutter tests use the Ahem font, so text is wider than with real fonts. Prefer `Expanded`, `Flexible`, `Wrap`, or full-width buttons in rows that can get tight.
- `CharacterShowcase` has a repeating animation. Do **not** use `pumpAndSettle()` on screens containing it; use `pump(const Duration(milliseconds: ...))`.
- When testing a `ListView`, use `scrollUntilVisible` or drag before asserting on content below the fold.
- Run `flutter analyze --no-pub` and `flutter test --no-pub` before saying the work is complete.

## 13. Known constraints and environment notes

- Windows desktop release `educ_app.exe` is blocked by Windows Smart App Control when unsigned. Do not disable Smart App Control automatically; it cannot be re-enabled without resetting Windows.
- The browser web preview previously used `flutter run -d edge --web-port 8080`, but the DWDS connection timed out. A release web build served statically is the reliable preview path.
- A real Android device test has not been confirmed in this environment.
- The local mock backend means no cross-device sync.
- Keep the app in portrait except the simulator.
- Do not assume the web debug server is running; start a static server on port 8080 if a preview is requested.

## 14. How to make changes on this project

1. Inspect the existing screen/service/data pattern before editing.
2. Preserve teacher editability and the restore-built-ins flow.
3. If you add built-in content, add it to the versioned migration path rather than silently forcing it into existing users' stores.
4. If you change progression, update the store, quest progress helper, UI, and tests together.
5. Keep light and dark modes readable; do not put white text on the light backdrop.
6. Keep the 8-week campaign and the 80% mastery model intact unless explicitly asked.
7. Prefer small, focused widgets and the existing Material 3 patterns.
8. Run `dart format lib test`, `flutter analyze --no-pub`, and `flutter test --no-pub`.
9. For a release, build the APK, copy it to `releases/`, record its SHA-256, and update the version in `pubspec.yaml`.

## 15. Definition of done

A change is done when:

- The behavior matches the request on both phone and wide layouts.
- Light and dark themes are readable.
- Existing tests pass and new behavior has coverage.
- The analyzer is clean.
- Teacher-managed content is not hard-coded in a way that removes editability.
- Progression data survives restart.
- Any release artifact is built, hash-recorded, and placed in `releases/`.
