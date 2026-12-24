# Bridgr's server

Accounts use Firebase Auth (email and password). Data is in Firestore, and `firestore.rules` decides who may read or change each part of it.

**No real Firebase project is connected yet.** Until one is, the published app is the sample preview and has no sign-in.

## Test it on your own computer

Needs the Firebase CLI and Java 21 or newer. Nothing leaves your computer.

```bash
sh server/test.sh
```

This starts local copies of both services, then checks shared bookings, messages, orders and records between separate accounts, and checks that people who should be refused are refused.

To use the app itself against the local copies, run these in two terminals:

```bash
firebase emulators:start --project demo-bridgr --config server/firebase.json
```

```bash
flutter run -d chrome --dart-define-from-file=server/local.json
```

On an Android virtual phone, first change `BRIDGR_EMULATOR` in `server/local.json` to `10.0.2.2`.

## Switch real accounts on

1. In the [Firebase console](https://console.firebase.google.com), create a project just for Bridgr. Do not reuse another app's project: its access rules would be replaced. Making the project means accepting Google's terms, so only the owner can do it.
2. On this computer, sign in once with `firebase login`.
3. Run this with the project's ID:

   ```bash
   sh server/switch_on.sh YOUR_PROJECT_ID
   ```

   It says what it will do and waits for you to agree. Then it makes the database in Mumbai, which **cannot be moved later**, turns on email sign-in, publishes the access rules, adds the web, Android and iPhone apps, and writes `server/project.json`. Those values identify the project; they are not passwords. It stops if the project already holds another app. It has been rehearsed against a stand-in, not yet against a real project.
4. In the console, under Authentication, Settings, Authorised domains, add the web address the app is served from.
5. Commit `server/project.json`. The next publish uses it, and sign-in appears on the live site.
6. Sign up in the app with the team's email. In Firestore, create `admins/{that account's User UID}` with a text field `name`. Only the console can add a team member; the app cannot.
7. Bridgr's share starts at 10% of a clinic or video visit, 15% of a home visit, 12% of a lab test and 12% of a shop order. A team member can change these in the app, under Rates.

## Before real families use it

- A clinician checks the medical wording.
- Health data about children is covered by India's Digital Personal Data Protection Act. Have a lawyer check the consent wording and the privacy notice.
- Turn on App Check and a budget alert in Firebase. One account can make only so many bookings in 24 hours, but nothing stops someone making many accounts.
- Lesson photos show real people. Their licences cover the picture, not each person's consent to appear in a health app. Before a commercial launch, get your own photos or permission.
- Turn on scheduled Firestore backups.
- Times assume everyone is in one time zone.
