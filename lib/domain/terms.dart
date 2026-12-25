/// The terms of use. The app, the sign-up screens and `web/terms.html` are all
/// made from this one text.
library;

import 'privacy.dart';

const termsDate = '25 December 2026';
const termsDraft = policiesChecked
    ? 'In force from $termsDate.'
    : 'Draft of $termsDate. A lawyer must check it before real families use Bridgr.';

const termsShort = [
  'Bridgr helps you find care and keep track. It does not treat anyone.',
  'In an emergency call 108 or go to a hospital. Do not wait for a reply here.',
  'You pay providers and sellers directly. If money has to come back, they send it and we follow it up.',
  'Be kind and be truthful. You can report or block anyone.',
];

const termsParts = <PrivacyPart>[
  (
    title: 'What Bridgr is',
    lead:
        'A place to plan pregnancy, baby and women’s health care, keep records, and book people who give it.',
    points: [
      'Doctors, nurses, labs, clinics and sellers on Bridgr work for themselves. They are responsible for the care they give and the things they sell.',
      'We check the registration details providers give us before families can see them. Please still ask your provider anything you want to know.',
      'Before a nanny or manny is listed, we look at their identity, police verification, training, first aid and two families they worked for. We ask for a new police verification every year. They work for themselves, not for Bridgr. Checked papers are not a promise about a person, so meet them at home first.',
      'Lessons, calculators and charts are general information. They do not replace a doctor who knows you.',
      'Bridgr is not a medical device. It does not diagnose, treat, cure or prevent any illness.',
      'Bridgr is not for emergencies. Call 108, or 112, or go to the nearest hospital.',
    ],
  ),
  (
    title: 'Your account',
    lead: '',
    points: [
      'You must be 18 or older. For a child, a parent or guardian makes the account and agrees for the child.',
      'Give true details, and keep your password to yourself.',
      'Anyone you invite to your family can see everything in it. Invite only people you trust.',
    ],
  ),
  (
    title: 'Booking and paying',
    lead: '',
    points: [
      'A booking is agreed once the provider confirms it. Prices are shown before you book.',
      'You pay the provider directly, by UPI or at the visit. Bridgr does not hold your money.',
      'Cancel 4 hours or more before a visit and anything you paid comes back in full. Later than that, the provider may keep it.',
      'If the provider cancels or does not come, you get everything back.',
      'To ask for money back for another reason, open the booking and choose Ask for a refund. The Bridgr team looks at it with both sides. The provider sends the money, and we follow it up until it arrives.',
    ],
  ),
  (
    title: 'Orders from the shop',
    lead: '',
    points: [
      'You buy from the seller named on the product. The seller packs and delivers it.',
      'You can cancel until it is sent. If something arrives broken, wrong or late, write to Ask Bridgr.',
    ],
  ),
  (
    title: 'What is not allowed',
    lead: 'In messages, reviews, listings, products and photos:',
    points: [
      'Threats, insults, sexual content, or anything that harms a child or another person.',
      'Telling, asking for or hinting at the sex of an unborn baby. It is against the law in India.',
      'False reviews, false qualifications, or pretending to be someone else.',
      'Other people’s private details without their permission.',
      'Selling prescription medicines, infant formula, feeding bottles, teats or baby food, or anything illegal.',
      'Adverts, spam, or trying to break or copy the app.',
    ],
  ),
  (
    title: 'Reporting and blocking',
    lead:
        'You can report a provider, a review, a product or a conversation, and block someone, from the page you are on.',
    points: [
      'We look at every report. We can hide a review, take a product down, pause a listing, or put an account on hold or close it.',
      'We tell the person why, and they can write to Ask Bridgr if they think we are wrong.',
    ],
  ),
  (
    title: 'If you give care or sell',
    lead: '',
    points: [
      'Your registration or licence must be real and current. Tell us if it changes.',
      'Follow the rules of your council and Indian law, including those for video visits and for scans in pregnancy.',
      'If you look after children: be 18 or older, never hit or shame a child, never leave them alone or with someone else, take no photos without the parents’ yes, and give no medicine they have not written down.',
      'Use what a family shares with you only to care for them. Keep your own records, as the law asks.',
      'Bridgr’s share of each completed visit or order is shown before you accept it. We send one bill a month, to be paid by the 10th.',
      'If you owe a family money, send it back without delay.',
    ],
  ),
  (
    title: 'Our part',
    lead:
        'We work to keep Bridgr correct, safe and running, but it may sometimes be down or wrong. Nothing here takes away rights you have under Indian law, including the Consumer Protection Act, 2019.',
    points: [],
  ),
  (
    title: 'Leaving, changes and disputes',
    lead: '',
    points: [
      'You can delete your account in Settings at any time.',
      'We tell you in the app before a change to these terms that matters.',
      'Indian law applies.',
    ],
  ),
  (
    title: 'Complaints',
    lead:
        'Write to Ask Bridgr in the app. The name and contact details of the grievance officer are shown there. We answer that we have your complaint within 24 hours, and settle it within 15 days.',
    points: [],
  ),
];

String termsHtml() => policyHtml(
  title: 'Terms of use',
  from: 'lib/domain/terms.dart',
  test: 'test/privacy_test.dart',
  draft: termsDraft,
  short: termsShort,
  parts: termsParts,
  after: '<a href="privacy.html">Privacy</a>',
);
