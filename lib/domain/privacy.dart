/// The privacy policy. The app, the sign-up screens and `web/privacy.html` are
/// all made from this one text, so they cannot say different things.
library;

// ── Fill these in before launch (see LAUNCH.md) ────────────────────────────
/// Shown in the privacy policy and the terms. Google Play asks for one.
const contactEmail = '';

/// Set to true once a lawyer has checked both policies. The word “Draft” goes.
const policiesChecked = false;

const privacyDate = '25 December 2026';
const privacyDraft = policiesChecked
    ? 'In force from $privacyDate.'
    : 'Draft of $privacyDate. A lawyer must check it before real families use Bridgr.';

/// What it comes down to, for someone who reads nothing else.
const privacyShort = [
  'Health details belong to your family.',
  'A provider sees a person only while you share them, until the date you set.',
  'The Bridgr team cannot open health details.',
  'We do not sell data or show adverts.',
  'You can take a copy, correct it or erase it at any time.',
];

typedef PrivacyPart = ({String title, String lead, List<String> points});

const privacyParts = <PrivacyPart>[
  (
    title: 'If you are looking at the preview',
    lead:
        'The people in it are made up. What you type or photograph stays in your own browser or phone, and is not sent to us. The website is hosted by GitHub, which sees your internet address, as any host does.',
    points: [],
  ),
  (
    title: 'What we keep, and why',
    lead: 'If you have an account:',
    points: [
      'Email address, and a password we cannot read: to sign you in.',
      'Names, dates of birth or due dates, and basic health facts: to plan visits, tests and vaccines.',
      'Records, growth, blood pressure, vaccines and medicines given: to keep them in one place.',
      'A profile photo of each person, if you add one: so you and the doctors you choose can tell who is who.',
      'Periods, mood answers, photos, birth wishes, questions and lists: for you.',
      'Phone number, state, city, and an address for home visits: so a provider can reach you.',
      'Bookings, orders and messages: to arrange care.',
      'From providers: name, qualification, registration number, prices and place of work, so we can check them and families can choose. Photos of certificates, and for nannies and mannies a police verification, so we can check them; families never see those.',
      'What you report, and what you write to Ask Bridgr: to sort it out.',
    ],
  ),
  (
    title: 'Who can see it',
    lead: '',
    points: [
      'Your family: everything.',
      'A provider: the bookings and messages you send them. Records, growth, vaccines and the profile photo only while you share that person.',
      'Never a provider: periods, mood answers, photo diary, birth wishes, questions and helper lists.',
      'The Bridgr team: your name, phone number and city, that a booking or order exists, its time and its price, and what you report or write to Ask Bridgr. Not health details. Each person on the team sees only what their job needs, and what they do is written in a log.',
      'Google Firebase stores accounts for us. Data is encrypted while it travels and where it is stored.',
    ],
  ),
  (
    title: 'What we do not do',
    lead: '',
    points: [
      'We do not sell data, show adverts or use tracking tools.',
      'We do not take payments. You pay a provider directly.',
      'We never ask for or show the sex of an unborn baby.',
      'Phone reminders are set on your phone, not sent through a server.',
      'If you open Bridgr with a fingerprint or your face, your phone does the checking. Bridgr is only told yes or no.',
      'If you switch on news, Firebase keeps an ID for your phone or browser so a push can reach it. The push only says that there is something to read. It is removed when you switch news off or sign out.',
    ],
  ),
  (
    title: 'Children',
    lead:
        'A parent or guardian makes the account, agrees for the child and enters the details. Children do not have accounts. We never use a child’s details to track them or show them adverts.',
    points: [],
  ),
  (
    title: 'How long we keep it',
    lead:
        'Until you remove it or delete your account. A provider keeps their own notes and the booking details of visits that took place, as clinics must.',
    points: [],
  ),
  (
    title: 'Your rights',
    lead:
        'India’s Digital Personal Data Protection Act, 2023 gives you these rights. We answer within 90 days.',
    points: [
      'See and copy: Settings, Get a copy of my data.',
      'Correct or remove any person, record or entry in the app.',
      'Take back your agreement: stop sharing under Who can see records, or delete your account in Settings.',
      'Name someone to act for you if you die or cannot act yourself: write to Ask Bridgr.',
      'Complain: write to Ask Bridgr first. If that does not settle it, you can go to the Data Protection Board of India.',
    ],
  ),
  (
    title: 'If something goes wrong',
    lead:
        'If your data is ever lost or seen by someone who should not have it, we will tell you without delay: what happened, what it could mean for you, what we are doing, and what you can do.',
    points: [],
  ),
  (
    title: 'If this page changes',
    lead: 'We will tell you in the app before a change that matters.',
    points: [],
  ),
  (
    title: 'Ask us',
    lead:
        'In the app, open Settings, then Ask Bridgr. The name and contact details of the grievance officer are shown there.${contactEmail == '' ? '' : ' You can also write to $contactEmail.'}',
    points: [],
  ),
];

/// The same text as a plain web page.
String privacyHtml() => policyHtml(
  title: 'Privacy',
  from: 'lib/domain/privacy.dart',
  test: 'test/privacy_test.dart',
  draft: privacyDraft,
  short: privacyShort,
  parts: privacyParts,
  after:
      '<a href="delete-account.html">Delete your account and data</a>, <a href="terms.html">Terms of use</a>',
);

String policyHtml({
  required String title,
  required String from,
  required String test,
  required String draft,
  required List<String> short,
  required List<PrivacyPart> parts,
  required String after,
}) {
  String e(String s) => s.replaceAll('&', '&amp;').replaceAll('<', '&lt;');
  final b = StringBuffer();
  for (final p in parts) {
    b.writeln('<h2>${e(p.title)}</h2>');
    if (p.lead.isNotEmpty) b.writeln('<p>${e(p.lead)}</p>');
    if (p.points.isNotEmpty) {
      b.writeln('<ul>');
      for (final x in p.points) {
        b.writeln('<li>${e(x)}</li>');
      }
      b.writeln('</ul>');
    }
  }
  return """
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>$title, Bridgr</title>
<!-- Made from $from. Change it there, then run: WRITE=1 flutter test $test -->
<style>
body{margin:0;background:#F1F4FB;color:#17254A;font:17px/1.6 system-ui,sans-serif}
main{max-width:680px;margin:0 auto;padding:40px 22px 80px}h1{font-size:34px;line-height:1.15;margin:0 0 6px}
h2{font-size:21px;margin:34px 0 6px}a{color:inherit}p,ul{margin:0 0 12px}li{margin-bottom:6px}small{color:#5A6685}
.short{background:#fff;border-radius:16px;padding:16px 20px 6px;margin:20px 0}
@media(prefers-color-scheme:dark){body{background:#101A33;color:#EDF1FA}.short{background:#182544}small{color:#A9B4CF}}
</style>
</head>
<body>
<main>
<h1>$title</h1>
<p><small>${e(draft)}</small></p>
<div class="short">
<p><b>In short</b></p>
<ul>
${short.map((x) => '<li>${e(x)}</li>').join('\n')}
</ul>
</div>
${b.toString().trimRight()}
<p>$after</p>
</main>
</body>
</html>
""";
}
