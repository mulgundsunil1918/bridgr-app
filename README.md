# Bridgr

One app for women, mothers and children: periods, pregnancy, birth and growing up. Built with Flutter for the web, Android and iOS.

**Live preview:** https://mulgundsunil1918.github.io/bridgr-app/

The live link is a sample preview. People, clinics and prices are made up, payments are simulated, and everything you enter stays in your own browser.

Real accounts are built and tested, but not switched on: they need a Firebase project. **[LAUNCH.md](LAUNCH.md) has every step, from Firebase to the Play Store.**

## Three sides, one set of data

| Side | What they do |
| --- | --- |
| **Families** | Five simple tabs, each with one heading, a few big buttons, and the rest folded under plain names. One search box finds any page, lesson or service. **Overview:** one person at a glance, what to do now, the roadmap and the memory book. **Track:** periods, growth charts, vaccines, milestones, first teeth, first foods, a meal planner with recipes, medicines given, feeds and sleep, symptoms, blood pressure, contractions; hospital bag, birth wishes, baby names, letters to the baby, and money for the birth. **Learn:** more than 300 short lessons with named sources, and more than 160 myth-or-fact cards. **Services:** pregnancy, women's and child doctors, tests, home care, nannies and mannies whose papers are checked, essentials. **Records:** scans and reports, and who may see them |
| **Providers** | Accept and run visits, write notes, refer, set hours, prices and time away, see earnings and bills, keep certificates. Separate versions for doctors and therapists, labs, clinics with a team, and sellers |
| **Bridgr team** | A dashboard for running it all: onboarding, bookings and orders, payments, refunds and monthly bills, questions, safety reports and reviews, notices, cities, rates and switches. Colleagues join by code, in eight roles, and each role sees only its own area |

A booking made on the family side is the same booking the provider accepts. In the preview you can follow one visit all the way through on one device. With accounts, each person uses their own phone.

## One colour, one meaning

| Colour | Means |
| --- | --- |
| Blue | Babies and children, the same blue as PediAid |
| Teal | Pregnancy, birth and the weeks after, as in ObgAid |
| Magenta purple (#6C244C) | Women’s health: periods, infertility, health checks |
| Navy and white | Everything shared: services, records, settings |
| Red | Danger, and nothing else |

Drawings are single-line pen sketches in the same colours, never shaded or gone over twice. Nothing else is coloured.

## More than one of anyone

A family can hold several women and children. Twins and triplets can be set while pregnant, added at birth in one go, or added later. Each twin keeps their own birth date and time, so one born at 11:59 pm and the other at 12:01 am is fine. Vaccines, feeds, visits and records can be marked for the other twin in the same tap. **Manage profiles** changes, reorders or removes anyone. The start page always offers **Just explore the app** and **Reset and start fresh**.

## Tools for families

| In the app | What it works out | Based on |
| --- | --- | --- |
| Period tracker | Next period, fertile days, days with a lower chance of pregnancy | FIGO 2018, Wilcox 1995, Standard Days Method (CDC 2024) |
| When is my baby due? | Due date from the last period, a scan or an IVF transfer | ACOG 700 |
| Vaccine prices | Brands to compare, and what to keep ready by visit, year and age 18 | Printed prices, December 2026 |
| Which vaccines, when? | Every date from the birthday | IAP 2025, national schedule |
| Is my child growing well? | Weight and height against the usual range | WHO 2006. Fenton 2025 for babies born early, up to 50 weeks |
| Save all charts as a PDF | A4 pages with name, date, every chart and a table of all measurements | The same charts |
| How much weight should I gain? | Range for height and weight before pregnancy | IOM 2009 |
| When a baby is taking time | When to see a doctor, tests for both, a semen report explained, treatments and usual costs | WHO infertility guideline 2025, WHO semen manual 2021, ART Act 2021, HFEA |
| Meal planner | A week of meals from 6 months to 2 years: how much, how thick, one new food at a time, 33 recipes, a shopping list and an A4 page for the kitchen | IAP feeding guides 2016 and 2021 |
| My baby came early | Corrected age | |
| How tall will my child be? | A range from the parents' heights | Mid-parental height |

Lower-chance days are shown only when cycles are regular enough for the method, and never called safe.

## Hospital visits, papers and the memory book

A child's hospital visits, past or new, go into their records and onto their roadmap, with reports attached. Papers are scanned with the phone's own document scanner (Google's on Android, Apple's on iPhone), which finds the edges and straightens the page. The memory book prints as A4 pages with a chosen title, colour, cover, photos per page and extra pages, and suggests what would make it nicer.

## Towns

The list has about 5,500 towns. Someone in a smaller place picks the nearest big city, and services are shown from nearest to farthest.

## Text size, light and dark

Settings has six text sizes, on top of whatever the phone is set to, and Light, Dark, or Same as phone. Every screen is tested at 1.8 times the normal size.

The tests also check, on every screen, that each button is at least 48 by 48 and has a name, that no words are smaller than 12, that no sketch lies over words or another sketch, and that there is a way back. Both colour sets are checked for WCAG AA contrast.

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

## Before launch

The full list is Part 1 of [LAUNCH.md](LAUNCH.md): the name, a Google organisation account, clinical sign-off, a lawyer's check, and permission for the Fenton chart (CC BY-NC-ND 4.0, so not for commercial use without it).

## Run it

```bash
flutter pub get
flutter run -d chrome
```

## Test it

```bash
flutter test
```

`engine_test` covers the rules: dates, WHO growth values, vaccine schedules, double booking, refunds, commission, consent and stock. `flow_test` taps through a full visit. `cycle_test` covers periods and the calculators. `pay_nudge_test` and `pay_screens_test` cover payments and reminders. `search_test` checks that the words families type find the right page. `lessons_test` checks that every lesson has sources and every photo has a credit. `extras_test` covers names, first foods, a meal planner with recipes, medicines given, symptoms and what happens when a pregnancy is lost. `account_test` covers accounts, and opens every signed-in screen. `prices_test` covers what the vaccines will cost, and `childcare_test` covers nannies and mannies, repeat bookings and the yearly police check. `twins_test` covers twins and hospital visits, `contrast_test` covers the colours. `complete_test` covers the PIN and fingerprint lock, blocking, refunds, bills, time away and notices. The other files open every screen on a small phone, on a desktop at night, with large text in Kannada, and on a tablet in Hindi. `OUT=shots flutter test test/gallery.dart` saves a picture of each main screen.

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
| `store` | What to type into the app stores, letters to send, and the scripts that rename, sign and build |
| `server` | Access rules, local server, the script that connects Firebase |

Every change to `main` is tested and then published by GitHub Actions.

## Credits

Growth tables: WHO Child Growth Standards, 2006. Preterm growth: Fenton, Elmrayed and Alshaikh, 2025, [doi 10.1111/ppe.70035](https://doi.org/10.1111/ppe.70035). Typeface: Anek by Ek Type (OFL). Icons: Phosphor (MIT). Towns: Wikidata (CC0). Lesson photos: Wikimedia Commons, each credited under the picture and in Learn, Sources and photo credits. The photos keep their own licences.
