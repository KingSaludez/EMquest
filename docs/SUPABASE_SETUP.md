# Supabase setup

Project URL: `https://rnepbfpiqpqueuitecog.supabase.co`

The publishable key is configured at build time and must not be committed to
this repository.

## 1. Create the database objects

1. Open the Supabase dashboard for the project.
2. Open **SQL Editor**.
3. Paste the contents of `supabase/schema.sql`.
4. Run the query.
5. Confirm that `profiles`, `app_content`, `progress_entries`, and
   `quest_stages` appear under **Table Editor**.

## 1b. Create the lesson-media storage bucket

The teacher image/video upload uses Supabase Storage.

1. Open **SQL Editor** again.
2. Paste the contents of `supabase/storage.sql`.
3. Run it once.

This creates the public `lesson-media` bucket with a 50 MB file limit and
teacher-only upload/update/delete policies.

## 1c. Teacher student-management policies

Run `supabase/teacher_students.sql` once in the SQL Editor. This lets a teacher
update student display names and remove student profiles from EMQuest.
Supabase Auth identities remain admin-managed and password changes for other
users are not possible from the app with a publishable key.

## 2. Configure authentication

For classroom testing, open:

**Authentication -> Providers -> Email**

Turn off **Confirm email** so newly created student and teacher accounts can
sign in immediately. Leave the rest of the email settings at their defaults.

## 3. Account model

Supabase Auth owns the password. The app maps a username to an internal email:

`<username>@emquest.local`

The `profiles` table stores the username, display name, role, avatar, and
progress points. Passwords are never stored in the app database.

## 4. App configuration

The app reads these values from Dart defines:

```powershell
flutter run `
  --dart-define=SUPABASE_URL=https://rnepbfpiqpqueuitecog.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=<publishable-key>
```

For Vercel, add `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` as environment
variables in the project settings. The build script passes them to Flutter.

For the Android APK, rebuild with the same `--dart-define` values.

Never put the Supabase secret or `service_role` key in the app, the repository,
or the Vercel environment used by the client.

## 5. Accounts

The current Supabase project has the demo accounts:

| Role | Username | Password |
| --- | --- | --- |
| Teacher | `teacher` | `quest123` |
| Students | `student1` ... `student4` | `quest123` |

Create additional accounts through the app's Create Account screen. Existing
local-only accounts are not migrated automatically because their passwords must
be re-entered through Supabase Auth.

## 6. Verification status

The current project has been checked end to end:

- Auth sign-up and sign-in succeed.
- The profile trigger creates rows in `profiles`.
- The teacher can update `app_content`.
- A student can insert progress and quest-stage rows.
- The teacher can read the student's progress and quest stages.
