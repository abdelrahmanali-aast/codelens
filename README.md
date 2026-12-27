# CodeLens — GitHub Explorer & Developer Portfolio

Flutter app for the course **Professional Training in Mobile Applications** (Project 16), AASTMT.
**Student:** Abdelrahman Ali Elhawary — **ID:** 241008170

Discover popular repositories, search GitHub, explore developers, bookmark projects with notes, and build a portfolio from your own repositories.

## Screens

Splash · Onboarding · Login · Sign Up · Home · Search · Repository Details · Developer Profile · Languages Chart · Saved · Portfolio Builder · Portfolio Preview · Profile & Settings

## Screenshots

Taken on an Android emulator with live GitHub data and the Firebase emulators.

<table>
<tr><td align="center"><img src="screenshots/01_splash.png" width="240" alt="Splash"><br>Splash</td><td align="center"><img src="screenshots/02_onboarding.png" width="240" alt="Onboarding"><br>Onboarding</td><td align="center"><img src="screenshots/03_login.png" width="240" alt="Login"><br>Login</td></tr>
<tr><td align="center"><img src="screenshots/04_signup.png" width="240" alt="Signup"><br>Signup</td><td align="center"><img src="screenshots/05_home.png" width="240" alt="Home"><br>Home</td><td align="center"><img src="screenshots/06_search.png" width="240" alt="Search"><br>Search</td></tr>
<tr><td align="center"><img src="screenshots/07_details.png" width="240" alt="Details"><br>Details</td><td align="center"><img src="screenshots/08_developer.png" width="240" alt="Developer"><br>Developer</td><td align="center"><img src="screenshots/09_languages.png" width="240" alt="Languages"><br>Languages</td></tr>
<tr><td align="center"><img src="screenshots/10_saved.png" width="240" alt="Saved"><br>Saved</td><td align="center"><img src="screenshots/11_portfolio_builder.png" width="240" alt="Portfolio Builder"><br>Portfolio Builder</td><td align="center"><img src="screenshots/12_portfolio_preview.png" width="240" alt="Portfolio Preview"><br>Portfolio Preview</td></tr>
<tr><td align="center"><img src="screenshots/13_settings.png" width="240" alt="Settings"><br>Settings</td><td align="center"><img src="screenshots/14_light_theme.png" width="240" alt="Light Theme"><br>Light Theme</td><td align="center"><img src="screenshots/15_offline.png" width="240" alt="Offline"><br>Offline</td></tr>
</table>

## Tech stack

Flutter (Material 3), Riverpod, Dio, GitHub REST API, Firebase Authentication, Cloud Firestore, Firebase Analytics, fl_chart, share_plus, flutter_widget_from_html, shared_preferences, flutter_native_splash, smooth_page_indicator, shimmer.

## Project structure

```
lib/
  core/       API client and cache, theme, shared widgets
  features/   one folder per feature, split into data / domain / presentation
test/         unit and widget tests
firestore.rules
```

## Requirements

- Flutter 3.32 or newer, Android SDK, JDK 17+
- Node.js (for the Firebase CLI)

## Installation

```powershell
flutter pub get
```

The Firebase keys are not in the repository, so create the config files once (below). To only compile and run the tests without Firebase:

```powershell
Copy-Item lib/firebase_options.example.dart lib/firebase_options.dart
```

## Firebase setup (once)

1. Install the tools and sign in:
   ```powershell
   npm install -g firebase-tools
   ```
   ```powershell
   dart pub global activate flutterfire_cli
   ```
   ```powershell
   firebase login
   ```
2. In the [Firebase console](https://console.firebase.google.com) create a project (free **Spark** plan). Google Analytics must be **enabled**.
3. Connect the app (creates `lib/firebase_options.dart` and `android/app/google-services.json`):
   ```powershell
   flutterfire configure --platforms=android --android-package-name=com.abdelrahman.codelens
   ```
   If `flutterfire` is not found, add `%LOCALAPPDATA%\Pub\Cache\bin` to PATH.

   Also add a **Web app** in Project settings → Your apps. Without it the verification email link can have an empty `apiKey` and fail with "The selected page mode is invalid".
4. **Authentication → Sign-in method**: enable **Email/Password**, **Google** (choose a support email) and **GitHub**.
5. **GitHub OAuth app** (for GitHub sign-in): GitHub → Settings → Developer settings → [OAuth Apps](https://github.com/settings/developers) → *New OAuth App*.
   - Homepage URL: `https://<project-id>.firebaseapp.com`
   - Authorization callback URL: the one Firebase shows in the GitHub provider panel (`https://<project-id>.firebaseapp.com/__/auth/handler`)
   - Copy the **Client ID** and **Client secret** into the Firebase GitHub provider panel. Never put the secret in the code.
6. **SHA fingerprints** (required for Google and GitHub sign-in on Android):
   ```powershell
   & "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -list -v -keystore "$env:USERPROFILE\.android\debug.keystore" -alias androiddebugkey -storepass android
   ```
   Add the **SHA-1** and **SHA-256** in Project settings → Your apps → Android app, then run `flutterfire configure` again so `google-services.json` is updated.
7. **Firestore Database** → create it (production mode), then publish the rules:
   ```powershell
   firebase deploy --only firestore:rules --project <project-id>
   ```

## Run and build

```powershell
flutter run
```

```powershell
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. It is signed with the debug key of the computer that built it, which is fine for coursework (not for the Play Store).

### Running without a Firebase project (local emulators)

For local testing only. Debug builds only.

```powershell
npx firebase-tools@15 emulators:start --project demo-codelens
```

```powershell
flutter run --dart-define=USE_EMULATOR=true
```

## Tests

```powershell
flutter analyze
```

```powershell
flutter test
```

## GitHub API notes

The app uses no token, so GitHub allows 60 requests per hour (search: 10 per minute). Responses are cached on the device, search is debounced, and the language chart uses at most 15 repositories. When the limit is reached the app says when to try again.

## Firestore data

```
users/{uid}                                   name, email, githubUsername
users/{uid}/saved_repositories/{repositoryId} repo, note, savedAt
users/{uid}/portfolio/main                    githubUsername, bio, projects (ordered)
```

See [PROJECT_EXPLANATION_AR.md](PROJECT_EXPLANATION_AR.md), [DISCUSSION_QA.md](DISCUSSION_QA.md) and [DEMO.md](DEMO.md).
