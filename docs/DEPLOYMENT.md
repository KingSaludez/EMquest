# Deployment and Submission Guide

## Required submission items

1. **GitHub Repository** containing the project source code and documentation.
2. **Android APK** of the EMQuest application.

The repository is prepared locally. The APK is a release artifact and is not
committed to the source repository.

---

## 1. GitHub repository

### Current local state

The project folder is initialized as a Git repository with an initial commit.
There is no GitHub remote yet.

### Create the remote repository

1. Sign in to GitHub.
2. Create a new repository, for example `emquest`.
3. Do **not** initialize it with a README, `.gitignore`, or license because
   those files already exist locally.
4. Copy the repository URL.

### Connect and push

Replace `<username>` and `<repository>` with your GitHub values:

```powershell
git remote add origin https://github.com/<username>/<repository>.git
git branch -M main
git push -u origin main
```

If Git asks for credentials, sign in with GitHub or use the GitHub Desktop app.

### Verify the repository contains

- `lib/` source code
- `test/` automated tests
- `android/`, `web/`, `windows/` platform folders
- `assets/`
- `README.md`
- `docs/` documentation
- `pubspec.yaml` and `pubspec.lock`
- `.github/workflows/flutter.yml` CI workflow

The `build/`, `.dart_tool/`, `releases/`, and `apk_share/` folders are ignored.

---

## 2. Vercel web deployment

The repository is connected to Vercel through GitHub. The project includes:

- `vercel.json` - Vercel build settings.
- `tool/vercel_build.sh` - installs Flutter 3.47.5 when needed, runs
  `flutter pub get`, and builds the web app.

Vercel settings:

| Setting | Value |
| --- | --- |
| Framework preset | Other |
| Root directory | `.` |
| Install command | Handled by `vercel.json` |
| Build command | `bash tool/vercel_build.sh` |
| Output directory | `build/web` |

Every push to the connected production branch should trigger a new Vercel
deployment. The public URL is shown in the Vercel project dashboard.

For the Supabase backend, add these environment variables in Vercel:

```text
SUPABASE_URL=https://rnepbfpiqpqueuitecog.supabase.co
SUPABASE_PUBLISHABLE_KEY=<publishable-key>
```

Do not add a `service_role` or secret key to Vercel.

The web app still uses local per-device storage when Supabase variables are
missing. Hosting it online does not add shared accounts by itself; the
Supabase-backed build does.

---

## 3. Android APK

### Current APK

- File: `releases\EMQuest-v1.0.0-beta.23.apk`
- Also copied to:
  - `C:\Users\kings\Desktop\EMQuest-v1.0.0-beta.23.apk`
  - `C:\Users\kings\Downloads\EMQuest-v1.0.0-beta.23.apk`
- Version: `1.0.0-beta.23+24`
- Size: 62,355,176 bytes
- SHA-256:
  `565FE03C113BA22DF332B59C63128F4DBED90A8AD43E8D3D83196565C139641A`

### Rebuild the APK

```powershell
flutter pub get
flutter test
flutter build apk --release
```

The output is:

```text
build\app\outputs\flutter-apk\app-release.apk
```

Copy it to a clear name if needed:

```powershell
Copy-Item "build\app\outputs\flutter-apk\app-release.apk" "releases\EMQuest-v1.0.0-beta.23.apk"
```

### Attach the APK to a GitHub Release

**Option A: GitHub website**

1. Open the repository on GitHub.
2. Select **Releases**.
3. Select **Draft a new release**.
4. Create a tag such as `v1.0.0-beta.23`.
5. Title it `EMQuest v1.0.0-beta.23`.
6. Attach `EMQuest-v1.0.0-beta.23.apk`.
7. Publish the release.

**Option B: GitHub CLI**

If `gh` is installed and signed in:

```powershell
gh release create v1.0.0-beta.23 `
  "releases\EMQuest-v1.0.0-beta.23.apk" `
  --title "EMQuest v1.0.0-beta.23" `
  --notes "EMQuest Android beta with the finalized interactive simulator."
```

### Install and verify on Android

1. Copy the APK to the Android device.
2. Allow installation from the file manager if prompted.
3. Install the APK.
4. Open EMQuest.
5. Test student login:
   - Username: `student1`
   - Password: `quest123`
6. Test teacher login:
   - Username: `teacher`
   - Password: `quest123`
7. Open the simulator and check both tabs in landscape.

---

## 4. Final submission checklist

- [ ] GitHub repository is public or shared with the instructor.
- [ ] Repository includes source code and documentation.
- [ ] Vercel deployment is live and opens the EMQuest web app.
- [ ] `README.md` explains the app, accounts, build, and test commands.
- [ ] `docs/` includes the HCI document and knowledge base.
- [ ] APK is attached to a GitHub Release or submitted directly.
- [ ] APK installs and opens on Android.
- [ ] Student and teacher accounts both work.
- [ ] Simulator opens in landscape and returns to portrait.
- [ ] Final APK hash is recorded.

---

## 5. Verification commands

```powershell
flutter analyze --no-pub
flutter test --no-pub
flutter build apk --release --no-pub
Get-FileHash "releases\EMQuest-v1.0.0-beta.23.apk" -Algorithm SHA256
```
