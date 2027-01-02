# Launching Bridgr

Everything here is in order. Do one part, tick it, go to the next. Anything not listed is already done.

The commands are run in Terminal, inside the `bridgr-app` folder.

## Part 1. Decide and get checked

These take days or weeks, so start them first.

- [ ] **Settle the name.** The app's ID is `com.bridgr.bridgr`. It can never change after the first upload. If you want another name, do this before Part 2. It changes the name in the app, the website, the policies and the store pictures.

  ```bash
  sh store/rename.sh "New Name" com.yourcompany.newname
  ```

- [ ] **Open a Google Play developer account as an organisation.** Google does not allow a health app like this from a personal account ([rule](https://support.google.com/googleplay/android-developer/answer/13628312)). It needs a D-U-N-S number, which is free and can take up to 30 days ([how](https://support.google.com/googleplay/android-developer/answer/10788890)).
- [ ] **Have the medical wording checked.** The [review sheet](https://mulgundsunil1918.github.io/bridgr-app/review.html) lists every piece with its source. A letter to send with it is in [store/letters.md](store/letters.md).
- [ ] **Have a lawyer read the privacy policy and the terms.** They are `lib/domain/privacy.dart` and `lib/domain/terms.dart`. Health data about children is covered by India's Digital Personal Data Protection Act. [store/letters.md](store/letters.md) has the letter and the questions to ask.
- [ ] **Choose a contact email and a grievance officer.** Use an address made for Bridgr: it will be public.
- [ ] **Get permission for the preterm growth chart** before Bridgr earns money. Ask Innovate Calgary about the 2025 Fenton chart, or take `lib/domain/fenton.dart` out. The letter is in [store/letters.md](store/letters.md).
- [ ] **Check the lesson photos.** Their licences allow use with credit, but do not show that each person agreed to be in a health app. Use your own photos where you can.

## Part 2. Connect Firebase

About half an hour.

1. In the [Firebase console](https://console.firebase.google.com), make a **new** project just for Bridgr. Do not reuse the project of another app: its access rules would be replaced.
2. Sign in on this computer. A browser window opens.

   ```bash
   firebase login
   ```

3. Set the project up. Put your project's ID at the end.

   ```bash
   sh server/switch_on.sh YOUR_PROJECT_ID
   ```

   It says what it will do and waits for you to type the ID again. Then it makes the database in Mumbai (the place can never be moved), turns on email sign-in, sends the access rules, adds the web, Android and iPhone apps, and writes `server/project.json`. Those values are not passwords.
4. In the console: **Authentication, Settings, Authorised domains, Add domain**. Add `mulgundsunil1918.github.io`, or your own address.
5. Commit and push `server/project.json`. Sign-in appears on the live site about ten minutes later.

   ```bash
   git add server/project.json && git commit -m "Connect Firebase" && git push
   ```

6. In the console, move the project to the **Blaze** plan and set a **budget alert**. Blaze keeps the free daily amounts and charges above them ([prices](https://firebase.google.com/pricing)). Backups and push messages need it.
7. Turn on daily backups, each kept for a week. Put your project's ID at the end.

   ```bash
   firebase firestore:backups:schedules:create --database "(default)" --recurrence DAILY --retention 1w --project YOUR_PROJECT_ID
   ```

8. Turn on push messages, so people hear about replies while Bridgr is closed. Put your project's ID at the end.

   ```bash
   firebase deploy --only functions --config server/firebase.json --project YOUR_PROJECT_ID
   ```

   The very first time, Google may still be setting permissions and refuse. Wait five minutes and run it again. If it asks how long to keep old build files, one day is enough.
9. Let the website ring too. Your team will mostly use it on a computer. In the console: **Project settings, Cloud Messaging, Web Push certificates, Generate key pair**. Copy the key it shows, which is public, into `server/project.json` as `BRIDGR_WEB_PUSH`. Commit and push that file again.

## Part 3. Make yourself the owner

1. Open the live site and make an account with the email you will run Bridgr from.
2. In the console: **Authentication, Users**. Copy that account's **User UID**.
3. In the console: **Firestore Database, Start collection**. Collection ID `admins`. Document ID: the UID you copied. Add one field: `name`, type string, your name. Save.
4. Go back to the site. The team workspace opens, and you are the **Owner**.
5. Fill in these pages:

   | Page | What to do |
   | --- | --- |
   | App switches | Contact email, phone, hours, grievance officer |
   | Rates | Bridgr's share. It starts at 10% for a visit, 15% at home, 12% for tests and the shop |
   | Cities | Where you open first |
   | Team and roles | Invite colleagues. Each gets a code to type in the app under **Join the Bridgr team** |
   | Onboarding | Add the clinics and people you want to bring in |

Only the first owner is made in the console. Everyone after that joins with a code.

## Part 4. Try it with real accounts

Use three phones or three browsers. The line about two phones needs the Android app, so come back to it after Part 6, step 3.

- [ ] A provider signs up, fills in the profile and adds a certificate. You approve them from Onboarding.
- [ ] A nanny signs up and adds all five papers. You approve them. A year later their name comes back in Onboarding for a new police check.
- [ ] A family signs up and books. The provider accepts, visits and writes a note. The family sees it in Records.
- [ ] The family asks for a refund. It appears in Payments. The provider sends the money and marks it.
- [ ] On two phones with the Android app, switch on **Tell me when there is news** in Settings. Close Bridgr on one, send a message from the other, and tap the push.
- [ ] On a computer, switch on **Tell me when there is news** in Settings as the owner, and close Bridgr but not the browser. Ask Bridgr a question from a family account. Click the notice: the question opens.
- [ ] A colleague with the Support role sees questions, and does not see payments.
- [ ] Delete one test account in Settings, and check that it is gone.

## Part 5. Build for the Play Store

1. In `lib/domain/privacy.dart`, fill in `contactEmail`. After the lawyer's check, set `policiesChecked` to `true`.
2. Make your signing key, once. You choose the password.

   ```bash
   sh store/make_key.sh
   ```

   Keep a copy of `bridgr-upload.jks` and its password somewhere safe.
3. Build.

   ```bash
   sh store/build.sh
   ```

   It checks the steps above first and tells you what is missing. The file to upload is `build/app/outputs/bundle/release/app-release.aab`.
4. Commit and push, so the policies on the web say the same as the app.

## Part 6. Upload

1. In the [Play Console](https://play.google.com/console), choose **Create app**: Bridgr, English (India), App, Free.
2. Copy the listing text, pictures and every form answer from [store/README.md](store/README.md).
3. **Testing, Internal testing**: upload the `.aab` file and install it on your own phone from the link. Check sign-in, a booking, a photo and a reminder.
4. **Production, Create new release**: use the same file, choose India, send for review.

Google asks new personal accounts for a closed test with 12 people for 14 days ([rule](https://support.google.com/googleplay/android-developer/answer/14151465)). Organisation accounts should not see this step.

## Part 7. Lock the server to your own app

This is Firebase App Check. It turns away copies of the app and scripts that pretend to be Bridgr. It can only be set up after the first upload, because it relies on the Play Store.

1. Make a **reCAPTCHA v3** key at [google.com/recaptcha/admin](https://www.google.com/recaptcha/admin) for your web address. You get a site key and a secret key.
2. Firebase console, **App Check, Apps**. For the web app choose reCAPTCHA and paste the **secret** key.
3. Play Console, **App integrity**: copy the app signing key's **SHA-256** fingerprint, and link your Firebase project under Play Integrity API.
4. Firebase console, **Project settings**, the Android app: add that fingerprint. Then **App Check, Apps**: register the Android app with Play Integrity.
5. Put the **site** key in `server/project.json` as `BRIDGR_APP_CHECK`. Commit, push, and upload a new version.
6. Wait until nearly everyone has the new version. **App Check, APIs** shows how many requests are verified. Then press **Enforce** for Firestore and for Authentication.

Do not press Enforce early: anyone on an older version could no longer sign in.

## Every update after that

```bash
sh store/build.sh 1.0.1
```

This sets the new version, raises the build number and builds. Upload the file, then commit and push. The website updates itself on every push.

If you change `server/firestore.rules` or `server/functions`, send them before the new app:

```bash
firebase deploy --only firestore:rules,functions --config server/firebase.json --project YOUR_PROJECT_ID
```

## What Bridgr does not do yet

- **No iPhone app yet.** It needs an Apple account and the steps in [store/README.md](store/README.md). Until then, iPhone users can add the website to their Home Screen, and news reaches them there.
- **Nothing rings from the website.** Reminders show in the app on both, under Alerts and on the Overview. Only the phone app can ring when it is closed.
- **No money through Bridgr.** Families pay the provider directly. Your team settles refunds and monthly bills, but the provider sends the money.
- **No video calls inside the app.** The provider adds a link from their own video app, and the family opens it from the booking.
- **One time zone.** Times assume everyone is in India.
