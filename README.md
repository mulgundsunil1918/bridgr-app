# Bridgr

One app for women, mothers and children: periods, pregnancy, birth and growing up. Built with Flutter for the web, Android and iOS.

**Live preview:** https://mulgundsunil1918.github.io/bridgr-app/

The live link is a sample preview. People, clinics and prices are made up, payments are simulated, and everything you enter stays in your own browser.

Real accounts are built and tested, but not switched on: they need a Firebase project. See [server/README.md](server/README.md).

## Three sides, one set of data

| Side | What they do |
| --- | --- |
| **Families** | Five tabs. **Today:** what matters this week. **Track:** periods, growth charts, vaccines, milestones, first teeth, first foods, medicines given, feeds and sleep, symptoms, blood pressure, contractions; hospital bag, birth wishes, baby names, letters to the baby, and money for the birth. **Learn:** short lessons with real photos and named sources, and myth-or-fact cards. **Doctors:** pregnancy, women's and child doctors, tests, home care, essentials. **Records:** scans and reports, and who may see them |
| **Providers** | Accept and run visits, write notes, refer, set hours and prices, see earnings. Separate versions for doctors and therapists, labs, clinics with a team, and sellers |
| **Bridgr team** | Verify providers, watch bookings, see gaps in supply by city, set rates, answer questions, moderate reviews |

A booking made on the family side is the same booking the provider accepts. In the preview you can follow one visit all the way through on one device. With accounts, each person uses their own phone.

## One colour, one meaning

| Colour | Means |
| --- | --- |
| Coral | Pregnancy and mother |
| Yellow | Periods |
| Green | Baby and child |
| Blue | Doctors and bookings |
| Red | Danger, and nothing else |

## Tools for families

| In the app | What it works out | Based on |
| --- | --- | --- |
| Period tracker | Next period, fertile days, days with a lower chance of pregnancy | FIGO 2018, Wilcox 1995, Standard Days Method (CDC 2024) |
| When is my baby due? | Due date from the last period, a scan or an IVF transfer | ACOG 700 |
| Which vaccines, when? | Every date from the birthday | IAP 2025, national schedule |
| Is my child growing well? | Weight and height against the usual range | WHO 2006 |
| How much weight should I gain? | Range for height and weight before pregnancy | IOM 2009 |
| My baby came early | Corrected age | |
| How tall will my child be? | A range from the parents' heights | Mid-parental height |

Lower-chance days are shown only when cycles are regular enough for the method, and never called safe.

## Text size, light and dark

Settings has six text sizes, on top of whatever the phone is set to, and Light, Dark, or Same as phone. Every screen is tested at 1.8 times the normal size.

## Who can see what

| | Family | Provider | Bridgr team |
| --- | --- | --- | --- |
| A person's records | Yes | Only that person's, only while the family shares them | Never |
| Name, reason and notes for a visit | Yes | Their own visits | Never |
| That a booking exists, its time and price | Yes | Their own | Yes |
| Mood answers, periods, photo diary, birth wishes, questions | Yes | Never | Never |

The server enforces this, not only the screens. With accounts, a family pays the provider directly, in cash or from their own UPI app, and the provider confirms the money arrived. Bridgr never holds it.

## Choices worth knowing

- **No kick counter.** Less movement leads straight to help, because counting can delay care.
- **No drug doses** are shown to parents, with one exception: paracetamol 15 mg/kg for fever after a vaccine, with safety stops.
- **No formula, bottles, teats or baby food** in the shop, and sellers cannot list them (Infant Milk Substitutes Act, 1992).
- **Fetal sex is never asked for or shown** (PCPNDT Act, 1994).
- **Records are private by default.** Sharing is for one person, with one provider, until a set date.
- **Medical text is in English only** until clinicians have reviewed translations. Menus and headings are in English, Kannada and Hindi.

- **Reminders ring from the phone itself**, only after someone switches them on. The lock screen never says why.

## Medical review

Medical wording has not been clinically reviewed yet. It must be before real families use it. The [review sheet](https://mulgundsunil1918.github.io/bridgr-app/review.html) lists every piece of it, with sources, to tick or correct. It starts with the questions that most need a decision. After changing any content, rebuild it with `flutter test test/review_sheet.dart`.

## Run it

```bash
flutter pub get
flutter run -d chrome
```

## Test it

```bash
flutter test
```

`engine_test` covers the rules: dates, WHO growth values, vaccine schedules, double booking, refunds, commission, consent and stock. `flow_test` taps through a full visit. `cycle_test` covers periods and the calculators. `pay_nudge_test` and `pay_screens_test` cover payments and reminders. `lessons_test` checks that every lesson has sources and every photo has a credit. `extras_test` covers names, first foods, medicines given, symptoms and what happens when a pregnancy is lost. `account_test` covers accounts, and opens every signed-in screen. The other files open every screen on a small phone, on a desktop at night, with large text in Kannada, and on a tablet in Hindi. `OUT=shots flutter test test/gallery.dart` saves a picture of each main screen.

`sh server/test.sh` checks shared data and the privacy rules against a local copy of the server.

## Where things are

| Folder | What it holds |
| --- | --- |
| `lib/design` | Colours, type, drawings, shared parts |
| `lib/domain` | Data, rules, care plan, growth tables, sample data |
| `lib/cloud` | Accounts and shared data |
| `lib/family` | Family screens |
| `lib/practice` | Provider screens |
| `lib/ops` | Bridgr team screens |
| `store` | What to type into the app stores, and the steps left |
| `server` | Access rules, local server, how to switch accounts on |

Every change to `main` is tested and then published by GitHub Actions.

## Credits

Growth tables: WHO Child Growth Standards, 2006. Typeface: Anek by Ek Type (OFL). Icons: Phosphor (MIT). Lesson photos: Wikimedia Commons, each credited under the picture and in Learn, Sources and photo credits. The photos keep their own licences.
