import 'package:flutter/material.dart';
import '../design/icons.dart';

import '../design/tokens.dart';
import 'models.dart';
import 'team.dart';

/// A reason to look for care, in the words a parent would use.
class Need {
  const Need(
    this.id,
    this.label,
    this.plain,
    this.icon,
    this.tone,
    this.group,
    this.say,
  );

  /// `label` is the professional's title; `say` is what a parent would call it.
  final String id, label, plain, group, say;
  final IconData icon;
  final ToneName tone;
}

const _i = Ph.stethoscope;

const needs = <Need>[
  Need(
    'obgyn',
    'Obstetrician & gynaecologist',
    'Pregnancy and women’s health',
    Ph.heartbeat,
    ToneName.mother,
    'Doctors',
    'Pregnancy doctor',
  ),
  Need(
    'fertility',
    'Fertility specialist',
    'When a baby is taking time, for both partners',
    Ph.flower,
    ToneName.cycle,
    'Doctors',
    'Fertility doctor',
  ),
  Need(
    'paediatrician',
    'Paediatrician',
    'Children from birth to 18',
    Ph.baby,
    ToneName.child,
    'Doctors',
    'Child doctor',
  ),
  Need(
    'neonatologist',
    'Neonatologist',
    'Early or unwell newborns',
    Ph.babyCarriage,
    ToneName.child,
    'Doctors',
    'Newborn expert',
  ),
  Need(
    'specialist',
    'Children’s specialist',
    'Heart, brain, kidneys and more',
    _i,
    ToneName.child,
    'Doctors',
    'Child specialist',
  ),
  Need(
    'lactation',
    'Lactation consultant',
    'Breastfeeding help',
    Ph.drop,
    ToneName.mother,
    'Support',
    'Breast-feeding',
  ),
  Need(
    'nutrition',
    'Nutritionist',
    'Eating well, starting solids',
    Ph.carrot,
    ToneName.care,
    'Support',
    'Food & diet',
  ),
  Need(
    'physio',
    'Physiotherapist',
    'Back, pelvic floor, movement',
    Ph.personArmsSpread,
    ToneName.mother,
    'Support',
    'Physio',
  ),
  Need(
    'nurse',
    'Nurse or midwife',
    'Care at home after birth',
    Ph.firstAidKit,
    ToneName.care,
    'Support',
    'Nurse at home',
  ),
  Need(
    'nanny',
    'Nanny',
    'A trained woman to look after your child at home',
    Ph.smiley,
    ToneName.child,
    'Childcare',
    'Nanny',
  ),
  Need(
    'manny',
    'Manny',
    'A trained man to look after your child at home',
    Ph.smiley,
    ToneName.child,
    'Childcare',
    'Manny',
  ),
  Need(
    'development',
    'Speech & occupational therapist',
    'Talking, playing, learning',
    Ph.puzzlePiece,
    ToneName.child,
    'Support',
    'Speech & play',
  ),
  Need(
    'counsellor',
    'Psychologist & counsellor',
    'Your mood, or your child’s',
    Ph.chatsCircle,
    ToneName.care,
    'Support',
    'Someone to talk to',
  ),
  Need(
    'lab',
    'Blood & urine tests',
    'Sample collected at home',
    Ph.testTube,
    ToneName.care,
    'Tests & services',
    'Blood tests',
  ),
  Need(
    'scan',
    'Pregnancy scans',
    'Registered ultrasound centres',
    Ph.waveform,
    ToneName.mother,
    'Tests & services',
    'Scans',
  ),
  Need(
    'vaccine',
    'Vaccination',
    'At a clinic or at home',
    Ph.syringe,
    ToneName.child,
    'Tests & services',
    'Vaccines',
  ),
  Need(
    'hearing',
    'Hearing tests',
    'Newborns and children',
    Ph.ear,
    ToneName.child,
    'Tests & services',
    'Hearing test',
  ),
  Need(
    'shop',
    'Mother & baby shop',
    'Everyday essentials',
    Ph.shoppingBag,
    ToneName.care,
    'Shop',
    'Shop',
  ),
  Need(
    'clinic',
    'Clinic or hospital',
    'A team in one place',
    Ph.hospital,
    ToneName.care,
    'Clinics',
    'Clinic',
  ),
];

/// The same doctor as `obgyn`, asked for by a woman who is not pregnant.
const womenNeed = Need(
  'women',
  'Women’s doctor',
  'Periods, planning and everything else',
  Ph.heart,
  ToneName.cycle,
  'Doctors',
  'Women’s doctor',
);

/// A nanny or a manny, whichever the family likes.
const childcareNeed = Need(
  'childcare',
  'Nanny or manny',
  'A trained babysitter at home, with papers checked',
  Ph.smiley,
  ToneName.child,
  'Childcare',
  'Nanny or manny',
);

/// Looks after children, and is not a health worker: comes home, by the hour
/// or the day, and never sees health records.
bool minds(Provider p) => mindsKind(p.specialty);
bool mindsKind(String? specialty) =>
    specialty == 'nanny' || specialty == 'manny';

/// What the Bridgr team must see before a nanny or manny is listed: the paper,
/// and what a family is told about it.
const childcarePapers = <(String, String)>[
  ('Photo identity', 'Photo identity'),
  ('Police verification certificate', 'Police verification'),
  ('Childcare training certificate', 'Childcare training'),
  ('First aid and CPR certificate', 'First aid and CPR'),
  ('Letters from two families', 'Two families they worked for'),
];

/// A police check is asked for again every year, with a month to do it in.
bool recheckDue(Provider p, DateTime now) =>
    minds(p) &&
    p.isLive &&
    !p.sample &&
    (p.checkedOn == null || daysBetween(p.checkedOn!, now) > 335);

/// A police certificate sent well after the last check, not the one it was
/// based on.
bool recheckSent(Provider p, Iterable<Paper> papers) => papers.any(
  (x) =>
      x.providerId == p.id &&
      x.kind == 'Police verification certificate' &&
      (p.checkedOn == null || daysBetween(p.checkedOn!, x.at) > 30),
);

/// The papers to send, by the kind of work.
List<String> papersOf(Provider p) =>
    minds(p) ? [for (final (x, _) in childcarePapers) x] : Paper.kinds;

/// What a parent would call this person.
String roleOf(Provider p) => p.specialty == 'obgyn'
    ? 'Pregnancy and women’s doctor'
    : needOf(p.specialty).say;

/// Everyday reasons to see somebody, offered before a blank box.
const reasons = <String, List<String>>{
  'obgyn': [
    'I just found out I’m pregnant',
    'My regular check',
    'Pain or sickness',
    'Planning the birth',
    'A second opinion',
  ],
  'women': [
    'My periods are not regular',
    'Painful or heavy periods',
    'Itching or discharge',
    'Birth control',
    'Planning a baby',
    'Trouble getting pregnant',
    'A check-up',
  ],
  'fertility': [
    'We have been trying for a year',
    'My periods are not regular',
    'A low semen report',
    'After a miscarriage',
    'IUI or IVF',
    'A second opinion',
  ],
  'paediatrician': [
    'Fever, cough or cold',
    'Loose motions or vomiting',
    'Vaccines',
    'Feeding or weight',
    'Skin or rash',
    'Growth or behaviour',
  ],
  'neonatologist': [
    'Baby came early',
    'Yellow skin',
    'Feeding or weight',
    'After the NICU',
  ],
  'lactation': ['It hurts', 'Not enough milk', 'Baby will not latch'],
  'development': [
    'Not talking yet',
    'Not walking yet',
    'Attention or behaviour',
  ],
  'childcare': [
    'Going back to work',
    'A few hours’ rest',
    'An evening out',
    'After school',
    'Twins or more',
  ],
  'counsellor': ['Feeling low', 'Worry or panic', 'Trouble at home'],
};

Need needOf(String id) => switch (id) {
  'women' => womenNeed,
  'childcare' => childcareNeed,
  _ => needs.firstWhere((n) => n.id == id, orElse: () => needs.first),
};

const productIcons = <String, IconData>{
  'bag': Ph.suitcaseSimple,
  'belt': Ph.heart,
  'package': Ph.package,
  'gift': Ph.gift,
  'towel': Ph.towel,
  'shirt': Ph.tShirt,
  'dress': Ph.dress,
  'onesie': Ph.baby,
  'drop': Ph.drop,
  'moon': Ph.moon,
  'bath': Ph.bathtub,
  'thermometer': Ph.thermometer,
  'bowl': Ph.bowlFood,
  'tooth': Ph.tooth,
  'book': Ph.bookOpen,
  'couch': Ph.couch,
  'leaf': Ph.leaf,
  'puzzle': Ph.puzzlePiece,
};

class Danger {
  const Danger(this.sign, [this.more = '']);
  final String sign, more;
}

/// Who it is about -> signs that mean "go now".
const dangerSigns = <String, List<Danger>>{
  'I am pregnant': [
    Danger(
      'Baby is moving less, or differently',
      'Go in now, at any hour. Do not wait for morning, and do not wait to count.',
    ),
    Danger('Any bleeding from the vagina'),
    Danger('Water leaking or gushing'),
    Danger('A bad headache, blurred sight or flashing lights'),
    Danger('Pain under the ribs, or sudden swelling of face or hands'),
    Danger('Regular painful tightening before 37 weeks'),
    Danger('Fever, or a fit'),
    Danger('Cannot keep food or water down for a day'),
  ],
  'My periods or women’s health': [
    Danger(
      'Soaking a pad every hour, for 2 hours or more',
      'Or bleeding with faintness or a racing heart.',
    ),
    Danger(
      'Sharp pain low on one side, with a late or missed period',
      'A pregnancy outside the womb needs help within hours.',
    ),
    Danger('Bleeding or strong pain when you know you are pregnant'),
    Danger('Belly pain with fever and a bad-smelling discharge'),
    Danger(
      'Forced or unwanted sex',
      'Any hospital must treat you at once and for free. The women’s helpline is 181.',
    ),
  ],
  'I gave birth recently': [
    Danger('Soaking a pad in an hour, or large clots'),
    Danger('Fever, or bad-smelling discharge'),
    Danger('A bad headache, blurred sight or a fit'),
    Danger('Chest pain or trouble breathing'),
    Danger('One leg swollen, red or painful'),
    Danger(
      'Thoughts of harming yourself or your baby',
      'Call Tele-MANAS on 14416 now, and do not stay alone.',
    ),
  ],
  'Baby under 3 months': [
    Danger('Not feeding, or much less than usual'),
    Danger(
      'Fever of 37.5 °C or more under the arm, or feels cold to touch',
      'In a baby this young, any fever needs a doctor today. If cold, hold skin to skin on the way.',
    ),
    Danger('Fast breathing, grunting, or the chest pulling in'),
    Danger('Very sleepy, floppy, or hard to wake'),
    Danger('A fit, or unusual jerking'),
    Danger('Yellow palms or soles, or yellow skin on the first day'),
    Danger('Blue lips or tongue'),
    Danger('Green vomit, or blood in the stool'),
  ],
  'Older child': [
    Danger('Trouble breathing, or cannot speak or cry normally'),
    Danger('Cannot drink, or vomits everything'),
    Danger('No urine for 8 hours, sunken eyes, very dry mouth'),
    Danger('A fit, or hard to wake'),
    Danger(
      'Fever with a stiff neck, or a rash that does not fade when pressed',
    ),
    Danger(
      'Swallowed a poison, medicine, battery or magnet',
      'Do not make the child vomit. Take the packet with you.',
    ),
    Danger('A head injury with vomiting or drowsiness'),
    Danger(
      'Snake bite or scorpion sting',
      'Keep the limb still, take off rings and go now. For a snake bite, do not cut, tie, suck or wash it.',
    ),
    Danger(
      'A bite or scratch from a dog, cat or monkey',
      'Wash it with soap under running water for 15 minutes. Then go the same day for the rabies vaccine, even for a small one.',
    ),
  ],
};

class Hotline {
  const Hotline(this.number, this.name, this.what);
  final String number, name, what;
}

const hotlines = [
  Hotline('108', 'Ambulance', 'Free, 24 hours'),
  Hotline('112', 'All emergencies', 'Police, fire and medical'),
  Hotline(
    '102',
    'Mother and baby ambulance',
    'Free transport for pregnancy and newborns',
  ),
  Hotline('104', 'Health helpline', 'Advice and information, in many states'),
  Hotline('14416', 'Tele-MANAS', 'Mental health support, 24 hours'),
  Hotline('181', 'Women’s helpline', 'Violence or danger at home, 24 hours'),
  Hotline('1098', 'Childline', 'A child in danger or distress'),
];

class Milestone {
  const Milestone(this.id, this.month, this.area, this.text);
  final String id, area, text;
  final int month;
}

/// Reworded for parents from the AIIMS child neurology milestone card.
const milestones = <Milestone>[
  Milestone('2a', 2, 'Social', 'Smiles back at you'),
  Milestone('2b', 2, 'Language', 'Makes sounds when you talk'),
  Milestone('2c', 2, 'Movement', 'Lifts the head briefly on the tummy'),
  Milestone('4a', 4, 'Movement', 'Holds the head steady'),
  Milestone('4b', 4, 'Hands', 'Looks at own hands and holds a rattle'),
  Milestone('4c', 4, 'Language', 'Squeals and says “aah-goo”'),
  Milestone('4d', 4, 'Hearing', 'Turns towards a sound'),
  Milestone('6a', 6, 'Movement', 'Rolls over and sits with support'),
  Milestone('6b', 6, 'Hands', 'Passes a toy from one hand to the other'),
  Milestone('6c', 6, 'Language', 'Babbles “ba” and “da”'),
  Milestone('6d', 6, 'Social', 'Stretches arms out to be picked up'),
  Milestone('9a', 9, 'Movement', 'Sits without help, crawls or shuffles'),
  Milestone('9b', 9, 'Hands', 'Picks up small things with finger and thumb'),
  Milestone('9c', 9, 'Social', 'Waves bye-bye'),
  Milestone('9d', 9, 'Hearing', 'Responds to their name'),
  Milestone('12a', 12, 'Movement', 'Walks with one hand held'),
  Milestone('12b', 12, 'Language', 'Says 2 or 3 words with meaning'),
  Milestone('12c', 12, 'Social', 'Points at things they want'),
  Milestone('12d', 12, 'Social', 'Plays peek-a-boo'),
  Milestone('18a', 18, 'Movement', 'Walks alone and starts to run'),
  Milestone('18b', 18, 'Language', 'Says about 10 words'),
  Milestone('18c', 18, 'Social', 'Copies housework and points to body parts'),
  Milestone('18d', 18, 'Hands', 'Uses a spoon and stacks 3 blocks'),
  Milestone('24a', 24, 'Language', 'Joins two words, like “more milk”'),
  Milestone('24b', 24, 'Movement', 'Runs well and climbs stairs'),
  Milestone('24c', 24, 'Hands', 'Draws a line and turns pages one by one'),
  Milestone('24d', 24, 'Social', 'Plays near other children'),
  Milestone('36a', 36, 'Language', 'Asks questions and sings rhymes'),
  Milestone('36b', 36, 'Movement', 'Rides a tricycle'),
  Milestone('36c', 36, 'Hands', 'Copies a circle'),
  Milestone('36d', 36, 'Social', 'Shares, takes turns and plays pretend'),
  Milestone('48a', 48, 'Language', 'Tells long stories in full sentences'),
  Milestone('48b', 48, 'Movement', 'Hops on one foot'),
  Milestone('48c', 48, 'Hands', 'Draws a person with 3 or 4 parts'),
  Milestone('48d', 48, 'Social', 'Uses the toilet without help'),
  Milestone('60a', 60, 'Language', 'Says their name and address'),
  Milestone('60b', 60, 'Movement', 'Skips on both feet'),
  Milestone('60c', 60, 'Hands', 'Copies a square and draws pictures'),
  Milestone('60d', 60, 'Social', 'Plays happily with friends'),
];
