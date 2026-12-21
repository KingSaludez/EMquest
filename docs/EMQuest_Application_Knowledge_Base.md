# EMQuest - Full Application Knowledge Base for AI Handoff

## 0. Purpose of this document

This document teaches another AI everything it needs to know about **EMQuest** before helping write a full Human-Computer Interaction (HCI) UI document, technical documentation, thesis section, user manual, or presentation. It describes what the app is, who uses it, what each screen does, how the learning progression works, what technologies it uses, and what rules must not be broken.

The app is finished and deployable as of the current build. The current release is **EMQuest 1.0.0-beta.19+20**.

---

## 1. Application identity and background

**Name:** EMQuest
**Tagline:** Learn. Explore. Grow.
**Main learning subject:** Electromagnetism, including electric charge, electric fields, magnetic fields, the electromagnetic spectrum, transverse waves, wavelength, frequency, energy transfer, and circuit relationships.
**Type:** Educational mobile, web, and desktop application.
**Framework:** Flutter with Material 3.
**Primary deployment:** Android APK. Also built for web and available as a Windows desktop development target.

EMQuest is an interactive electromagnetism learning environment for students and teachers. It combines reading lessons, guided exploration, simulation, practice drills, quizzes, mastery gates, badges, and teacher-managed content in one system. The learning experience is organized as an **8-week campaign** with a consistent instructional cycle:

**Learn -> Explore -> Simulate -> Play**

The app is designed to feel game-like without sacrificing instructional clarity. Students see a quest map, locked weeks, badges, progress bars, best-attempt scores, and a customizable avatar. Teachers get a dashboard for managing content, teams, monitoring, and reports.

The data layer keeps a local mock backend by default and can sync to Supabase when the build provides `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY`. It is intentionally structured so the online backend can grow without redesigning the interface.

---

## 2. Target users and roles

### Student
- Completes the 8-week campaign.
- Reads lessons.
- Works through guided Explore and Simulate stages.
- Takes mastery quizzes.
- Earns badges.
- Practices drills.
- Plays solo, in a Duo team of exactly 2, or in a Group team of 3 or more.
- Customizes an avatar.
- Tracks personal progress and scores.

### Teacher
- Manages lessons, assessments, and practice/challenge drills.
- Can add, edit, publish/unpublish, delete, and restore built-in content.
- Creates Duo and Group teams from student accounts.
- Monitors individual student activity and averages.
- Reviews full attempt history and class reports.
- Can create new assessments from the teacher dashboard.

### Demo accounts

| Role | Username | Password |
| --- | --- | --- |
| Teacher | `teacher` | `quest123` |
| Student | `student1` | `quest123` |
| Student | `student2` | `quest123` |
| Student | `student3` | `quest123` |
| Student | `student4` | `quest123` |

Teacher display name: **Prof. Ampere**
Student display names: **Ada, Ben, Cleo, Dmitri**

---

## 3. Technology, platform, and architecture

### Stack
- Flutter
- Dart
- Material 3
- SharedPreferences for local JSON persistence
- Supabase Auth and PostgREST for the optional cloud backend

### Dependencies
- `shared_preferences`
- `supabase_flutter`
- `cupertino_icons`
- Dev: `flutter_test`, `flutter_lints`

### Platform behavior
- Android phones and tablets are the main deployment target.
- Web is supported as a release build.
- Windows desktop is available for development and preview.
- The app is **portrait everywhere**, except the EM Simulator, which switches to landscape and restores portrait on exit.

### Main project structure

```text
lib/
  main.dart
  config/
    app_config.dart
  data/
    em_content.dart
    quest_content.dart
  models/
    avatar_outfit.dart
    models.dart
  services/
    auth_service.dart
    quest_progress.dart
    sound_service.dart
    store.dart
  screens/
    welcome_screen.dart
    login_screen.dart
    character_creator_page.dart
    student/
      student_dashboard.dart
      quest_map_screen.dart
      quest_week_screen.dart
      quest_stage_screen.dart
      lessons_screen.dart
      quiz_runner_screen.dart
      practice_screen.dart
      mode_screen.dart
      simulator_screen.dart
      spectrum_lab.dart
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

Additional top-level folders include `assets/audio/`, `assets/images/`,
`supabase/schema.sql`, and the deployment/configuration files.

### Architectural seams
The two backend seams are:
- `AuthService` - local mock auth or Supabase Auth.
- `AppStore` - SharedPreferences cache with optional Supabase synchronization.

The rest of the UI does not need to know which backend is in use. Build-time
`SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` values switch on cloud mode.

---

## 4. Core learning model and progression

The progression system is one of the most important features of the app.

### 4.1 Dashboard progression

A new student starts with only **Quests** available on the dashboard.

The following remain locked until **Week 1 is mastered**:
- Learn
- Assessment
- Practice
- Simulation

When Week 1 reaches **80% mastery**, the rest of the dashboard opens.

The dashboard is stateful so it refreshes after the student returns from the quest map.

### 4.2 Campaign week progression

- Week 1 is always unlocked.
- Week 2 unlocks after Week 1 is mastered.
- Week 3 unlocks after Week 2 is mastered.
- This continues through Week 8.
- Mastery means an **80% or higher best attempt** on the week mission.
- A mastered week can be replayed.

### 4.3 Stage progression inside each week

Each week has four stages:

1. Learn
2. Explore
3. Simulate
4. Play

They unlock in order:
- Learn is available when the week is available.
- Explore unlocks after Learn is completed.
- Simulate unlocks after Explore is completed.
- Play unlocks after Simulate is completed.

Learn is marked complete when the student returns from the lesson reader.
Explore and Simulate are marked complete when the student taps the completion button in the guided stage screen.
Play mastery is determined by the saved quiz attempt.

Stage completion is stored per student and per week. If a week is already mastered, all stages are treated as complete so the student can replay them.

### 4.4 Progress data

`ProgressEntry.activityId` links a quiz attempt to a campaign week. The quest progress helper uses this to find the student's best attempt. Older attempts may have no `activityId`, and the app remains backward compatible with them.

---

## 5. The 8-week curriculum

There are **8 campaign lessons**, **8 campaign assessments**, and **43 multiple-choice questions** in total.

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

### Week 8 final task
Week 8 adds a sentence-completion task worth **2 points**. The mastery target is **8/10**.

The sentence:
> Vibrating [electrically charged] particles can produce electromagnetic radiation. The radiation propagates as a [transverse] wave, carries [energy] from a source to a receiver, and can travel through a [vacuum] or suitable materials.

### Built-in content totals
- 12 lessons total: 4 legacy EM labs + 8 campaign lessons.
- 13 assessments total: 5 legacy assessments + 8 campaign missions.
- 4 built-in practice/challenge drills.

The teacher management screens show these counts as live content in the dashboard.

---

## 6. Student application interfaces

### 6.1 Landing Page
- Cosmic EMQuest artwork.
- EMQuest logo and tagline.
- "Master Electricity & Magnetism."
- "Get Started" button leading to login.

### 6.2 Log In / Create Account
- Student Login and Teacher Login tabs.
- Username/email and password.
- Remember-me checkbox.
- Forgot-password dialog.
- Create Account option.
- Demo credentials shown on screen.
- The page adapts to light and dark appearance.

### 6.3 Student Dashboard
- Greeting/identity pill with username.
- Settings and sign-out controls.
- Central avatar with name, level, and progress points.
- Menu pills: Quests, Learn, Assessment, Practice, Simulation.
- Sequential locks: only Quests is open until Week 1 is mastered.
- Locked pills show a lock icon and explain the requirement when tapped.
- Profile shortcut.
- Responsive: stacked portrait layout and character-plus-menu wide layout.

### 6.4 Quest Map
- Eight week cards.
- Week 1 open; later weeks locked until the previous week is mastered.
- Badge case showing all eight achievements.
- Overall campaign progress bar.
- "Start Week 1" or "Continue Week N" action.
- Each card shows best score, mastery, and lock state.
- Mastered weeks get a verified indicator.

### 6.5 Quest Week
- Week header with emoji, title, and gradient.
- Badge chip and mastery target.
- Best-attempt progress bar.
- Learning competency and objective.
- Four stage cards:
  - Learn
  - Explore
  - Simulate
  - Play
- Completed stages show a check.
- Locked stages show a lock and a message explaining which stage must be finished first.
- Play shows question count, bonus task if any, and mastery points.

### 6.6 Explore and Simulate Stage
- Guided mission introduction.
- Numbered steps or prompts.
- Explore includes expandable "check your understanding" questions and answers.
- Simulate includes a button to open the EM Simulator.
- Completing the stage returns to the week and unlocks the next stage.

### 6.7 Lessons Library
- Lists all published lessons.
- Includes the 4 legacy EM labs and the 8 campaign lessons.
- Shows lesson emoji, title, and section count.
- Opens the lesson reader.

### 6.8 Lesson Reader
- Multi-section lesson content.
- Headings, explanations, examples, and formulas.
- Optional teacher-provided image URL displayed inline.
- Optional teacher-provided video URL opened by the student.
- Link to the associated quiz.
- Next-lesson navigation.
- Reading a lesson satisfies the Learn stage of its quest.

### 6.9 Assessment Modes
- Assessment entry opens a bottom sheet:
  - Solo Mode
  - Duo Mode
  - Group Mode
- Duo Mode requires exactly 2 members.
- Group Mode requires 3 or more members.
- Solo Mode opens an assessment picker with question counts and start buttons.

### 6.10 Quiz Runner
- Solo, Duo, and Group modes.
- 30-second timer for untimed practice mode off.
- Immediate correct/wrong feedback.
- Explanation after answering.
- Group answer feed in team modes; the first submitted answer becomes the group's official answer.
- Optional campaign linkage through `activityId`.
- Optional badge and mastery target.
- Optional final sentence-completion task.
- Final score includes bonus points.
- Retry-missed-questions action in solo mode.
- Saves a progress entry and awards progress points.

### 6.11 Practice
- Short teacher-managed drills.
- Star difficulty.
- Question count.
- Instant feedback in the quiz runner.
- Examples: units, Coulomb's law, circuit quick-fire, Faraday challenge.

### 6.12 Character Studio / Profile
- Large live avatar preview.
- Level and progress points.
- Total activities and average score.
- Character creator shortcut.
- Light/Dark/Auto appearance setting.
- Sound-effects toggle.
- Avatar customization is saved to the account.

### 6.13 Avatar Studio
Customization categories:
- Skin tone
- Hair style: short, bob, long, ponytail, bun, curly, braids
- Hair color
- Outfit
- Accessories
- Pet
- Scene/background
- Save Changes and Reset

The avatars are gender-neutral chibi characters inspired by playful block-style avatar systems.

### 6.14 Scores and Progress
- Student attempt history.
- Averages.
- Recent activity chart.
- Progress points.

---

## 7. Teacher application interfaces

### 7.1 Teacher Dashboard
- Identity pill: Prof. Ampere / Teacher.
- Settings and sign-out.
- Overview counts: students, teams, average, attempts.
- "New assessment" quick action.
- Class Workspace cards:
  - Manage lessons
  - Manage assessments
  - Practice & challenges
  - Manage groups
  - Monitor progress
  - View scores & reports
- Class Snapshot:
  - Class average
  - Top learner
  - Recent activity
- Adaptive layout: compact mobile and wide desktop.
- In the current build, the dashboard includes the newly themed light/dark backdrop.

### 7.2 Manage Lessons
- Lists every lesson with emoji, title, section count, built-in status, and published status.
- Toggle visibility.
- Edit.
- Delete with confirmation.
- Add a new lesson.
- Restore built-in lessons.
- Teacher edits persist locally.

### 7.3 Lesson Editor
- Full-screen editor.
- Title, emoji, sections, headings, body text.
- Multiple sections can be added, edited, and removed.
- Save returns to the management list.

### 7.4 Manage Assessments
- Lists every assessment with title, question count, published status, and built-in status.
- Toggle visibility.
- Edit.
- Delete with confirmation, including a warning if a lesson links to it.
- New quiz.
- Restore built-in assessments.

### 7.5 Assessment Builder
- Title and questions.
- Four options per multiple-choice question.
- Correct answer selection.
- Explanation field.
- Add/remove questions.

### 7.6 Manage Practice and Challenges
- Lists drills with star difficulty, description, question count, and publish state.
- Create a new drill.
- Edit dialog with title, description, difficulty, and questions.
- Toggle visibility.
- Delete.
- Restore built-in drills.

### 7.7 Manage Groups
- Existing group list.
- Student selector with checkboxes.
- At least two students required.
- 2 selected = Duo group.
- 3 or more = Group team.
- Group names and members are stored locally.

### 7.8 Monitor Student Progress
- Per-student list.
- Activity status.
- Average percentage.
- Opens individual student records where supported.

### 7.9 Scores and Reports
- Filter by student or all students.
- Full attempt history.
- Class summary.
- Per-attempt score, title, and time.
- Useful for identifying students who need support and checking campaign mastery.

---

## 8. The EM Simulator

The simulator is the only landscape screen. It has three tabs.

### 8.1 Electric Field tab

This is the basic PhET-style playground.

Features:
- Positive and negative charges.
- Charges can be dragged directly on the canvas.
- Tapping empty space adds a charge, alternating positive and negative.
- Add + and Add - buttons.
- Dipole, like-charge, single-positive, and single-negative presets.
- Selected-charge strength slider.
- Flip a selected charge between positive and negative.
- Delete selected charge.
- Reset to the default dipole.
- Clear all charges.
- Electric field lines.
- Optional field vector arrows; field lines are on by default and vectors are off by default.
- Toggle field lines on/off.
- Toggle vectors on/off.
- Movable amber test probe.
- The probe can be released to move through the field, with start/stop control.
- The probe shows the local field direction with an arrow.
- Live relative field-strength readout.
- Charge-count display.
- Color legend.
- Dynamic "Try this" prompt based on the current charge setup.
- Optional quest context label such as "Week 4 - Field Finder".
- Responsive toolbar, canvas, and compact landscape layout.

The field model uses a softened inverse-square electric field from point charges. It is a learning visualization, not a calibrated physics engine.

### 8.2 Circuit Lab tab

Features:
- Voltage slider.
- Resistance slider.
- Live current calculation: I = V / R.
- Live power calculation: P = V x I.
- Animated electron flow.
- Battery, resistor, and bulb drawing.
- Bulb brightness responds to power.
- Current readout in the circuit card.
- Reset button.
- Formula reminders.
- Responsive wide and narrow layouts.

### 8.3 Spectrum Lab tab

Features:
- Two independent EM wave sources.
- Continuous wavelength slider for each source from radio to gamma.
- Automatic band classification and representative color.
- Amplitude control for each source.
- Phase inversion for each source.
- Combined-field waveform showing superposition.
- Separate waveforms for Source A and Source B.
- Live wavelength, frequency, and photon-energy readouts.
- Explanations for constructive interference, destructive interference, and
  beat patterns from different frequencies.
- Presets: same wave, out of phase, visible plus UV, and radio plus gamma.
- Spectrum reference strip with A and B markers.
- Reset control.
- Compact and wide responsive layouts.

### 8.4 Audio feedback

- Short original synthesized tones stored in `assets/audio/`.
- Tap, correct, wrong, unlock, and complete effects.
- Controlled by the existing sound toggle in Settings.
- Audio failures are ignored so unsupported platforms do not break the UI.

---

## 9. Content management model

Teachers can manage content at runtime:
- Lessons: add, edit, enable/disable, delete, restore built-ins.
- Assessments: add, edit, enable/disable, delete, restore built-ins.
- Practice/challenges: add, edit, enable/disable, delete, restore built-ins.

Important rule:
- Content creation is **manual**. Do not reintroduce DOCX, file, or clipboard importing. The user explicitly removed that feature.

A content-version marker prevents deleted built-in campaign content from reappearing on every launch. Restore built-ins is the deliberate way to bring content back.

---

## 10. Data and persistence

`AppStore` is a singleton backed by SharedPreferences, with optional Supabase synchronization.

Stored data includes:
- Accounts
- Progress entries
- Groups
- Lessons
- Assessments
- Challenges
- Seed marker
- Content version
- Remembered username
- Theme mode
- Sound enabled
- Quest stage completion

Quest stage keys use `studentId|weekId`, with values `learn`, `explore`, and `simulate`.

Important persistence behavior:
- The whole workflow survives restarts.
- Existing installs receive campaign content once through a versioned migration.
- A fresh seed resets in-memory collections so tests and reinitialization behave correctly.
- `ProgressEntry` stores an optional `activityId`.
- Without Supabase configuration, data stays local to the device.
- With Supabase configured, accounts, shared content, progress entries, and quest stages sync through the project database.
- Browser, phone, and Windows only share data when all use the same Supabase project.
- The local cache remains usable if the backend is temporarily offline.

---

## 11. Design system and visual language

### Themes
- Material 3.
- Seed color: `#3949AB`.
- Light theme and dark theme generated from the seed.
- Theme setting: Auto, Light, Dark.

### Branded backgrounds
- **Dark mode:** deep blue night-sky gradient.
- **Light mode:** white surface with a faint diamond lattice.
- **Welcome screen:** keeps the original cosmic artwork in both modes.
- **Avatar studio:** intentionally stays on a dark design canvas for character readability.

### Type and components
- Rounded cards.
- Gradient hero cards.
- Vivid gradient menu pills.
- Locked pills use a muted slate gradient.
- Soft shadows and glow effects.
- Large emoji used as content icons.
- Responsive constraints around 720-840 px for wide layouts.

### Accessibility and layout
- All screens are phone-first and portrait except the simulator.
- Wide layouts rearrange rather than simply stretch.
- Text must remain readable in both light and dark modes.
- Avoid putting white text directly on the light backdrop.
- Use `Expanded`, `Flexible`, `Wrap`, or full-width buttons in tight rows.

---

## 12. Testing and quality status

Tests cover:
- Account and avatar migration.
- Content management CRUD.
- Portrait layouts.
- Simulator tabs, controls, and compact layouts.
- Quiz and Week 8 final task.
- Quest progression and stage persistence.
- Dashboard sequential locks.
- Full welcome -> login -> dashboard workflow.
- Theme-aware backdrop.

Current status:
- `flutter analyze --no-pub`: clean.
- `flutter test --no-pub`: **35 tests passing**.
- Version: `1.0.0-beta.19+20`.

Useful commands:

```powershell
flutter analyze --no-pub
flutter test --no-pub
flutter build apk --release --no-pub
flutter build web --release --no-pub
```

---

## 13. Deployment status and constraints

### Current artifacts
- Android APK: `releases\EMQuest-v1.0.0-beta.19.apk`
- APK SHA-256: `494948C8AD80EC3B12DC0CE357EB206E4242A2C2C6F6208F0886231B2D9D5871`
- Web build: `build\web`
- Local web preview can be served on port 8080.

### Known constraints
- Windows desktop executable may be blocked by Smart App Control when unsigned. Do not disable Smart App Control automatically; it cannot be re-enabled without resetting Windows.
- The DWDS web debug connection has been unreliable. Use a release web build and a static server for preview.
- A public APK link could not be produced in the latest session because the available file hosts were unavailable or returned corrupt uploads. The APK itself is valid locally.
- A real Android-device test has not been confirmed in this environment.
- Local data does not sync across devices.

---

## 14. Suggested HCI document outline

If the other AI is writing an HCI UI document, use a structure similar to this:

1. **Title Page**
   - Republic of the Philippines
   - North Eastern Mindanao State University
   - CS 411
   - Human-Computer Interaction
   - Project title: EMQuest
   - Subtitle: An Electromagnetism Learning Application with Student and Teacher Portals
   - Submitted by
   - Submitted to: ETHEL G. DECLARO, MIS - Instructor

2. **1.0 Application Background**
   - What EMQuest is
   - Who it serves
   - Why it was built
   - The 8-week learning model
   - Student and teacher roles
   - Platforms and local/online design

3. **2.0 Learner Application Interfaces**
   - 2.1 Landing Page
   - 2.2 Log In
   - 2.3 Student Dashboard
   - 2.4 Quest Map and Weekly Campaign
   - 2.5 Lessons Library
   - 2.6 Lesson Content
   - 2.7 Assessment Modes
   - 2.8 Practice Activities
   - 2.9 Character Studio and Profile Settings
   - 2.10 Avatar Studio
   - Optional: 2.11 EM Simulator
   - Optional: 2.12 Quiz Runner and Results

4. **3.0 Teacher Application Interfaces**
   - 3.1 Teacher Dashboard
   - 3.2 Manage Lessons
   - 3.3 Manage Assessments
   - 3.4 Manage Practice and Challenges
   - 3.5 Manage Groups
   - 3.6 Monitor Student Progress
   - 3.7 Scores and Reports

5. **Optional 4.0 Conclusion**
   - How the learner and teacher interfaces form one classroom workflow.

For each interface, include:
- Its purpose.
- Who uses it.
- Main controls.
- What data is shown.
- One screenshot.
- A short explanation of the user goal it supports.

---

## 15. Quick facts for accurate writing

- EMQuest is an electromagnetism learning app.
- It has student and teacher portals.
- It uses an 8-week campaign.
- Each week follows Learn -> Explore -> Simulate -> Play.
- Mastery is 80%.
- Week 1 mastery unlocks the rest of the student dashboard.
- Each week unlocks the next only after mastery.
- Each stage unlocks the next in order.
- There are 43 campaign multiple-choice questions.
- Week 8 has 8 MCQs plus a 2-point sentence-completion task.
- The app has 12 lessons and 13 assessments in total.
- Duo Mode = exactly 2 members.
- Group Mode = 3 or more members.
- The simulator is the only landscape screen.
- The simulator has Electric Field, Circuit Lab, and Spectrum Lab tabs.
- The Spectrum Lab compares two EM sources and shows their combined field.
- Short original audio effects play for taps, answers, unlocks, and completion.
- The app is portrait everywhere else.
- Progress and content are stored locally by default.
- A Supabase-backed build shares accounts, content, progress, and quest stages across devices.
- Teachers can edit content at runtime.
- Teachers can attach image and video URLs to lesson sections.
- There is no DOCX/file/clipboard content import.
- The app is built with Flutter and Material 3.
- The visual style is cosmic, playful, and game-like.
- Avatars are gender-neutral chibi characters.
- Light mode uses a white patterned backdrop; dark mode uses blue cosmic surfaces on branded screens.
- The current release is beta 19.
- The test suite has 35 passing tests.
- The analyzer is clean.

---

## 16. Glossary

**AppStore** - Local persistence service backed by SharedPreferences, with optional Supabase synchronization.
**AuthService** - Authentication service: local mock mode or Supabase Auth.
**Badge** - Achievement earned by mastering a campaign week.
**Campaign** - The eight-week EMQuest curriculum.
**Duo Mode** - Team quiz mode for exactly two students.
**Explore** - Guided activity stage after Learn.
**Field line** - Path showing the direction of an electric field.
**Final task** - Week 8 sentence-completion bonus.
**Group Mode** - Team quiz mode for three or more students.
**Learn** - Lesson-reading stage.
**Mastery** - An 80% or higher best attempt for a week.
**Play** - Mission quiz stage.
**ProgressEntry** - One saved quiz attempt with score, total, title, timestamp, and optional quest activity ID.
**QuestWeek** - Metadata for one campaign week.
**Simulate** - Stage that connects the lesson to the EM Simulator.
**Test probe** - Movable amber charge-like marker showing local field direction.
**Transverse wave** - A wave whose oscillation is perpendicular to propagation.
**Vacuum** - A region with no matter or extremely little matter.
