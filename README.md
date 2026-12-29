<p align="center">
  <img src="assets/images/school_logo.svg" alt="Logo of The Companions School" width="120">
</p>

<h1 align="center">The Companions School · Les Compagnons</h1>

<p align="center">
  The mobile app of a Quran school, for its students, teachers and parents.
</p>

<p align="center">
  <a href="https://github.com/Pryassin/quran-school-app/actions/workflows/flutter.yml"><img alt="Flutter CI" src="https://github.com/Pryassin/quran-school-app/actions/workflows/flutter.yml/badge.svg?branch=dev"></a>
  <img alt="Flutter 3.50" src="https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white">
  <img alt="Dart 3.14" src="https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white">
  <img alt="Android" src="https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white">
  <img alt="English and French" src="https://img.shields.io/badge/Languages-English%20%7C%20French-555">
</p>

Homework, grades, attendance, schedules and school news in one place. Everyone uses the same app and logs in with the
account the school gave them. The app then shows the screens for their role.

**Status:** ready for a first trial at the school. Tested on Android.

## Contents

- [Features](#features)
- [How it fits together](#how-it-fits-together)
- [Getting started](#getting-started)
- [Tests](#tests)
- [Build the app for users](#build-the-app-for-users)
- [Project structure](#project-structure)
- [Conventions](#conventions)
- [Known limits](#known-limits)

## Features

### Students

| Feature | What a student can do |
|---|---|
| **Homework** | See each assignment with its instructions, files, due date and status |
| **Sending homework** | Write a formatted answer, add photos and PDFs, and check everything before sending |
| **Progress** | See grades, the average and the teacher's remarks |
| **Attendance** | See missed classes, month by month |
| **Schedule** | See the lessons of each day |
| **Groups and courses** | See their groups, teachers and enrolled courses |

### Teachers

| Feature | What a teacher can do |
|---|---|
| **Assignments** | Create, preview, change and delete homework, with formatted instructions and files |
| **Grading** | See which groups have homework waiting, read what was sent, give a grade from 0 to 100 with feedback, and change it later |
| **Attendance** | Mark who is absent, correct a past day, and copy the attendance to other subjects of the same class |
| **Groups and schedule** | See their subjects, groups and lessons |

### Parents

| Feature | What a parent can do |
|---|---|
| **Several children** | Choose a child once, and every tab follows |
| **Homework** | See what is still to send, and read each assignment (only the student can send it) |
| **Progress and attendance** | See grades, remarks, and every class followed or missed |
| **Agreement** | Read what the school keeps and agree or refuse for each child, before the rest of the app opens |
| **Change of mind** | Read, withdraw or give an agreement again at any time from the profile |

### Everyone

- **School news** on the home screen of students and parents
- **Profile** with contact details and a photo
- **English and French**, following the phone or chosen in the profile
- **Light and dark mode**, following the phone or chosen in the profile
- **Stays logged in**, with the session in the phone's encrypted storage; the password is never saved
- **Account deletion** can be requested from the app, and the request can be cancelled
- **PDF and photo viewer** for homework files
- **Large text** and small phones are supported and tested

Admins do not use this app. They have their own website, which is in the server project.

## How it fits together

```mermaid
flowchart LR
    A["Mobile app<br/>(this project)"] -->|HTTPS| C["Server<br/>.NET API"]
    B["Admin website<br/>React"] -->|HTTPS| C
    C --> D[("PostgreSQL")]
```

The server and the admin website are in
[Education-Management-Assahaba](https://github.com/Pryassin/Education-Management-Assahaba).
The server checks every permission itself: what the app hides or shows is only for comfort.

| Part | Package |
|---|---|
| State | [`flutter_riverpod`](https://pub.dev/packages/flutter_riverpod) |
| Navigation | [`go_router`](https://pub.dev/packages/go_router) |
| Requests | [`dio`](https://pub.dev/packages/dio) |
| Encrypted storage | [`flutter_secure_storage`](https://pub.dev/packages/flutter_secure_storage) |
| Files and photos | [`file_picker`](https://pub.dev/packages/file_picker), [`image_picker`](https://pub.dev/packages/image_picker) |
| PDF viewer | [`pdfrx`](https://pub.dev/packages/pdfrx) |

## Getting started

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or newer, an Android phone or emulator, and the
server running on your computer. To start the server, use the
[`dev` branch of its project](https://github.com/Pryassin/Education-Management-Assahaba/tree/dev).

Development happens on `dev`, so clone that branch:

```bash
git clone -b dev https://github.com/Pryassin/quran-school-app.git
cd quran-school-app
flutter pub get

# Lets the phone reach the server on your computer
adb reverse tcp:5102 tcp:5102

flutter run
```

The app looks for the server at `http://localhost:5102`. For another address:

```bash
flutter run --dart-define=API_BASE_URL=https://school.example.com
```

## Tests

```bash
flutter test
flutter analyze
dart format --output=none --set-exit-if-changed lib test
```

The tests use a fake server and invented people, so they need no phone and no internet. They also check that every text
has a French translation, and that screens fit a small phone with large text.

GitHub Actions runs the same checks on every push to `dev` and `main`, and on every pull request. The file is
`.github/workflows/flutter.yml`.

## Build the app for users

1. Create a signing key once, and keep a copy in a safe place. Phones only accept updates signed with the same key.

   ```bash
   keytool -genkey -v -keystore ~/school-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias school
   ```

2. Create `android/key.properties` with the path of your key and the passwords you chose in step 1. Replace every
   value in `<...>`. Git ignores this file. **Never commit it, or the key.**

   ```properties
   storeFile=<full path of school-key.jks>
   storePassword=<password of the key file>
   keyAlias=school
   keyPassword=<password of the key>
   ```

   On Windows, write the path with `/`. In a password, write `\\` for each `\`.

3. Raise `version` in `pubspec.yaml`, then build with the address of the real server:

   ```bash
   flutter build apk --release --dart-define=API_BASE_URL=https://school.example.com
   ```

The file is `build/app/outputs/flutter-apk/app-release.apk`. The address is written inside the app, and a release only
starts with an `https` address.

## Project structure

```text
lib/
├── core/        Theme, translations, navigation, requests, storage and common widgets
├── features/    One folder for each part of the app
│   ├── agreements/   Parent agreement and privacy policy
│   ├── auth/         Login and session
│   ├── parent/
│   ├── profile/
│   ├── student/
│   └── teacher/
└── shared/      Models, screens and widgets used by several roles
test/            Same folders as lib/, and the fake server in support/
```

A feature has up to three layers: `data/` talks to the server, `providers/` keeps the state, and `presentation/` has
the screens.

## Conventions

- **Texts:** write `t('English text')` and add the French one in `lib/core/l10n/french.dart`. A test fails without it.
  What people type, such as homework and news, is never translated.
- **Colours and sizes:** use `lib/core/theme/`, so that dark mode works.
- **Branches:** work on `dev`. `main` only receives versions that are ready, through a pull request.
- **Test data:** invented people only.

## Known limits

- The app needs the internet to load and send school data.
- A file can be up to 10 MB, and one homework can have up to 20 files.
- People cannot change their own password in the app; the school does it for them.
- The iPhone version has not been tested.
