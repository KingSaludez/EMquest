# Changelog

## 1.0.0-beta.25+26

- Added Manage Students to the teacher dashboard.
- Added student account creation, name/password editing, and removal.
- Added cloud student creation through a separate Supabase client.
- Added teacher profile update/delete policies.
- Added refresh actions to Manage Groups and Monitor Progress.
- Moved the student character above the activity tiles.
- Stabilized the Settings header and music percentage display.

## 1.0.0-beta.24+25

- Removed the live answer panel from Solo and Practice on phones.
- Reduced the Duo/Group answer feed to a smaller panel.
- Added a team lobby with online/ready states and a 5-1 countdown.
- Added assigned-team information to the assessment chooser.
- Added account deletion beside password viewing for local accounts.
- Added looping background music with a persistent 0-100 volume slider.

## 1.0.0-beta.23+24

- Made Duo and Group quizzes resolve immediately after the student answers.
- Added a refresh action and backend refresh to the Duo/Group mode screen.
- Added clear size-mismatch guidance with a switch between Duo and Group modes.
- Added 320x568 small-phone layout coverage and fixed the teacher snapshot overflow.
- Kept team member lists based on account IDs instead of display names.

## 1.0.0-beta.22+23

- Added edit and confirmed delete actions to Manage Groups.
- Added teacher password viewing for local accounts and a clear Supabase limitation message.
- Added a guard against placeholder Supabase API keys.
- Updated the repository URL after the GitHub project move.
- Regenerated the APK download QR code.

## 1.0.0-beta.21+22

- Added search and social-sharing metadata for the web app.
- Added an in-site Android APK download and QR dialog.
- Moved the student character to the side/middle of the dashboard.
- Added a points shop with locked avatar designs.
- Added a 50-point welcome gift for new accounts.
- Added visible progress-point rewards after quiz completion.
- Improved the iOS/PWA install metadata.

## 1.0.0-beta.20+21

- Changed lesson media from URL entry to real file selection.
- Added image and video uploads to Supabase Storage.
- Added the `lesson-media` storage bucket setup script.
- Kept inline image previews and external video playback for students.

## 1.0.0-beta.19+20

- Added a larger character display to the student dashboard.
- Added teacher-managed image and video URLs to every lesson section.
- Added inline lesson image display with loading and error states.
- Added a student video action that opens the teacher-provided link.
- Added lesson media model support and tests.

## 1.0.0-beta.18+19

- Replaced the spectrum matching game with an open-ended Spectrum Lab.
- Added two adjustable EM sources with wavelength, amplitude, and phase controls.
- Added a combined-field waveform and live band, wavelength, frequency, and energy readouts.
- Added explanations for constructive interference, destructive interference, and beat patterns.
- Added same-wave, out-of-phase, visible-plus-UV, and radio-plus-gamma presets.

## 1.0.0-beta.17+18

- Redesigned the student dashboard with a light card-based layout.
- Added a navigation rail for wide screens with locked lesson, quiz, practice, and simulation entries.
- Added an XP header, continue-quest card, activity tiles, campaign progress, badge count, and avatar summary.

## 1.0.0-beta.16+17

- Added a draggable electromagnetic-spectrum builder to the simulator.
- Added seven wave cards, wavelength slots, tap-to-place support, and a wave visualization.
- Added original sound effects for taps, correct answers, wrong answers, unlocks, and completion.
- Added audio assets and the Settings sound-toggle integration.

## 1.0.0-beta.15+16

- Added Vercel web deployment configuration.
- Added a pinned Flutter build script for Vercel.
- Added optional Supabase cloud authentication and shared progress sync.
- Added the Supabase database schema and setup documentation.
- Added Supabase demo accounts and verified teacher/student permissions.
- Improved iOS home-screen/PWA metadata.

## 1.0.0-beta.14+15

- Upgraded the EM Simulator into a basic PhET-style interactive lab.
- Added draggable positive and negative charges.
- Added dipole, like-charge, single-positive, and single-negative presets.
- Added selected-charge strength control and charge-sign flipping.
- Added optional field vector arrows; field lines remain on by default.
- Added a movable amber test probe with a live field readout.
- Added probe release motion with start/stop control.
- Added dynamic "Try this" prompts based on the current charge setup.
- Connected the simulator to the current quest week with an optional context label.
- Improved the Circuit Lab with animated current, bulb brightness, and live current/power feedback.

## 1.0.0-beta.13+14

- Finalized deployment build.
- Added full simulator coverage to the automated tests.

## 1.0.0-beta.12+13

- Added full sequential progression.
- Locked dashboard learning tools until Week 1 mastery.
- Locked each quest stage until the previous stage is completed.
- Persisted Learn, Explore, and Simulate completion per student and week.

## 1.0.0-beta.11+12

- Added theme-aware branded backdrops.
- Light mode uses a white diamond-lattice background.
- Dark mode keeps the blue cosmic night-sky gradient.
- Improved light-mode readability on the login screen and dashboard avatar labels.

## 1.0.0-beta.10+11

- Added the complete 8-week EMQuest campaign.
- Added 8 campaign lessons and 8 campaign assessments.
- Added 43 multiple-choice questions.
- Added the Week 8 sentence-completion task.
- Added 80% mastery gates, badges, best-attempt tracking, and retry-missed questions.
- Added the quest map, weekly stage flow, and badge case.
