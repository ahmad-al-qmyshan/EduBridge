# EduBridge

EduBridge connects students with cooperative training opportunities,
organizations, and academic supervisors. It is a Flutter/Firebase
graduation project with student, company, and academic-supervisor roles.

## Visual identity

- Purple palette taken from Ahmed's Masar project: primary `#8B5CF6`,
  hover `#A78BFA`, light `#C4B5FD`, dark `#6D28D9`; dark backgrounds
  `#0D0B16`, `#131020`, `#19162A`, `#252039`; text `#F8FAFC` / `#B8B5CC`;
  border `#35304A`; success `#34D399`, warning `#FBBF24`,
  danger `#FB7185`, info `#60A5FA`.
- Light theme surfaces are derived from the same violet (`#F4EFFF`,
  `#E1D7FF`) with readable contrast. General corner radius is 16px.
- Typeface: **Aref Ruqaa** (Regular/Bold), bundled in `assets/fonts/`
  under the SIL Open Font License (`assets/fonts/OFL.txt`) and applied
  through the app theme. Masar itself uses Plex; Ruqaa is Ahmed's explicit
  choice for EduBridge.

## Firestore collections

Canonical profile collections are `Students`, `Companies`, and
`Instructors`. Legacy names (`StudentModel`, `students`, `CompanyModel`,
`companies`, `InstructorModel`) are still read as fallbacks so existing
accounts keep working; new writes use the canonical collections. See
`lib/core/firestore_collections.dart`.

## Firebase rules — verify before publishing

`firestore.rules` and `storage.rules` are linked from `firebase.json` but
were **not deployed** as part of the local audit. Before publishing:

1. Test every role (student, company, instructor) in the Firebase Rules
   Playground or the emulator: sign-up, login, profile read/update,
   opportunity create/apply/status change, instructor requests, messages,
   notifications, and reviews.
2. Confirm production collection names/fields match the code, especially
   legacy profile collections and `instructorId` on student documents.
3. Confirm student phone/email visibility to companies and instructors is
   intended; current UI queries require it.
4. Confirm real Storage paths. The Dart code does not currently use
   Firebase Storage, so `storage.rules` only allows `users/{uid}/...`.
5. Only then deploy deliberately, e.g. `firebase deploy --only firestore:rules,storage`
   from an authenticated Firebase CLI session.

## Local verification

```bash
flutter pub get
flutter analyze
flutter test
```

If Flutter is unavailable, at minimum run `git diff --check` and review
the diff; do not claim a successful build without running it.
