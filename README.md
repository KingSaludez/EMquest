# EMQuest ⚡

**Repository:** https://github.com/KingSaludez/educmerge

An electromagnetism learning app built with Flutter for Android phones and
tablets (with Windows desktop available for development). Students follow an
8-week campaign, study lessons, take quizzes, practice drills, and play
together in duo and group sessions — while teachers manage all content and
teams.

## Complete system workflow

```
EMQuest — Open App
  Welcome screen with EMQuest logo
        ↓
  Login / Create Account  (mock online system, local persistence)
        ↓
  Select Account Type — Student Login or Teacher Login
        ↓
  ┌── STUDENT ──────────────────┐   ┌── TEACHER ───────────────────────┐
  │  Student Dashboard          │   │  Teacher Dashboard               │
  │   • 8-week EMQuest campaign │   │   • Manage lessons               │
  │   • Solo Mode               │   │   • Manage assessments           │
  │   • Duo Mode                │   │   • Manage practice & challenges │
  │   • Group Mode              │   │   • Manage groups                │
  │   • Lessons                 │   │   • Monitor student progress     │
  │   • Quizzes                 │   │   • View scores & reports        │
  │   • Practice                │   │                                  │
  │   • Simulator               │   │                                  │
  │   • Scores & Progress       │   │                                  │
  └─────────────────────────────┘   └──────────────────────────────────┘
```

### How Duo / Group Mode works

- The **teacher selects students** and forms them into named groups.
- A **2-member group** unlocks Duo Mode (head-to-head); **3+ members**
  unlocks Group Mode.
- During a session there is **one shared answer feed**: when any member
  submits an answer, every teammate sees it live. The **first answer
  submitted becomes the group's official answer** for that question.
- Teammates are simulated locally in this demo (no server yet) — the
  feed, timing, and scoring are all wired up and ready to be driven by
  a real backend later.

### Demo accounts

| Role     | Username       | Password  |
| -------- | -------------- | --------- |
| Teacher  | `teacher`      | `quest123`|
| Students | `student1` … `student4` | `quest123` |

### Install the Android app

Scan this QR code to download the latest Android APK:

![EMQuest APK download QR](docs/EMQuest-app-download-QR.png)

Direct link:
[Download the latest EMQuest APK](https://github.com/KingSaludez/educmerge/raw/release-assets/EMQuest-latest.apk)

The current Android build is `1.0.0-beta.20`. The APK is stored on the
`release-assets` branch so the source branch stays clean.

## Features

- **8-week EMQuest campaign** — the full class curriculum as weekly quests:
  Learn → Explore → Simulate → Play, with 8 lessons, 43 multiple-choice
  questions, a Week 8 sentence-completion task, 80% mastery gates, and a
  badge for every week
- **Sequential progression** — Week 1 is the only dashboard feature open at
  first; each completed stage unlocks the next, and mastering Week 1 opens
  the rest of the dashboard plus Week 2
- **Lessons** — 12 electromagnetism lessons: the 4 core EM labs (charge,
  fields, circuits, magnetism) plus the 8 campaign weeks; each section can
  include a teacher-added image URL and video URL
- **Quizzes** — 13 assessments, including the campaign missions and a mixed
  Grand Quiz
- **Practice** — short starred drills with instant feedback
- **Simulator** — a basic PhET-style electric field lab with draggable
  positive/negative charges, presets, charge strength, field lines, optional
  vector arrows, and a movable/releasable test probe; a Circuit Lab with
  voltage and resistance sliders, animated current, bulb brightness, and
  live current/power readouts; and an open-ended Spectrum Lab for comparing
  two EM sources, combining their fields, and exploring interference
- **Audio feedback** — short original sound effects for taps, correct answers,
  wrong answers, stage unlocks, and mission completion, controlled by the
  sound toggle in Settings
- **Progress** — every attempt is scored and persisted; students see
  charts and history, teachers see class averages and full reports
- **Teacher tools** — create, edit, publish, delete, and restore lessons,
  quizzes, and drills; build Duo and Group teams by selecting students

## Documentation

- `docs/EMQuest-HCI-UI.docx` — HCI UI document with annotated screenshots
- `docs/EMQuest_Application_Knowledge_Base.md` — complete app knowledge base
- `docs/EMQuest_AI_Handoff_Prompt.md` — concise AI project brief
- `docs/EMQuest_System_Design_Documentation.docx` — system design notes
- `docs/DEPLOYMENT.md` — GitHub and APK submission steps

## Repository and release

The source code and documentation are committed to Git. The Android APK is a
release artifact and is intentionally not committed to the source repository.
The web build is configured for Vercel through `vercel.json` and
`tool/vercel_build.sh`. See `docs/DEPLOYMENT.md` for the submission checklist.

## Setup

Requirements:
- Flutter 3.47.5 or newer
- Android SDK for the APK build
- Visual Studio C++ tools and Developer Mode only if running the Windows desktop target

Install dependencies:

```sh
flutter pub get
```

Optional cloud backend configuration:

```sh
flutter run `
  --dart-define=SUPABASE_URL=https://rnepbfpiqpqueuitecog.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=<publishable-key>
```

Without Supabase defines, the app uses its local mock backend. The database
schema and storage setup are documented in `docs/SUPABASE_SETUP.md`.

## Run it

Web preview:

```sh
flutter run -d chrome
```

Android device or emulator:

```sh
flutter run -d android
```

Android release build:

```sh
flutter build apk --release
```

Windows desktop preview:

```sh
flutter run -d windows
```

Requires:
- Visual Studio "Desktop development with C++" workload (Build Tools OK)
- Windows **Developer Mode** enabled (for plugin symlinks)

In VS Code: press **F5** and pick **"Flutter: Run on Windows"**.

## Test it

```sh
flutter analyze
flutter test
```

## Project layout

```
lib/
├── main.dart                       # Entry point, Material 3 theme
├── models/
│   ├── models.dart                 # Accounts, lessons, assessments, challenges,
│   │                               # progress, groups, quests, final task
│   └── avatar_outfit.dart          # Avatar clothing/accessory enums
├── data/
│   ├── em_content.dart             # Legacy EM labs + combined catalogue
│   └── quest_content.dart          # 8 campaign lessons, missions, badges
├── services/
│   ├── store.dart                  # SharedPreferences JSON persistence
│   ├── quest_progress.dart         # Best attempt, mastery, week unlock state
│   └── auth_service.dart           # Mock sign-in with simulated latency
├── widgets/
│   ├── app_backdrop.dart           # Light lattice / dark cosmic backdrop
│   ├── avatar_backgrounds.dart
│   ├── character_avatar.dart
│   ├── confirm_delete.dart
│   ├── question_editor.dart
│   └── settings_sheet.dart
└── screens/
    ├── welcome_screen.dart         # Cosmic artwork + Get Started
    ├── login_screen.dart           # Student/teacher tabs, login/create
    ├── character_creator_page.dart
    ├── student/                    # Dashboard, quests, lessons, quiz runner,
    │                               # practice, modes, simulator, scores, profile
    └── teacher/                    # Dashboard, content management, groups,
                                    # monitor, reports
```

## Going online later

Everything network-shaped lives behind two seams:

- `AuthService` - swap the simulated latency for real API calls
- `AppStore` - swap SharedPreferences for REST/Firebase/Supabase

A Supabase backend is now wired in for builds that provide:

```powershell
--dart-define=SUPABASE_URL=https://rnepbfpiqpqueuitecog.supabase.co
--dart-define=SUPABASE_PUBLISHABLE_KEY=<publishable-key>
```

Without those values the app keeps using the local mock backend. See
`docs/SUPABASE_SETUP.md` for the database schema and project setup.

The group answer feed already models live multiplayer semantics
(first answer wins, everyone sees each submission), so a real-time
backend can be plugged in without redesigning the UI.

## Ideas for next steps

- Real backend (Firebase/Supabase) for true cross-device multiplayer
- Teacher-hosted live sessions where the teacher drives questions
- Teacher view of per-week mastery across the campaign
- Week-specific simulations matched to each lesson
- Leaderboards and streaks
