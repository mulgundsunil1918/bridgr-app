# Bridgr

One app for women, mothers and children: periods, pregnancy, birth and growing up. Built with Flutter for the web, Android and iOS.

**Live preview:** https://mulgundsunil1918.github.io/bridgr-app/

The live link is a sample preview. People, clinics and prices are made up, payments are simulated, and everything you enter stays in your own browser.

Real accounts are built and tested, but not switched on: they need a Firebase project. See [server/README.md](server/README.md).

## Three sides, one set of data

| Side | What they do |
| --- | --- |
| **Families** | See where they are on the road and what comes next, track periods, growth, vaccines, milestones, feeds and contractions, use simple calculators, book a pregnancy, women's or child doctor, tests and home care, keep records, buy essentials |
| **Providers** | Accept and run visits, write notes, refer, set hours and prices, see earnings. Separate versions for doctors and therapists, labs, clinics with a team, and sellers |
| **Bridgr team** | Verify providers, watch bookings, see gaps in supply by city, set rates, answer questions, moderate reviews |

A booking made on the family side is the same booking the provider accepts. In the preview you can follow one visit all the way through on one device. With accounts, each person uses their own phone.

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

## Who can see what

| | Family | Provider | Bridgr team |
| --- | --- | --- | --- |
| A person's records | Yes | Only that person's, only while the family shares them | Never |
| Name, reason and notes for a visit | Yes | Their own visits | Never |
| That a booking exists, its time and price | Yes | Their own | Yes |
| Mood check answers, periods and cycle | Yes | Never | Never |

The server enforces this, not only the screens. Accounts can pay at the visit or on delivery; no payment company is connected.

## Choices worth knowing

- **No kick counter.** Less movement leads straight to help, because counting can delay care.
- **No drug doses** are shown to parents.
- **No formula, bottles, teats or baby food** in the shop, and sellers cannot list them (Infant Milk Substitutes Act, 1992).
- **Fetal sex is never asked for or shown** (PCPNDT Act, 1994).
- **Records are private by default.** Sharing is for one person, with one provider, until a set date.
- **Medical text is in English only** until clinicians have reviewed translations. Menus and headings are in English, Kannada and Hindi.

Medical wording has not been clinically reviewed yet. It must be before real families use it.

## Run it

```bash
flutter pub get
flutter run -d chrome
```

## Test it

```bash
flutter test
```

`engine_test` covers the rules: dates, WHO growth values, vaccine schedules, double booking, refunds, commission, consent and stock. `flow_test` taps through a full visit. `cycle_test` covers periods and the calculators. `account_test` covers accounts, and opens every signed-in screen. The other files open every screen on a small phone, on a desktop at night, with large text in Kannada, and on a tablet in Hindi. `OUT=shots flutter test test/gallery.dart` saves a picture of each main screen.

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
| `server` | Access rules, local server, how to switch accounts on |

Every change to `main` is tested and then published by GitHub Actions.

## Credits

Growth tables: WHO Child Growth Standards, 2006. Typeface: Anek by Ek Type (OFL). Icons: Phosphor (MIT).
