# firebase_check — Lab 13, Part 6 (T21–T22)

Part 6 is **individual work**. It connects a throwaway Flutter project to a
Firebase project created with **your own Google account**, so the next lab can
start straight away. Nobody else can do this step for you: the Firebase
project, the `firebase_options.dart` file and the two screenshots all have to
come from your own account.

`lib/main.dart` is already written exactly as T22 asks. The one file that is
missing is `lib/firebase_options.dart`, because `flutterfire configure`
generates it from *your* Firebase project — it is never typed by hand and it
is never shared between students.

## T21 — register, create, connect

1. Sign in at <https://console.firebase.google.com> with your Google account
   and create a new Firebase project.
2. Install the CLIs and run the configure step from this directory:

```bash
npm install -g firebase-tools
```

```bash
firebase login
```

```bash
dart pub global activate flutterfire_cli
```

```bash
cd lab13/firebase_check && flutterfire configure
```

   Pick the project you just created, then choose the platforms you run on
   (Android / iOS / Web). It writes `lib/firebase_options.dart`.

## T22 — initialise Firebase

`lib/main.dart` already calls `Firebase.initializeApp` before `runApp`, with
`WidgetsFlutterBinding.ensureInitialized()` first. Once
`firebase_options.dart` exists, run it:

```bash
cd lab13/firebase_check && flutter run
```

The app must start with **no Firebase initialisation errors** in the console
and show `Firebase connected`.

## Checkpoint

Put both screenshots in `lab13/screenshots/`:

* `firebase-console.png` — Firebase console, **Project settings → Your apps**,
  with your own account visible and the registered Flutter app listed.
* `app-running.png` — the app running with no Firebase errors in the console.

Then commit and tag:

```bash
git add lab13/firebase_check lab13/screenshots && git commit -m "Lab 13 Part 6: Firebase setup" && git tag p6-firebase && git push origin main --tags
```

## Why `firebase_options.dart` is not in this repository

1. **Generated, not typed.** It holds the keys and ids of each registered app.
   Run `flutterfire configure` again after adding a platform instead of
   editing the file by hand.
2. **Individual.** A `firebase_options.dart` shared between two students
   scores zero for both (grading rule 7).
