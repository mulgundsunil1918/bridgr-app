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

1. In the [Firebase console](https://console.firebase.google.com), create a project for Bridgr. Do not reuse another app's project.
2. Create the Firestore database in production mode. For families in India choose `asia-south1` (Mumbai). **The region cannot be changed later.**
3. Under Authentication, enable Email/Password. Under its settings, add the web address the app is served from.
4. Add a web, an Android and an iOS app. The phone apps use the ID `com.bridgr.bridgr`.
5. Copy `server/local.json` to `server/project.json`, put in the values Firebase shows, and set `BRIDGR_EMULATOR` to `""`. These values identify the project; they are not passwords.
6. Publish the access rules:

   ```bash
   firebase deploy --only firestore:rules --project YOUR_PROJECT --config server/firebase.json
   ```

7. In the Firestore console, create the document `config/rates` with these whole-number fields:

   | Field | Value | Meaning |
   | --- | --- | --- |
   | `visit` | 10 | Bridgr's share of a clinic or video visit, percent |
   | `home` | 15 | Share of a home visit |
   | `test` | 12 | Share of a lab test |
   | `shop` | 12 | Share of a shop order |

8. Sign up in the app with the team's email. In Firestore, create `admins/{that account's User UID}` with a text field `name`. Only the console can add a team member; the app cannot.
9. Commit `server/project.json`. The next publish uses it, and sign-in appears on the live site.

## Before real families use it

- A clinician checks the medical wording.
- Health data about children is covered by India's Digital Personal Data Protection Act. Have a lawyer check the consent wording and the privacy notice.
- Turn on App Check and a budget alert in Firebase. One account can make only so many bookings in 24 hours, but nothing stops someone making many accounts.
- Lesson photos show real people. Their licences cover the picture, not each person's consent to appear in a health app. Before a commercial launch, get your own photos or permission.
- Turn on scheduled Firestore backups.
- Times assume everyone is in one time zone.
