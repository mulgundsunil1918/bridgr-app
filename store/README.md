# What to type into the Play Console

The steps are in [LAUNCH.md](../LAUNCH.md). This page holds the text and the answers.

## Listing

**Name (30 characters):** Bridgr: Mother & Child Care

**Short text (80):** Periods, pregnancy, birth and baby. One plan, your records, people you can book.

**Full text:**

> Bridgr follows you from periods to pregnancy, birth and your child’s growing years.
>
> OVERVIEW: one person at a glance, what comes next, and the roadmap from today.
> TRACK: periods, growth charts, vaccines and what they cost, milestones, feeds, blood pressure, first teeth.
> LEARN: short lessons with real photos and named sources, and myth or fact cards.
> SERVICES: pregnancy, women’s and child doctors, tests, home care, and nannies and mannies whose papers are checked.
> RECORDS: scan papers with your phone and keep reports and hospital visits in one place. You choose who sees them, and until when.
> MEMORIES: first smile, first steps and the photos you want to keep, in a book you can design and print.
>
> For doctors, clinics, labs and sellers: bookings, notes, hours, prices and earnings.
>
> Reminders work without internet. No adverts.
>
> Bridgr is not a medical device and does not diagnose, treat, cure, or prevent any medical condition. Always ask a doctor or another health professional for medical advice, diagnosis or treatment. In an emergency call 108.

Keep the last paragraph. Google asks for it in the description ([rule](https://support.google.com/googleplay/android-developer/answer/16679511)).

**App or game:** App. **Category:** Medical. **Free or paid:** Free. **Countries:** India.

**What is new (first version):** The first version of Bridgr: tracking, lessons, records and bookings for women, mothers and children.

## Pictures

| File | For |
| --- | --- |
| `icon-512.png` | App icon |
| `feature-1024x500.png` | Feature graphic |
| `screens/android-phone` | Phone screenshots, 1080 by 1920 |
| `screens/iphone-6.9` | iPhone, 1290 by 2796 |
| `screens/ipad-13` | iPad, 2064 by 2752 |

After a design change, `sh store/pictures.sh` makes the screens again.

## App content: every form

### Privacy policy

`https://mulgundsunil1918.github.io/bridgr-app/privacy.html`

### App access

Choose **All or some functionality is restricted**. Make one family account and one approved provider account on the live app just for Google's reviewers, and type their emails and passwords into the form. Add this note:

> “Just explore the app” on the first page opens every side of the app with sample people, without signing in.

### Ads

No, the app has no ads.

### Content rating

| Question | Answer |
| --- | --- |
| Category | All other app types |
| Violence, drugs, gambling, bad language | No |
| Sexual content | No sexual content. Contraception, periods and birth are explained as health education: say so if there is a box |
| Can people talk to each other or share content? | Yes: families and providers send messages, and families write reviews |
| Can people report and block? | Yes, both |
| Does it share a person's location with others? | No live location. A family types an address for a home visit |
| Can people buy things? | Yes, visits and goods in the real world. Nothing digital |

### Target audience

**18 and over** only. Parents use it; children do not have accounts.

### Health apps

Tick these ([what each means](https://support.google.com/googleplay/android-developer/answer/13996367)):

- Period tracking
- Reproductive and sexual health
- Disease prevention and public health (vaccine tracking)
- Healthcare services and management (bookings and health records)
- Medical reference and education

Do **not** tick Medical device apps. If a regulator ever says Bridgr is one, this answer changes.

### Financial features

My app does not provide any financial features. Bridgr holds and moves no money.

### Government, news

No to both.

## Data safety

These answers come from the code. Change them if the app changes. Google describes each type [here](https://support.google.com/googleplay/android-developer/answer/10787469).

| Question | Answer |
| --- | --- |
| Does the app collect data? | Yes |
| Is it encrypted on the way? | Yes |
| How do people make an account? | Email and password |
| Can people ask for deletion? | Yes, in the app under Settings, or at `https://mulgundsunil1918.github.io/bridgr-app/delete-account.html` |
| Is it shared with other companies? | No. Google Firebase stores it for Bridgr. A provider sees what the family sends or shares |

| Data | Why | Must they give it? |
| --- | --- | --- |
| Name, email, phone | Account, running the app | Yes |
| Address | Home visits and deliveries | No |
| User IDs | Account | Yes |
| Device or other IDs (a Firebase ID for this phone, only when news is switched on) | Running the app | No |
| Other personal details (dates of birth, a provider's qualifications) | Running the app | Yes |
| Payment details (only a provider's UPI ID, so families can pay them) | Running the app | No |
| Purchase history (bookings and orders) | Running the app | No |
| Health information | Running the app | No |
| Messages in the app | Running the app | No |
| Photos (records, reports, memories, a provider's certificates) | Running the app | No |
| Things people write (reviews, questions, reports) | Running the app, safety | No |

For each one: collected, not shared, not only processed for a moment. None is used for adverts or tracking.

`ios/Runner/PrivacyInfo.xcprivacy` says the same for Apple. Keep both in step.

## Permissions in the app

| Permission | Why |
| --- | --- |
| Internet, network state | Accounts and shared data |
| Notifications, vibrate | Reminders and news. Asked only when someone switches one on |
| Keep awake, receive messages | Pushes from Firebase |
| Start after restart | To put reminders back |
| Fingerprint or face | Opening a locked app, if someone switches it on. Bridgr is only told yes or no |

Photos and scanned papers come through the phone's own camera, picker and document scanner, so the app asks for no camera or storage permission on Android.

## iPhone, later

1. Join the Apple Developer Program and open `ios/Runner.xcworkspace` in Xcode.
2. Under Signing, choose your team.
3. For pushes: under Signing and Capabilities add **Push Notifications**, and **Background Modes** with Remote notifications. In your Apple account make an **APNs key**, and upload it in the Firebase console under Project settings, Cloud Messaging.
4. Build, then upload with Xcode or Transporter:

   ```bash
   flutter build ipa --release --dart-define-from-file=server/project.json
   ```

**When Firebase is next updated:** Google stopped publishing Firebase to CocoaPods, which this project uses to build for iPhone. `ios/Podfile` therefore holds one version, 12.19.0. Moving past it means switching to Swift Package Manager first: `flutter config --enable-swift-package-manager`, then take that line out of the Podfile.
