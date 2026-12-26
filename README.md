# StudyBuddy (screens, subjects and saving)

**Status: not yet compiled or run.** The first GitHub build is the first real check.

## Get the apps
1. Create a GitHub repository and upload everything in this folder, including `.github`.
2. Open the Actions tab and wait for `build`.
3. Download the APK, Linux and Windows files from the finished run.

If it fails, copy the red error text and send it back.

The APK is a test build signed with a temporary debug key. Do not publish it.
A later build has a different key, so uninstall the old one first.

## Run on your own computer (Flutter 3.50.4)
    flutter create --platforms=android,linux,windows --project-name studybuddy --org app.studybuddy .
    flutter run

## Edit lessons
Each subject is one file in `assets/content/`, listed in `index.json`. Edit a file, then run `python3 tools/check_content.py`.
`answer` counts from 0. Set `checked` to true only after a person has checked the lesson.

## Where the code is
- `lib/state.dart`: what the app remembers, saves and restores
- `lib/glass.dart`: colours and frosted panels
- `lib/screens/`: one file per group of screens

## Not built yet
Onboarding and placement quiz; drag, match, fill-in and predict quizzes; timed revision,
streaks, badges, plan shrinking; website and update check; offline AI.
