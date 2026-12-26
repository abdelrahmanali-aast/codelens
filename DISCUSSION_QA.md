# CodeLens — Discussion Questions and Answers

## General

**1. What is CodeLens?**
A Flutter app that lets developers explore GitHub repositories and users, bookmark repositories with notes, and build a shareable portfolio from their own repositories.

**2. Why did you choose a feature-first architecture?**
All the code of one feature is in one folder, split into `data` (where data comes from), `domain` (models) and `presentation` (screens and providers). It is easy to find and change things without touching other features.

**3. What is the repository layer?**
`GitHubRepository` sits between the screens and the API. Screens ask for `Repo` objects and do not know about URLs or JSON. If the API changes, only this layer changes.

## Flutter and Dart

**4. StatelessWidget vs StatefulWidget?**
A stateless widget depends only on its inputs. A stateful widget keeps its own changing state, such as text controllers or the current page of the onboarding.

**5. What are `ConsumerWidget` and `ConsumerStatefulWidget`?**
Riverpod versions of those widgets that give access to `ref`.

**6. Why do you call `dispose()`?**
To free controllers and timers so they do not leak memory.

**7. Why do you check `mounted` after `await`?**
The user may have left the screen while waiting. Using `context` of a removed widget causes errors.

**8. What is `Future` vs `Stream`?**
A Future gives one result later. A Stream gives many results over time, like the live list of saved repositories.

**9. What do `fromJson` and `toJson` do?**
`fromJson` converts a JSON map from the API or Firestore into a Dart object. `toJson` does the opposite so it can be saved.

## Riverpod

**10. Why Riverpod?**
It separates state from the UI, handles loading and error states with `AsyncValue`, and is easy to test by overriding providers.

**11. `ref.watch` vs `ref.read`?**
`watch` rebuilds the widget when the value changes. `read` gets the value once, for example inside a button callback.

**12. What are `family` and `autoDispose`?**
`family` creates a provider per parameter (one per username). `autoDispose` frees it when no screen uses it.

**13. How do you reload after an error?**
`ref.invalidate(provider)` throws away the old result and runs the provider again.

## REST API

**14. What is a REST API?**
A way to get data over HTTP using URLs. We only use `GET`, and the server answers with JSON.

**15. Which endpoints do you use?**
`/search/repositories`, `/repos/{owner}/{repo}`, `/users/{username}`, `/users/{username}/repos`, `/repos/{owner}/{repo}/readme`, `/repos/{owner}/{repo}/languages`.

**16. What is the rate limit and how do you handle it?**
Without a token: 60 requests per hour (search has its own limit of 10 per minute). We cache responses, debounce search, limit the language chart to 15 repositories, and show a clear message with the reset time.

**17. Why is there no token in the app?**
Anyone can unpack an APK and read it. The public API works without one.

**18. How does caching work?**
The response is saved in `shared_preferences` with the time. While it is fresh we return it without a request. If a request fails, we return the old copy.

**19. How does pagination work?**
We ask for 20 items per page. When the user scrolls near the bottom, `loadMore()` requests the next page and adds it to the list.

**20. What is debouncing?**
Waiting until the user stops typing (700 ms) before searching, using a `Timer`.

**21. How do you show the README?**
We ask GitHub for the HTML version (`Accept: application/vnd.github.html+json`), so Markdown is already converted, then `flutter_widget_from_html` draws it.

**22. How do you detect "no internet"?**
If Dio gets no response at all, we treat it as offline. With a response, we look at the status code.

## Firebase

**23. Which Firebase services do you use?**
Authentication, Cloud Firestore and Analytics, all on the free Spark plan.

**24. SQL vs Firestore?**
Firestore is a NoSQL document database: collections contain documents, and documents can contain sub-collections. There are no joins.

**25. What is your database structure?**
`users/{uid}`, `users/{uid}/saved_repositories/{repositoryId}`, `users/{uid}/portfolio/main`.

**26. Explain your security rules.**
A user can read and write only when signed in and only under the path that has their own uid. Everything else is denied.

**27. Are the rules enough if someone bypasses the app?**
Yes, rules run on Firebase servers, not in the app.

**28. Is it safe that the Firebase API key is in the app?**
The key only identifies the project. Data is protected by Authentication and security rules. We still keep the config files out of git, as the course requires.

**29. How does email verification work?**
After sign up we send a verification email and sign out. At login, a password account that is not verified is not allowed in, and the user can resend the email.

**30. How does GitHub sign-in work?**
Firebase opens GitHub's OAuth page. After the user agrees, GitHub returns to Firebase, which signs the user in. The client secret is stored in the Firebase console, never in the app.

**31. What is account linking?**
Adding a second sign-in method (GitHub) to the same Firebase user, with `linkWithProvider`.

**32. What do you track with Analytics?**
The programming language used in searches (`search_language` event).

**33. What happens to bookmarks when offline?**
Firestore saves them locally first and syncs when the internet returns.

## Features

**34. How do you calculate language percentages?**
GitHub returns bytes per language for each repository. We add them up and compute `language bytes × 100 / total`. Small languages are grouped into "Other".

**35. How is the order of portfolio projects saved?**
`projects` is an array in Firestore, and arrays keep their order.

**36. How does theme switching work?**
`themeModeProvider` holds light, dark or system. `MaterialApp` watches it, and the choice is saved in `shared_preferences`.

**37. Why does onboarding appear only once?**
We save `onboarding_seen = true` and the splash screen checks it.

## Testing

**38. How did you test the app?**
Unit tests for models, formatting, caching and error handling; widget tests for onboarding, search debounce and the error view; a script that checks the security rules on the Firebase emulator; and manual testing on an Android emulator.

**39. What could be improved?**
Arabic localization, an optional token for a higher rate limit, and a web version of the portfolio page.
