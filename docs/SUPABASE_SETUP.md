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

## 5. First accounts

After the integration is connected, create the first teacher account through
the app's Create Account screen. Then create student accounts or let students
register. Existing local-only accounts are not migrated automatically because
their passwords must be re-entered through Supabase Auth.
