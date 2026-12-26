# شرح مشروع CodeLens بالمصري

**الطالب:** Abdelrahman Ali Elhawary — **ID:** 241008170 — **AASTMT**
**المادة:** Professional Training in Mobile Applications — **Project 16**

---

## 1. التطبيق بيعمل إيه؟

CodeLens تطبيق للمبرمجين: بتشوف أشهر المشاريع (repositories) على GitHub الأسبوع ده، بتدور بالكلمة أو بلغة البرمجة، بتقرا الـ README، بتشوف بروفايل أي developer، بتحفظ مشاريع وتكتب عليها ملاحظات، وبتعمل **portfolio** من أحسن مشاريعك وتشاركه.

عندنا مصدرين للبيانات:

| المصدر | فيه إيه |
|---|---|
| GitHub REST API | المشاريع، المبرمجين، الـ README، اللغات (قراءة بس) |
| Firebase | حسابات المستخدمين، المحفوظات، الملاحظات، الـ portfolio |

---

## 2. تقسيم المشروع (Feature-first)

```
lib/
  main.dart              بداية التطبيق وتشغيل Firebase
  app.dart               MaterialApp والثيم
  core/                  حاجات مشتركة بين كل الشاشات
    network/             الاتصال بـ GitHub + الكاش + الأخطاء
    services/            Analytics و الكتابة في Firestore
    theme/               ألوان Light و Dark
    utils/               دوال صغيرة (تنسيق الأرقام، نسب اللغات)
    widgets/             shimmer، شاشة الخطأ، اللوجو، الشارت
    providers.dart       الثيم و SharedPreferences و الـ API
  features/
    auth/ repositories/ developer/ saved/ portfolio/
    splash/ onboarding/ home/ settings/
```

جوه كل feature:

- **domain**: الـ models (شكل البيانات).
- **data**: الكود اللي بيجيب ويحفظ البيانات.
- **presentation**: الشاشات والـ providers.

(الـ features اللي مالهاش بيانات خاصة، زي splash، فيها presentation بس.)

**ليه كده؟** عشان لو عايز تعدل حاجة في المحفوظات مثلاً تلاقي كل حاجة تخصها في فولدر واحد.

---

## 3. الـ GitHub API

الـ Base URL: `https://api.github.com` ومن غير أي token.

| Endpoint | بنستخدمه في |
|---|---|
| `GET /search/repositories` | Home و Search |
| `GET /repos/{owner}/{repo}` | تفاصيل المشروع |
| `GET /users/{username}` | بروفايل المبرمج والـ Preview |
| `GET /users/{username}/repos` | مشاريع المبرمج، الشارت، الـ Builder |
| `GET /repos/{owner}/{repo}/readme` | الـ README |
| `GET /repos/{owner}/{repo}/languages` | اللغات |

### الأماكن المهمة في الكود

- `core/network/github_api.dart` — دالة `get()`:
  1. لو فيه نسخة **حديثة** في الكاش، ترجعها من غير ما تكلم النت.
  2. لو لأ، تعمل request بـ **Dio**.
  3. لو الـ request فشل (مفيش نت أو الـ limit خلص) وفيه نسخة **قديمة**، ترجع القديمة.
  4. لو مفيش، ترمي `ApiException` فيها رسالة مفهومة.
- `features/repositories/data/github_repository.dart` — ده الـ **Repository layer**: بياخد الـ JSON ويحوله لـ objects زي `Repo` و `Developer`.

### الـ Rate limit

من غير token، GitHub بيسمح بـ **60 request في الساعة** (والـ search ليه حد منفصل: 10 في الدقيقة). عشان كده:

- بنعمل **caching** في `shared_preferences`.
- بنعمل **debounce** في البحث.
- الشارت بيحسب آخر 15 مشروع بس (كل مشروع = request).
- لو الحد خلص بنقول للمستخدم يرجع الساعة كام (بنقراها من الـ header `x-ratelimit-reset`).

### إيه هو الـ Debounce؟

بدل ما نبعت request مع كل حرف، بنستنى المستخدم يبطل كتابة 700 ملي ثانية (`Timer` في `search_screen.dart`). كل حرف جديد بيلغي الـ timer القديم.

---

## 4. Firebase

### Authentication

كله في `features/auth/data/auth_service.dart`:

| الدالة | بتعمل إيه |
|---|---|
| `signUp` | تعمل الحساب، تكتب `users/{uid}`، تبعت إيميل تأكيد، وتعمل logout |
| `signIn` | تدخل، ولو الإيميل مش متأكد ترمي `EmailNotVerifiedException` |
| `signInWithGoogle` | تاخد `idToken` من Google وتدخل بيه Firebase |
| `signInWithGitHub` | OAuth عن طريق Firebase (بتفتح المتصفح) |
| `linkGitHub` | تربط GitHub بحساب داخل فعلاً |
| `sendPasswordReset` | إيميل تغيير الباسورد |

`authErrorMessage()` بتحول أكواد أخطاء Firebase لرسائل مفهومة.

### Firestore

```
users/{uid}                                  الاسم، الإيميل، githubUsername
users/{uid}/saved_repositories/{repoId}      بيانات المشروع + note + savedAt
users/{uid}/portfolio/main                   githubUsername + bio + projects (بالترتيب)
```

ترتيب المشاريع محفوظ لأنها **list**، والـ list بتحافظ على الترتيب.

### Security Rules (`firestore.rules`)

```
match /users/{uid}/{document=**} {
  allow read, write: if request.auth != null && request.auth.uid == uid;
}
```

يعني: لازم تكون عامل login، ولازم الـ uid بتاعك هو نفس الـ uid اللي في المسار. غير كده مرفوض.

### Analytics

في `core/services/analytics_service.dart`: لما حد يدور بلغة معينة بنسجل event اسمه `search_language` وفيه اسم اللغة. كده نعرف أكتر لغات الناس بتدور عليها.

### Offline

Firestore بيحفظ نسخة على الموبايل، فلو مفيش نت الكتابة بتتسجل وتتبعت بعدين. دالة `queuedWrite` بتمنع الشاشة إنها تفضل مستنية.

---

## 5. Riverpod

Riverpod هو الـ **state management**: بيخلي البيانات بره الشاشات، ولما تتغير الشاشة اللي بتتفرج عليها تترسم تاني.

| النوع | استخدمناه في |
|---|---|
| `Provider` | خدمات ثابتة زي `githubApiProvider` |
| `FutureProvider` | تحميل مرة واحدة: تفاصيل مشروع، README |
| `StreamProvider` | بيانات بتتغير لوحدها: المستخدم، المحفوظات |
| `NotifierProvider` | الثيم |
| `AsyncNotifierProvider` | الـ pagination والـ portfolio |

- `ref.watch` = اقرا القيمة واعمل rebuild لما تتغير.
- `ref.read` = اقرا مرة واحدة (جوه الزراير).
- `ref.invalidate` = امسح النتيجة وحمل تاني (زرار Try again).
- `.family` = provider بياخد parameter (مثلاً اسم المستخدم).
- `.autoDispose` = يتمسح من الذاكرة لما محدش يستخدمه.
- `AsyncValue` = الحالة: loading أو data أو error.

---

## 6. الشاشات الـ 13

1. **Splash** — لوجو بيتحرك (`AnimationController`)، وبعدين: أول مرة؟ Onboarding. عامل login؟ Home. غير كده Login.
2. **Onboarding** — `PageView` بـ 3 صفحات + نقط + Skip و Next. بنحفظ `onboarding_seen` عشان ما يظهرش تاني.
3. **Login** — إيميل وباسورد، Google، GitHub، نسيت الباسورد. فيه validation.
4. **Sign Up** — الاسم والإيميل والباسورد، وبعدها رسالة تأكيد الإيميل.
5. **Home** — search بشرط `created:>(من 7 أيام)` مترتب بالنجوم.
6. **Search** — كلمة + لغة + ترتيب + debounce + infinite scroll.
7. **Repository Details** — النجوم والـ forks والـ issues واللغات والـ README وزرار الحفظ.
8. **Developer Profile** — بتكتب username وتشوف البروفايل ومشاريعه.
9. **Languages Chart** — donut chart بـ `fl_chart`. بنجمع **bytes** كل لغة من كل المشاريع وبعدين نحسب النسبة = `bytes اللغة × 100 ÷ الإجمالي`.
10. **Saved** — المحفوظات من Firestore لحظياً، إضافة وتعديل ملاحظة، ومسح مع Undo.
11. **Portfolio Builder** — username، تختار لحد 6 مشاريع، ترتبهم بالسحب (`ReorderableListView`)، وتكتب bio.
12. **Portfolio Preview** — الكارت النهائي + شارت لغات المشاريع المختارة + Share بـ `share_plus`.
13. **Profile & Settings** — بياناتك، ربط GitHub، Light/Dark/System، Logout.

---

## 7. دوال مهمة ممكن تتسأل فيها

| الدالة | الملف | الفكرة |
|---|---|---|
| `GitHubApi.get` | github_api.dart | الكاش ثم النت ثم النسخة القديمة |
| `toApiException` | github_api.dart | يعرف نوع الخطأ: offline / rate limit / 404 |
| `RepoListNotifier.loadMore` | repo_providers.dart | يجيب الصفحة اللي بعدها ويضيفها |
| `sumLanguages` | github_repository.dart | يجمع bytes اللغات |
| `languagePercentages` | formatters.dart | يحولها نسب ويجمع الصغيرين في Other |
| `Portfolio.toggle` / `reorder` | portfolio.dart | اختيار وترتيب المشاريع |
| `fromJson` / `toJson` | كل الـ models | تحويل بين JSON و Dart object |

---

## 8. حزم (Packages) وليه

| الحزمة | السبب |
|---|---|
| dio | طلبات HTTP |
| flutter_riverpod | state management |
| firebase_core / auth / firestore / analytics | Firebase |
| google_sign_in | الدخول بجوجل |
| fl_chart | الرسم البياني |
| flutter_widget_from_html | عرض الـ README (GitHub بيرجعه HTML جاهز من الـ Markdown) |
| share_plus | المشاركة |
| shared_preferences | الكاش والثيم وفلاج الـ onboarding |
| shimmer | شكل التحميل |
| smooth_page_indicator | نقط الـ onboarding |
| flutter_native_splash | شاشة البداية الأصلية قبل Flutter |
