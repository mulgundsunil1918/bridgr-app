# Putting Bridgr in the app stores

The Android and iPhone apps build. These steps need the owner, because they create accounts, accept terms or hold secrets.

## Before you start

- [ ] Settle the name. The app ID `com.bridgr.bridgr` can never change after the first upload.
- [ ] Finish the medical review ([review sheet](https://mulgundsunil1918.github.io/bridgr-app/review.html)).
- [ ] Switch real accounts on ([server/README.md](../server/README.md)). A sample preview is likely to be refused by both stores.
- [ ] Have a lawyer check `web/privacy.html`, and add a contact email to it. Both stores ask for one.

## Android

1. Make the upload key. It asks for a password: keep it, and keep a copy of the file somewhere safe.

   ```bash
   keytool -genkey -v -keystore ~/bridgr-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. Create `android/key.properties` (already ignored by git) with `storeFile`, `storePassword`, `keyAlias=upload` and `keyPassword`.
3. Build:

   ```bash
   flutter build appbundle --release --dart-define-from-file=server/project.json
   ```

4. Upload `build/app/outputs/bundle/release/app-release.aab` in the Play Console. New personal developer accounts must run a closed test before going public; an organisation account suits a health app better.

Without `key.properties` the build still works, but is signed for testing only and Play refuses it.

## iPhone

1. Join the Apple Developer Program and open `ios/Runner.xcworkspace` in Xcode.
2. Under Signing, choose your team.
3. Build, then upload with Xcode or Transporter:

   ```bash
   flutter build ipa --release --dart-define-from-file=server/project.json
   ```

## Listing

**Name (30 characters):** Bridgr: Mother & Child Care

**Short text (80):** Periods, pregnancy, birth and baby. One plan, your records, people you can book.

**Full text:**

> Bridgr follows you from periods to pregnancy, birth and your child’s growing years.
>
> OVERVIEW: one person at a glance, and what comes next.
> TRACK: periods, growth charts, vaccines, milestones, feeds, blood pressure, first teeth.
> LEARN: short lessons with real photos and named sources, and myth or fact cards.
> SERVICES: pregnancy, women’s and child doctors, tests and home care near you.
> RECORDS: scans and reports in one place. You choose who sees them, and until when.
>
> Reminders work without internet. No adverts. No kick counters. 
>
> Bridgr does not diagnose or treat. In an emergency call 108.

**Category:** Medical. **Age:** rate it honestly: contraception and birth are explained.

**Privacy page:** `/privacy.html`. **Account deletion page:** `/delete-account.html`, both on the live site.

## Data questions, answered from the code

| Question | Answer |
| --- | --- |
| Is data collected? | Yes, once accounts are on: name, email, phone, address for home visits, health information, photos the person adds, messages |
| Is it shared with other companies? | No. Google Firebase stores it for Bridgr |
| Adverts or tracking? | None |
| Encrypted in transit? | Yes |
| Can people delete it? | Yes, in the app |
| Payments | Outside the app, for services in person. Bridgr takes none |
| Permissions | Internet, notifications (asked only when a reminder is switched on), restart (to put reminders back), photos the person picks |
| Google Play health declaration | Period tracking, pregnancy, child health, health records, booking care |

## Pictures

| File | For |
| --- | --- |
| `icon-512.png` | Play icon. Apple takes its icon from the app |
| `feature-1024x500.png` | Play feature graphic |
| `screens/android-phone` | Play, 1080 by 1920 |
| `screens/iphone-6.9` | iPhone, 1290 by 2796 |
| `screens/ipad-13` | iPad, 2064 by 2752 |

After a design change, `sh store/pictures.sh` makes the screens again. `ios/Runner/PrivacyInfo.xcprivacy` is the privacy file Apple asks for. Keep it in step with the table above.
