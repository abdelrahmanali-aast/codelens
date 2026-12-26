# Demo video

A recorded walkthrough is in [demo/codelens_demo.mp4](demo/codelens_demo.mp4). It was recorded on an Android
emulator using the Firebase **emulators** and a test account, with live GitHub data. It shows onboarding,
login, Home, Search, Repository Details, Saved, Portfolio Preview and the light/dark themes. It has no sound,
and it does not show Google or GitHub sign-in (those need a real Firebase project).

## Recording your own (2–3 minutes)

Start a recording on the phone's screen recorder, or with a USB phone / emulator:

```powershell
adb shell screenrecord --time-limit 180 /sdcard/demo.mp4
```

```powershell
adb pull /sdcard/demo.mp4
```

Suggested order:

1. First launch: splash and the three onboarding slides.
2. Sign up, open the verification email, log in. Then show Google and GitHub sign-in.
3. Home, then Search with a language filter and sorting.
4. Open a repository: stars, languages, README, bookmark.
5. Developer profile and the languages chart.
6. Saved: add and edit a note, remove and undo.
7. Portfolio: load your username, pick and reorder projects, bio, preview, share.
8. Profile: link GitHub, light and dark theme, logout.
9. Turn on airplane mode and search something new to show the offline screen.
10. In the Firebase console show the users, the Firestore documents and the rules.
