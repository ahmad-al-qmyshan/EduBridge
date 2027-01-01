# EduBridge — Full System Audit

Local code audit on branch `fix/full-audit-purple-ruqaa`. This document is
based on the repository code and local Firebase configuration only. It does
**not** claim inspection of live Firebase data: no Firebase Console access
was available, and no rules/indexes were deployed.

## Scope counted

- 111 Dart files under `lib/` (including the two new core helpers).
- 168 interaction handlers after fixes (`onPressed`, `onTap`, `onChanged`,
  `onSubmitted`, `onLongPress`, `onFieldSubmitted`).
- 45 screen/view/wrapper classes.
- 15 literal Firestore collection names in code: 10 logical collections
  plus 5 legacy profile aliases. No subcollections are used.
- Navigation calls inventoried: `Get.to`, `Get.offAll*`, `Get.back`,
  bottom-navigation taps, dialogs, bottom sheets, switches, chips, tabs.

## Theme and typography

- Masar palette applied exactly: primary `#8B5CF6`, hover `#A78BFA`,
  light `#C4B5FD`, dark `#6D28D9`; dark backgrounds `#0D0B16`, `#131020`,
  `#19162A`, `#252039`; text `#F8FAFC` / `#B8B5CC`; border `#35304A`;
  success `#34D399`, warning `#FBBF24`, danger `#FB7185`, info `#60A5FA`.
- Light theme derives surfaces from the same violet (`#F4EFFF`, `#E1D7FF`)
  with readable contrast; filled light buttons use `#6D28D9` with white
  text. General corner radius is 16px.
- Hard-coded legacy blues (`#2196F3`, `#4FA8E5`, `#D1E9FF`) were replaced
  with the purple identity. Semantic green/orange/red status colors remain.
- Font: Aref Ruqaa Regular/Bold bundled in `assets/fonts/` with its OFL
  license, registered in `pubspec.yaml`, and applied through the light and
  dark themes (text, inputs, buttons, navigation, tabs, chips, dialogs,
  bottom sheets, snackbars, cards, lists). Body sizes/line height were
  raised slightly because Ruqaa reads small.

## Buttons and flows

Classification before fixes: most handlers were wired to navigation or a
controller. Confirmed dead/broken/misleading items were:

1. Forgot-password button was an empty TODO — now opens the existing
   `ForgotPasswordScreen`, which sends a Firebase Auth reset email.
2. “Register now” only went back to Welcome — now opens role selection
   directly (student/company/instructor sign-up).
3. Company-home opportunity switch was hard-coded on with a TODO — now
   reflects `isActive` and updates `Opportunities/{id}.isActive`.
4. Opportunity edit showed “coming soon” — now opens an edit dialog and
   updates title/location/description/duration/salary in Firestore.
5. Student-home settings icon (unused `HomeStudentView`) was empty — now
   opens theme/language actions.
6. Instructor home showed three dummy students with a dead tap — now links
   to the real assigned-students screen.
7. AI Mentor screen was unreachable and used a placeholder API key — now
   reachable from student home, reads `GEMINI_API_KEY` from
   `--dart-define`, shows a disabled message when unset, uses the theme,
   and disposes its controller. Never commit a real Gemini key; a client
   key is extractable, so production should proxy through a backend.
8. Favorite/save had a model but no UI or collection — a bookmark toggle
   on opportunity details now writes/deletes
   `Favorites/{studentUid}_{opportunityId}`.
9. `DetailsScreen` still contains hard-coded dummy opportunity data and
   two empty buttons, but it is not referenced by navigation; it was left
   in place rather than deleted and must not be wired up as-is.
10. The reviewed-application button is intentionally disabled
    (`onPressed: null`) after a review; that is correct behavior.

Flow tracing (button → controller/service → Firebase):

- Sign-up student/company/instructor: form validation → Firebase Auth
  `createUserWithEmailAndPassword` → canonical profile document
  (`Students`/`Companies`/`Instructors`, doc ID = Auth UID) → role wrapper.
- Login: role selector → Firebase Auth sign-in → profile existence check
  in canonical then legacy collections → role wrapper; mismatch signs out.
- Logout: profile/dashboard controllers → Firebase Auth `signOut` →
  `/welcome`.
- Password reset: login → `ForgotPasswordScreen` → Firebase Auth
  `sendPasswordResetEmail`.
- Profiles: read with canonical+legacy fallback; edits update the existing
  profile document (merge where the old code could fail on a missing doc).
- Opportunities: company creates/edits/deletes/toggles `Opportunities`;
  students stream active opportunities, search/filter locally, open
  details, save favorites, and apply.
- Applications: student creates `Applications` with `studentId`,
  `companyId`, `opportunityId`, `status: Pending`, and notifies the company;
  company accepts/rejects/completes and notifies the student; student marks
  `Reviewed` after submitting a review.
- Instructor requests: student or instructor creates `InstructorRequests`
  (`Pending`, `initiatedBy`); counterpart accepts/declines; acceptance sets
  `instructorId` on the student profile.
- Messages: `Messages` with `senderId`, `receiverId`, `chatRoomId`,
  `content`, `timestamp`, `isRead`; chat lists query by sender/receiver.
- Notifications: `Notifications` with `userId` (and legacy `studentId`),
  `title`, `body`, `createdAt`, `isRead`, `type`; bell/list mark read.
- Reviews: `Reviews` with `studentId`, `companyId`, `rating`, `comment`,
  and `createdAt`/`timestamp` depending on the writer (model now accepts
  both).
- AI Mentor: local chat state → Gemini via `google_generative_ai`; no
  Firestore writes. Requires `--dart-define=GEMINI_API_KEY=...` to enable.
- Google Sign-In: `AuthService.signInWithGoogle` exists but no UI calls it
  and `AuthService` itself is unreferenced. It is not presented as a working
  feature. Wiring it needs a product decision plus profile/role creation
  for Google users; do not enable the button without that flow.
- OTP: `OtpVerificationScreen` is unreferenced and its sender is a mock.
  The OTP value is no longer printed, generation uses `Random.secure`, and
  the target collection is whitelisted to canonical profiles. It must not
  be used in production until a real email/SMS sender exists.
- `DummyDataSeeder` is unreferenced by app startup/UI and was not run. It
  writes clearly dummy companies/students/opportunities if ever called;
  keep it out of production paths or delete it before release.

## Database map

Canonical collections and keys:

| Collection | Doc ID / keys | Writers | Readers |
|---|---|---|---|
| `Students` | Auth UID; `universityId`, `instructorId` | student sign-up, student profile edit, instructor assignment | student, company (applicants), instructor (assigned/search) |
| `Companies` | Auth UID | company sign-up/profile edit | all signed-in users (directory/details) |
| `Instructors` | Auth UID | instructor sign-up/profile edit | all signed-in users (directory), students |
| `Opportunities` | generated ID; `companyId` | company create/edit/toggle/delete | students (active), owning company |
| `Applications` | generated ID; `studentId`, `companyId`, `opportunityId` | student create/reviewed; company status | student, company, instructor |
| `InstructorRequests` | generated ID; `studentId`, `instructorId` | student/instructor create; counterpart status | both participants |
| `Notifications` | generated ID; `userId`, legacy `studentId` | counterpart actions | recipient |
| `Messages` | generated ID; `senderId`, `receiverId`, `chatRoomId` | sender | both participants |
| `Reviews` | generated ID; `studentId`, `companyId` | student | signed-in users |
| `Favorites` | `{studentUid}_{opportunityId}` | student | owning student |

Legacy aliases still read for backwards compatibility: `StudentModel`,
`students`, `CompanyModel`, `companies`, `InstructorModel`. New writes use
canonical names (`lib/core/firestore_collections.dart`).

Field/status breaks found and fixed:

- Student sign-up wrote `Students`, but login checked only `StudentModel`,
  so new students could be rejected as the wrong role. Login now checks
  canonical then legacy collections for every role.
- Student sign-up stored the university ID in `university`, while
  instructor search queried `universityId`. Sign-up now writes
  `universityId` (and empty `university`/`universityName`); instructor
  search also falls back to legacy `university` values.
- `NotificationModel` read `receiverId`/`timestamp`, while writers store
  `userId`/`studentId`/`createdAt` and could crash on the timestamp cast.
  The model now accepts both shapes safely.
- `ReviewModel` required `createdAt`, while one writer stores `timestamp`.
  The model now accepts both and parses numeric ratings safely.
- `ApplicationModel` required `appliedDate`; writers also store
  `appliedAt`. The model now accepts either and defaults safely.
- Company name could be stored as `companyName` while the model read only
  `name`; the model now falls back.
- Application statuses are canonical English in new writes: `Pending`,
  `Accepted`, `Rejected`, `Completed`, `Reviewed`, `Deleted`. Several
  counters also accept legacy Arabic/`In Review`/`Submitted` values, which
  is retained for old data. Instructor requests use `Pending`, `Accepted`,
  `Declined`.
- Password policy is now single-sourced in `lib/core/password_policy.dart`:
  8+ chars with uppercase, lowercase, number, and symbol. Form validator,
  strength meter (five criteria), submit check, and Arabic/English
  requirement text all agree, and the requirement is shown as helper text.
- Login no longer trims the password (sign-up never did), so passwords
  containing leading/trailing spaces are not silently changed.

## Firebase configuration

- `firebase.json`, `lib/firebase_options.dart`, and Android
  `google-services.json` consistently reference the same project
  (`edu-bridge-1`); values themselves are not reproduced here.
- iOS `GoogleService-Info.plist` references a **different** project
  (`edubridge-64607`). `Firebase.initializeApp` uses
  `DefaultFirebaseOptions`, but the native iOS file should be replaced with
  the plist downloaded from the correct Firebase project before an iOS
  release. It was not edited because the correct file cannot be fabricated.
- Added `firestore.rules`, `storage.rules`, and `firestore.indexes.json`,
  linked from `firebase.json`. Nothing was deployed.
- Firestore rules require authentication, owner-only profile writes,
  company-only opportunity writes, participant-only messages/requests,
  recipient-only notifications, student-owned favorites, and deny
  everything else. Legacy profile collections remain owner-accessible.
  Known assumptions to verify in Console/emulator before publishing:
  student profile visibility to companies/instructors (required by current
  queries), instructor role-wide application reads (narrowing needs a
  denormalized `instructorId` on applications), and notification creation
  by the counterpart (sender identity is not stored).
- Storage is unused by the Dart code. Rules only allow
  `users/{uid}/...` under 10 MB and deny the rest; confirm real CV/image
  paths before publishing.
- Indexes added for active opportunities by creation date, company
  opportunities by active flag, student applications by applied date,
  instructor requests by participant/status, and notifications by
  recipient/creation date.
- No service-account key, private key, or `.env` file was found in the
  repository. Firebase client configuration in `firebase_options.dart` /
  `google-services.json` is not a server secret, but access must still be
  controlled by the rules above. The AI key placeholder was removed.

## Dependencies

- Removed unused `animate_do` and `flutter_gen`.
- `google_sign_in` is only used by the unreferenced `AuthService`;
  `google_generative_ai` is only used by AI Mentor. Both are documented
  above rather than silently presented as working features.
- `cupertino_icons` has no direct code reference but is the standard
  Flutter icon font dependency and was kept.
- Firebase/GetX/url_launcher/intl/localizations are used.

## Remaining verification

- Run `flutter pub get`, `flutter analyze`, and `flutter test` on a machine
  with Flutter; there is no `test/` directory in the repository yet.
- Test all three roles against Firebase emulators or test accounts,
  including legacy-profile accounts, before deploying rules/indexes.
- Replace the iOS Firebase plist from the correct project and re-check
  bundle ID/app ID consistency in Firebase Console.
- Decide whether to wire Google Sign-In and OTP properly or remove them;
  neither is a working user-facing feature today.
- Consider deleting unused duplicate screens (`DetailsScreen`,
  `HomeStudentView`, `LoginScreen`, `InstructorSignupScreen`, dummy
  instructor home route) in a separate, reviewed cleanup.

## Live Firebase Console verification (2027-01-01, read-only)

Verified in Firebase Console for project `edu-bridge-1` (Edu-Bridge, Spark plan) after the owner signed in. Nothing was changed, deleted, or published during this check.

- Registered apps: Android, iOS, Web, and Windows (Web), all named `edubridge`; mobile bundle/package `com.example.edubridge`.
- Authentication: 23 users, all Email provider. Only Email/Password is enabled; email-link, Google, Phone, and the other listed providers are disabled. Email enumeration protection and self-service account deletion are enabled. The console password policy is **Notify** only, minimum length 6, with no complexity requirements enforced server-side; the stronger 8-character mixed policy is therefore enforced by the app client only. Auth email templates are the default English templates.
- Firestore `(default)` in `nam5` has 15 root collections: `Applications` (26), `Companies` (4), `CompanyModel` (1 empty seed), `FavoriteModel` (1 empty seed), `InquiryModel` (1 empty seed), `InstructorRequests` (3), `Instructors` (3), `Messages` (33), `NotificationModel` (1 empty seed), `Notifications` (11), `Opportunities` (9, including 4 `opp_dummy_*`), `ReviewModel` (1 empty seed), `Reviews` (3), `StudentModel` (14), and `Students` (9). No lowercase `students`/`companies`/`users`/`opportunities` collections exist, and no `InstructorModel` collection exists. No subcollections appeared in the sampled documents; this was a sample, not an exhaustive scan of every document.
- The student split is real in production data: `Students` (9, `name`/`universityId` schema) and `StudentModel` (14, `firstName`/`fatherName`/`lastName`/`university`/`cvUrl` schema) are both populated, so the login fallback across both collections is required until the data is migrated. Role profile documents total 30 against 23 Auth users, indicating overlap and/or orphaned profiles. Company data lives in `Companies`; `CompanyModel` is only an empty seed. Instructor data lives only in `Instructors`.
- Live field checks confirm the code findings: `Applications` carries both `appliedAt` and `appliedDate`; `Notifications` carries both `userId` and `studentId`; `Companies` carries both `name` and `companyName`; `Opportunities.salary` is a string; `Reviews.rating` is an integer while the seed `ReviewModel.rating` is a double. Some live links are dummy/placeholder values (`opp_dummy_*`, symbolic company IDs that do not match `Companies` document UIDs), so part of the seeded data cannot resolve to real companies.
- **Current published Firestore rules are unsafe.** Last published 2026-05-09, they end with a catch-all granting any signed-in user full read/write on every document. The two narrower matches above it target non-existent lowercase `users`/`opportunities` collections and have no practical effect. Any registered account can therefore read or modify other users' profiles, messages, and applications directly through Firestore, regardless of app logic. The replacement `firestore.rules` in this branch must be tested with one account per role and then published to close this.
- No composite Firestore indexes exist (0 of 0). The indexes in `firestore.indexes.json` in this branch are not deployed yet.
- Cloud Storage is **not enabled** (requires Blaze), so CV/logo uploads cannot work in the current setup and `cvUrl`/`logoUrl` remain empty. Firebase Hosting is not set up, App Check is not configured, Cloud Functions are not enabled (Blaze), Crashlytics is not configured, and Analytics is linked with no visible activity (DAU 0).
