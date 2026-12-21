# EMQuest Submission

## 1. GitHub repository

https://github.com/KingSaludez/educmerge

The repository is public and contains:

- Complete Flutter source code in `lib/`
- Android, web, and Windows platform projects
- Tests in `test/`
- Documentation in `docs/`
- Setup and run instructions in `README.md`
- Database and storage setup in `supabase/`

## 2. Android APK

- Required filename: `EMquest.apk`
- Version: `1.0.0-beta.20+21`
- Size: 62,189,851 bytes
- SHA-256: `BC856A2399191DA5BD407A01E6CD26120A92792136F2542C1F78D197C683435A`

Local copies:

- `releases\EMquest.apk`
- `C:\Users\kings\Desktop\EMquest.apk`
- `C:\Users\kings\Downloads\EMquest.apk`

Stable public download:

https://github.com/KingSaludez/educmerge/raw/release-assets/EMQuest-latest.apk

The APK is generated with Flutter's release build and includes the Supabase
cloud configuration. It is installable on Android devices that allow
installation from the selected file manager or browser.

## 3. Google Drive upload

The APK must be uploaded manually to the designated Google Drive folder:

1. Open the Google Drive folder provided by the instructor.
2. Upload `EMquest.apk`.
3. Confirm the uploaded file keeps the exact name `EMquest.apk`.
4. Share the Drive link according to the instructor's instructions.

This environment does not have access to the student's Google Drive account,
so the upload itself must be completed by the student.

## 4. Verification before passing

- [ ] GitHub repository opens without signing in.
- [ ] README shows the project title, description, and setup commands.
- [ ] `EMquest.apk` is uploaded to the correct Google Drive folder.
- [ ] APK installs on an Android phone.
- [ ] App opens and teacher/student login works.
- [ ] One lesson and the simulator open successfully.
- [ ] Google Drive sharing permission is set as required.

## 5. Quality evidence

- `flutter analyze`: clean
- `flutter test`: 38 passing tests
- Backend auth, teacher permissions, student progress, and quest stages were
  tested against the Supabase project.
