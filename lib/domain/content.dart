import 'package:flutter/material.dart';
import '../design/icons.dart';

import '../design/tokens.dart';
import 'models.dart';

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
    ToneName.teal,
    'Doctors',
    'Pregnancy doctor',
  ),
  Need(
    'paediatrician',
    'Paediatrician',
    'Children from birth to 18',
    Ph.baby,
    ToneName.amber,
    'Doctors',
    'Child doctor',
  ),
  Need(
    'neonatologist',
    'Neonatologist',
    'Early or unwell newborns',
    Ph.babyCarriage,
    ToneName.coral,
    'Doctors',
    'Newborn expert',
  ),
  Need(
    'specialist',
    'Children’s specialist',
    'Heart, brain, kidneys and more',
    _i,
    ToneName.blue,
    'Doctors',
    'Child specialist',
  ),
  Need(
    'lactation',
    'Lactation consultant',
    'Breastfeeding help',
    Ph.drop,
    ToneName.coral,
    'Support',
    'Breast-feeding',
  ),
  Need(
    'nutrition',
    'Nutritionist',
    'Eating well, starting solids',
    Ph.carrot,
    ToneName.teal,
    'Support',
    'Food & diet',
  ),
  Need(
    'physio',
    'Physiotherapist',
    'Back, pelvic floor, movement',
    Ph.personArmsSpread,
    ToneName.blue,
    'Support',
    'Physio',
  ),
  Need(
    'nurse',
    'Nurse or midwife',
    'Care at home after birth',
    Ph.firstAidKit,
    ToneName.coral,
    'Support',
    'Nurse at home',
  ),
  Need(
    'development',
    'Speech & occupational therapist',
    'Talking, playing, learning',
    Ph.puzzlePiece,
    ToneName.amber,
    'Support',
    'Speech & play',
  ),
  Need(
    'counsellor',
    'Psychologist & counsellor',
    'Your mood, or your child’s',
    Ph.chatsCircle,
    ToneName.teal,
    'Support',
    'Someone to talk to',
  ),
  Need(
    'lab',
    'Blood & urine tests',
    'Sample collected at home',
    Ph.testTube,
    ToneName.blue,
    'Tests & services',
    'Blood tests',
  ),
  Need(
    'scan',
    'Pregnancy scans',
    'Registered ultrasound centres',
    Ph.waveform,
    ToneName.teal,
    'Tests & services',
    'Scans',
  ),
  Need(
    'vaccine',
    'Vaccination',
    'At a clinic or at home',
    Ph.syringe,
    ToneName.amber,
    'Tests & services',
    'Vaccines',
  ),
  Need(
    'hearing',
    'Hearing tests',
    'Newborns and children',
    Ph.ear,
    ToneName.blue,
    'Tests & services',
    'Hearing test',
  ),
  Need(
    'shop',
    'Mother & baby shop',
    'Everyday essentials',
    Ph.shoppingBag,
    ToneName.coral,
    'Shop',
    'Shop',
  ),
  Need(
    'clinic',
    'Clinic or hospital',
    'A team in one place',
    Ph.hospital,
    ToneName.blue,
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
  ToneName.amber,
  'Doctors',
  'Women’s doctor',
);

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
  'counsellor': ['Feeling low', 'Worry or panic', 'Trouble at home'],
};

Need needOf(String id) => id == 'women'
    ? womenNeed
    : needs.firstWhere((n) => n.id == id, orElse: () => needs.first);

const cities = [
  'Bengaluru',
  'Mysuru',
  'Mangaluru',
  'Hubballi–Dharwad',
  'Belagavi',
];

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
  'Baby under 2 months': [
    Danger('Not feeding, or much less than usual'),
    Danger(
      'Fever of 38 °C or more, or feels cold to touch',
      'In a baby this young, any fever needs a doctor today.',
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
    Danger('Swallowed a poison, medicine, battery or magnet'),
    Danger('A head injury with vomiting or drowsiness'),
    Danger('Snake or scorpion sting, or any dog bite'),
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
  Hotline('104', 'Health helpline', 'Advice and information, Karnataka'),
  Hotline('14416', 'Tele-MANAS', 'Mental health support, 24 hours'),
  Hotline('181', 'Women’s helpline', 'Violence or danger at home, 24 hours'),
  Hotline('1098', 'Childline', 'A child in danger or distress'),
];

class Article {
  const Article(
    this.id,
    this.title,
    this.stage,
    this.minutes,
    this.points,
    this.when,
    this.source,
    this.need,
  );
  final String id, title, stage, when, source, need;
  final int minutes;
  final List<(String, String)> points;
}

const articles = <Article>[
  Article(
    'normal-period',
    'What is a normal period?',
    'women',
    2,
    [
      (
        '24 to 38 days apart',
        'Count from the first day of one to the first day of the next. A few days either way is fine.',
      ),
      (
        'Up to 8 days of bleeding',
        'Changing a full pad every 3 or 4 hours on the heavy days is usual.',
      ),
      (
        'Cramps you can live with',
        'Warmth and gentle movement help. Pain that keeps you from work or school is not something to put up with.',
      ),
    ],
    'See a doctor if you soak a pad every hour, bleed between periods or after sex, or miss three periods in a row.',
    'FIGO, 2018; ACOG',
    'women',
  ),
  Article(
    'irregular',
    'Periods that come and go',
    'women',
    2,
    [
      (
        'Common, and worth checking',
        'Stress, weight changes, thyroid trouble and polycystic ovaries (PCOS) can all change your periods.',
      ),
      (
        'Signs of PCOS',
        'Periods more than 38 days apart, hair on the chin or chest, and acne that will not go.',
      ),
      (
        'It can be treated',
        'Sleep, movement and food make a real difference, and there are good medicines. Most women with PCOS can have children.',
      ),
    ],
    'See a doctor if your periods are often more than 38 days apart, or have stopped for three months.',
    'International PCOS guideline, 2023',
    'women',
  ),
  Article(
    'protection',
    'Ways to avoid pregnancy',
    'women',
    3,
    [
      (
        'Fit and forget',
        'A copper-T or hormone coil works for years. Fewer than 1 in 100 women get pregnant in a year. It comes out whenever you want a baby.',
      ),
      (
        'Every day, or every three months',
        'Pills and injections work well when taken on time. A doctor checks which suits you.',
      ),
      (
        'Condoms',
        'The only one that also protects from infections. Use a new one each time, from start to finish.',
      ),
      (
        'Counting days',
        'The least reliable. About 1 in 8 women get pregnant within a year, and it only suits very regular periods.',
      ),
    ],
    'Had sex without protection? See a doctor or chemist today. An emergency pill works best straight away.',
    'WHO family planning handbook, 2022; CDC, 2024',
    'women',
  ),
  Article(
    'planning',
    'Getting ready for a baby',
    'women',
    2,
    [
      (
        'Folic acid first',
        'Start before you get pregnant. Ask your doctor which one is right for you.',
      ),
      (
        'One visit saves many',
        'Check blood count, sugar, thyroid, rubella protection and any medicines you take.',
      ),
      (
        'Give it time',
        'Most couples get pregnant within a year of trying. Sex every 2 or 3 days is enough.',
      ),
    ],
    'See a doctor after a year of trying, or after 6 months if you are 35 or older.',
    'WHO preconception care; NICE CG156',
    'women',
  ),
  Article(
    'checks',
    'Checks worth having',
    'women',
    2,
    [
      (
        'A cervical screen from 30',
        'It finds changes years before cancer. In India it is offered every 5 years from 30 to 65, free at many government centres.',
      ),
      (
        'The HPV vaccine',
        'It prevents most cervical cancer. Best between 9 and 14, and still useful later.',
      ),
      (
        'Know your breasts',
        'Tell a doctor about any new lump, dimple or discharge.',
      ),
      (
        'Blood pressure and sugar',
        'Once a year from 30, sooner if they run in your family.',
      ),
    ],
    'See a doctor soon for bleeding after sex, or any new breast lump.',
    'Government of India screening framework; WHO',
    'women',
  ),
  Article(
    'movements',
    'Your baby’s movements',
    'pregnancy',
    2,
    [
      (
        'Learn the pattern',
        'From about 24 weeks you will notice when your baby is usually active. That pattern is what matters, not a number.',
      ),
      (
        'You do not need to count',
        'Counting to ten has not been shown to keep babies safer, and it can make people wait when they should go in.',
      ),
      (
        'Movements do not slow down near the end',
        'Babies keep moving right up to labour. “Less room to move” is a myth.',
      ),
    ],
    'If movements are fewer, weaker or just different, go to your hospital now. If it happens again, go again.',
    'RCOG Green-top Guideline 57',
    'obgyn',
  ),
  Article(
    'eating',
    'Eating in pregnancy',
    'pregnancy',
    3,
    [
      (
        'One extra meal is enough',
        'About a bowl of dal and rice more than usual from the fourth month. You are not eating for two.',
      ),
      (
        'Iron with something sour',
        'Greens, ragi, dal, dates or egg with lemon or amla. Keep tea and coffee an hour away from meals and iron tablets.',
      ),
      (
        'Common fruit is safe',
        'There is no good evidence that ordinary amounts of ripe papaya or pineapple cause miscarriage.',
      ),
      (
        'Leave these out',
        'Alcohol, tobacco in any form, unboiled milk, raw egg or meat, and cut fruit left standing.',
      ),
    ],
    'See a doctor if you cannot keep food or water down for a day, or if you are losing weight.',
    'ICMR-NIN Dietary Guidelines, 2024',
    'nutrition',
  ),
  Article(
    'labour',
    'How to tell labour has started',
    'pregnancy',
    2,
    [
      (
        'Tightenings that build',
        'Real contractions come regularly, last longer and get stronger. Walking or resting does not stop them.',
      ),
      (
        'A plug of mucus',
        'It can come away days before labour. A little pink is normal. Bright red bleeding is not.',
      ),
      (
        'Your water may break',
        'It can gush or trickle. Note the time and colour and go in.',
      ),
    ],
    'Go in when contractions are about 5 minutes apart, or straight away for bleeding, green or brown water, or less movement.',
    'WHO intrapartum care, 2018',
    'obgyn',
  ),
  Article(
    'first-feed',
    'The first days of breastfeeding',
    'newborn',
    3,
    [
      (
        'Start in the first hour',
        'Skin to skin, as soon as you can, after a normal birth or a caesarean.',
      ),
      (
        'Small tummy, frequent feeds',
        '8 to 12 feeds in 24 hours is normal. The first thick yellow milk is exactly what your baby needs.',
      ),
      (
        'It should not keep hurting',
        'If it hurts beyond the first few seconds, the latch can usually be fixed.',
      ),
      (
        'Only breast milk for 6 months',
        'No water, honey, ghutti or gripe water.',
      ),
    ],
    'Ask for help if there are fewer than 6 wet nappies a day after day 5, or if your baby is too sleepy to feed.',
    'WHO; IAP',
    'lactation',
  ),
  Article(
    'jaundice',
    'Yellow skin in newborns',
    'newborn',
    2,
    [
      (
        'It is common',
        'More than half of babies look a little yellow in the first week.',
      ),
      (
        'Look in daylight',
        'Press the skin gently and look at the colour underneath. It starts at the face and moves down.',
      ),
      (
        'Sunlight is not treatment',
        'It can overheat or burn a newborn. If treatment is needed, it is special blue light in hospital.',
      ),
    ],
    'Go today if your baby is yellow in the first 24 hours, has yellow palms or soles, feeds poorly or is very sleepy.',
    'NNF; IAP',
    'paediatrician',
  ),
  Article(
    'safe-sleep',
    'Safe sleep',
    'newborn',
    2,
    [
      (
        'On the back, every time',
        'For naps and at night, until the first birthday.',
      ),
      (
        'Firm and clear',
        'A firm, flat surface with no pillows, thick quilts or soft toys.',
      ),
      (
        'Same room, own space',
        'Close enough to reach. Never share a sofa, and never share a bed after alcohol, smoking or sleeping tablets.',
      ),
    ],
    'Call 108 if your baby is blue, limp or not breathing normally.',
    'AAP safe sleep, 2022; IAP',
    'paediatrician',
  ),
  Article(
    'fever',
    'Fever in children',
    'childhood',
    2,
    [
      (
        'How the child looks matters more than the number',
        'A child who drinks, plays and responds is usually coping.',
      ),
      (
        'Fluids and light clothes',
        'Offer drinks often. Do not use ice, cold water or alcohol on the skin.',
      ),
      (
        'Ask before giving medicine',
        'The right amount depends on weight. Check with your paediatrician.',
      ),
    ],
    'See a doctor today for any fever under 3 months, fever beyond 3 days, or a child who is drowsy, breathing fast or not drinking.',
    'IAP; NICE NG143',
    'paediatrician',
  ),
  Article(
    'solids',
    'Starting solid food',
    'childhood',
    3,
    [
      (
        'Around 6 months',
        'When your baby sits with support, holds the head steady and shows interest in food.',
      ),
      (
        'Thick, not watery',
        'Ragi, mashed dal and rice, banana, or vegetables with a little ghee. It should stay on the spoon.',
      ),
      (
        'Add variety early',
        'Egg, curd, fish and groundnut paste in small amounts can start from 6 months.',
      ),
      (
        'Not before one year',
        'No honey, added salt or sugar, or cow’s milk as the main drink. No whole nuts before 5.',
      ),
    ],
    'Ask your paediatrician first if your baby has severe eczema or has reacted to a food.',
    'WHO complementary feeding, 2023; IAP',
    'nutrition',
  ),
  Article(
    'talking',
    'Helping your child talk',
    'childhood',
    2,
    [
      (
        'Talk through the day',
        'Name what you see and do. Your home language is the right language, and two or three are fine.',
      ),
      (
        'Wait for the reply',
        'Count to five in your head. A sound or a point is a reply.',
      ),
      ('No screens before 2', 'After that, an hour a day at most, together.'),
    ],
    'Ask for a check if there is no babble or pointing by 12 months, no words by 18 months, or no two-word phrases by 2 years, or if your child loses words.',
    'IAP; AIIMS milestones',
    'development',
  ),
  Article(
    'mood',
    'Feeling low after birth',
    'birth',
    2,
    [
      (
        'Tears in the first two weeks are common',
        'The “baby blues” usually pass by themselves with rest and support.',
      ),
      (
        'Longer than two weeks is different',
        'About one in five new mothers in India has postnatal depression. It is an illness, not a failing.',
      ),
      (
        'It gets better with treatment',
        'Talking therapy works, and there are medicines that are safe while breastfeeding.',
      ),
    ],
    'Call Tele-MANAS on 14416 any time. If you think of harming yourself or your baby, call now and stay with someone.',
    'WHO; Upadhyay et al., Bull WHO 2017',
    'counsellor',
  ),
  Article(
    'recovery',
    'Recovering from birth',
    'birth',
    2,
    [
      (
        'Bleeding fades over weeks',
        'Bright red at first, then pink, then pale. It can last up to six weeks.',
      ),
      (
        'Eat and drink normally',
        'Dal, vegetables, fruit, egg and plenty of water. Avoiding foods slows healing.',
      ),
      (
        'Move a little each day',
        'Short walks lower the risk of clots. Start pelvic floor squeezes when it feels comfortable.',
      ),
    ],
    'Go in if you soak a pad in an hour, or have fever, a bad headache, chest pain or one swollen leg.',
    'WHO postnatal care, 2022',
    'nurse',
  ),
  Article(
    'teen',
    'Staying close through the teens',
    'development',
    2,
    [
      (
        'Sleep comes first',
        '8 to 10 hours. Phones charge outside the bedroom.',
      ),
      (
        'Ask, then listen',
        'Side by side, in the car or while cooking, is easier than face to face.',
      ),
      (
        'Privacy with the doctor',
        'From about 12, part of each visit can be one to one.',
      ),
    ],
    'Get help for lasting low mood, self-harm, weight changes or skipping school. Tele-MANAS is 14416.',
    'IAP adolescent health',
    'counsellor',
  ),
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
