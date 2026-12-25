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

Follow Parts 2 and 3 of [LAUNCH.md](../LAUNCH.md). `switch_on.sh` does the setting up. It stops if the project already holds another app. It has been rehearsed against a stand-in, not yet against a real project.

## Who may do what

The rules, not only the screens, keep these apart:

- A family sees its own data. A provider sees their own bookings, and a person's records only while the family shares them.
- The Bridgr team never sees health details, notes, messages or records.
- Each team role reads and changes only its own area. The owner and managers give and change roles, and only an owner can make another owner.
- The first owner is made in the Firebase console, as `admins/{User UID}` with a text field `name`. Everyone else joins with a code.

## Push messages

`functions/index.js` runs when an alert or a message is saved, and tells the phones that asked for news. `functions/news.js` holds the words. They are fixed, such as “There is news about a visit”, so a lock screen never shows a name, a reason or anything typed by a person. In a browser, `web/push/worker.js` shows them. Each account gets at most 30 an hour. A phone's address is kept under `users/{account}/phones` and goes when the switch is turned off, on signing out, or when the app is removed.

In the emulator nothing is sent: what would have gone out is saved in `sent`, where `test/live/push_test.dart` reads it. `functions/worker.test.js` checks the browser's side.

## Limits worth knowing

- One account can make only so many bookings in 24 hours, but nothing stops someone making many accounts. App Check makes that harder: Part 7 of LAUNCH.md switches it on.
- Times assume everyone is in one time zone.
- A photo must fit in 900,000 characters, because one Firestore document holds at most 1 MiB.
