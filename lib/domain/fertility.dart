import 'lessons.dart';
import 'myths.dart';

/// Everything about a baby that is taking time. It sits under women’s health,
/// apart from pregnancy, and speaks to both partners.
const fertilityRefs = <String, Ref>{
  'whoFert': Ref(
    'WHO',
    'Recommendations for the prevention, diagnosis and treatment of infertility',
    '2025',
    'https://pmc.ncbi.nlm.nih.gov/articles/PMC12769440/',
  ),
  'nhsFert': Ref(
    'NHS, United Kingdom',
    'Infertility',
    '',
    'https://www.nhs.uk/conditions/infertility/',
  ),
  'nhsFertCause': Ref(
    'NHS, United Kingdom',
    'Causes of infertility',
    '',
    'https://www.nhs.uk/conditions/infertility/causes/',
  ),
  'nhsFertTest': Ref(
    'NHS, United Kingdom',
    'Infertility: diagnosis',
    '',
    'https://www.nhs.uk/conditions/infertility/diagnosis/',
  ),
  'nhsFertTreat': Ref(
    'NHS, United Kingdom',
    'Infertility: treatment',
    '',
    'https://www.nhs.uk/conditions/infertility/treatment/',
  ),
  'nhsIvf': Ref(
    'NHS, United Kingdom',
    'IVF',
    '',
    'https://www.nhs.uk/tests-and-treatments/ivf/',
  ),
  'whoSemen': Ref(
    'WHO',
    'Laboratory manual for the examination of human semen, 6th edition',
    '2021',
    'https://www.who.int/publications/i/item/9789240030787',
  ),
  'ohss': Ref(
    'RCOG, United Kingdom',
    'Ovarian hyperstimulation syndrome',
    '',
    'https://www.rcog.org.uk/for-the-public/browse-our-patient-information/ovarian-hyperstimulation-syndrome/',
  ),
  'hfeaRisk': Ref(
    'HFEA, United Kingdom',
    'Risks of fertility treatment',
    '',
    'https://www.hfea.gov.uk/treatments/explore-all-treatments/risks-of-fertility-treatment/',
  ),
  'hfeaIcsi': Ref(
    'HFEA, United Kingdom',
    'Injecting one sperm into the egg (ICSI)',
    '',
    'https://www.hfea.gov.uk/treatments/explore-all-treatments/intracytoplasmic-sperm-injection-icsi/',
  ),
  'hfeaExtras': Ref(
    'HFEA, United Kingdom',
    'Treatment add-ons',
    '',
    'https://www.hfea.gov.uk/treatments/treatment-add-ons/',
  ),
  'hfeaFreeze': Ref(
    'HFEA, United Kingdom',
    'Egg freezing',
    '',
    'https://www.hfea.gov.uk/treatments/fertility-preservation/egg-freezing/',
  ),
  'artAct': Ref(
    'Parliament of India',
    'The Assisted Reproductive Technology (Regulation) Act',
    '2021',
    'https://www.indiacode.nic.in/handle/123456789/17031',
  ),
  'ivfCost': Ref(
    'ICMR and Department of Health Research',
    'What IVF costs couples in India',
    '2023',
    'https://htain.dhr.gov.in/images/pdf/Policy_Briefs/79.Policy_Brief_IVF.pdf',
  ),
  'asrmTry': Ref(
    'American Society for Reproductive Medicine',
    'Optimizing natural fertility',
    '2021',
    'https://www.asrm.org/practice-guidance/practice-committee-documents/optimizing-natural-fertility-a-committee-opinion-2021/',
  ),
  'asrmBed': Ref(
    'American Society for Reproductive Medicine',
    'Performing the embryo transfer',
    '2017',
    'https://www.asrm.org/practice-guidance/practice-committee-documents/performing-the-embryo-transfer-a-guideline-2017/',
  ),
  'cara': Ref(
    'Central Adoption Resource Authority, India',
    'Adopting a child',
    '',
    'https://cara.wcd.gov.in/',
  ),
};

const fertilityLessons = <Lesson>[
  Lesson(
    'fert-her',
    'Why it happens: her side',
    'fertility',
    2,
    [
      (
        'No egg is released',
        'The most common reason. PCOS, now also called PMOS, and thyroid trouble often cause it. Periods are usually far apart, or absent.',
      ),
      (
        'The tubes are blocked',
        'An old infection, surgery or endometriosis can scar them, so egg and sperm never meet.',
      ),
      (
        'The womb',
        'Some fibroids, scars or a wall inside the womb can make it hard for a pregnancy to settle.',
      ),
      (
        'Age',
        'Eggs become fewer with time, and faster from the mid-thirties. This is nobody’s fault.',
      ),
    ],
    'See a doctor soon if your periods are more than 35 days apart, have stopped, or are very painful.',
    ['infert', 'nhsFertCause'],
    'fertility',
  ),
  Lesson(
    'fert-him',
    'Why it happens: his side',
    'fertility',
    2,
    [
      (
        'Few sperm, or slow ones',
        'The most common reason in men. Often no cause is found. He feels well and sex is normal.',
      ),
      (
        'Something blocks the way',
        'An infection, an injury, surgery, or being born without the tube.',
      ),
      (
        'The testicles',
        'One that did not come down in childhood, mumps after puberty, swollen veins (varicocele), or cancer treatment.',
      ),
      (
        'Gym steroids and testosterone',
        'These can switch off sperm making. Tell the doctor, even if nobody at home knows.',
      ),
    ],
    'He should see a doctor for a lump, pain, or testicles that are very small or missing, or trouble with sex.',
    ['infert', 'nhsFertCause'],
    'fertility',
  ),
  Lesson(
    'fert-first-visit',
    'The first visit, together',
    'fertility',
    2,
    [
      (
        'Go as a couple',
        'Both of you are asked questions and both are examined. Neither is to blame.',
      ),
      (
        'What you will be asked',
        'How long you have tried, how often you have sex, your periods, past pregnancies, illnesses, operations and medicines.',
      ),
      (
        'What to take',
        'The dates of your last few periods, old reports, and a list of every medicine, including herbal ones.',
      ),
      (
        'Time alone',
        'Each of you may ask to speak to the doctor without family in the room.',
      ),
    ],
    'Do not wait a year if you are over 35, or either of you has a known problem.',
    ['nhsFertTest', 'whoFert'],
    'fertility',
  ),
  Lesson(
    'fert-tests-her',
    'Tests for her',
    'fertility',
    3,
    [
      (
        'Is an egg released?',
        'A blood test (progesterone) about 7 days before your next period. Regular periods are already a good sign.',
      ),
      (
        'Hormones',
        'Thyroid, and sometimes prolactin and others, if periods are not regular.',
      ),
      (
        'A scan',
        'Looks at the womb and ovaries. It is usually done through the vagina, and does not hurt much.',
      ),
      (
        'The tubes',
        'Checked once the simple tests, and his semen test, are back.',
      ),
      (
        'Before a pregnancy',
        'Rubella protection, blood count, sugar, and infections that can be treated first.',
      ),
    ],
    'Ask what each test will change. A test that changes nothing can wait.',
    ['nhsFertTest', 'whoFert'],
    'fertility',
  ),
  Lesson(
    'fert-semen',
    'The semen test',
    'fertility',
    2,
    [
      (
        'Do it early',
        'It is simple and cheap, and it can save her many tests.',
      ),
      (
        'How',
        'After 2 to 7 days without ejaculating. The whole sample goes in the jar the lab gives, and reaches them within the hour.',
      ),
      (
        'A low result is not final',
        'A fever, or a lost drop, can lower it. WHO suggests repeating it after at least 11 weeks.',
      ),
      ('A normal result', 'It does not need repeating.'),
    ],
    'See a doctor for any result marked low, and at once if no sperm were seen.',
    ['whoSemen', 'whoFert'],
    'fertility',
  ),
  Lesson(
    'fert-tubes',
    'Checking the tubes',
    'fertility',
    2,
    [
      (
        'The test',
        'A thin tube passes dye or fluid into the womb. An X-ray (HSG) or a scan (HyCoSy) shows whether it flows through.',
      ),
      (
        'How it feels',
        'Like period cramps, for a few minutes. Ask about a painkiller beforehand.',
      ),
      (
        'When',
        'After your period ends and before an egg is released, so there is no chance of a pregnancy.',
      ),
      (
        'Looking inside with a camera',
        'A laparoscopy, under anaesthesia, is for when the doctor suspects endometriosis or scars and may treat them too.',
      ),
    ],
    'Go back for fever, strong pain, heavy bleeding or bad-smelling discharge afterwards.',
    ['whoFert', 'nhsFertTest'],
    'fertility',
  ),
  Lesson(
    'fert-reserve',
    'The egg count test (AMH)',
    'fertility',
    2,
    [
      (
        'What it tells',
        'Roughly how many eggs may grow if you have IVF injections.',
      ),
      (
        'What it does not tell',
        'Whether you can become pregnant naturally. Many women with a low number do.',
      ),
      (
        'Age matters more',
        'WHO says age is the best guide, and the test may add little.',
      ),
    ],
    'Take your time. Do not let one low number hurry you into treatment without a second opinion.',
    ['whoFert'],
    'fertility',
  ),
  Lesson(
    'fert-change',
    'What both of you can change now',
    'fertility',
    2,
    [
      (
        'Tobacco, in every form',
        'Smoking and chewing harm both eggs and sperm. Stopping helps both of you.',
      ),
      (
        'Weight',
        'Much above or below a healthy weight can stop eggs from being released. A small change often brings periods back.',
      ),
      ('Alcohol', 'Best avoided by her, and little or none for him.'),
      (
        'Folic acid',
        '400 micrograms a day for her, from before you try. Some women need more: ask.',
      ),
      (
        'Sex every 2 or 3 days',
        'All month long. There is no need to hit one exact day. Some lubricants slow sperm down, so ask before using one.',
      ),
    ],
    'New sperm take about three months to form, so give changes that long to show.',
    ['whoFert', 'nhsFert', 'nin', 'asrmTry'],
    'nutrition',
  ),
  Lesson(
    'fert-tablets',
    'Tablets that help an egg release',
    'fertility',
    2,
    [
      (
        'Who they are for',
        'Women whose ovaries do not release an egg on their own, often with PCOS.',
      ),
      (
        'Which',
        'Letrozole is usually the first choice. Clomiphene is another. They are taken for a few days, early in the cycle.',
      ),
      (
        'Scans in between',
        'These show how many eggs are growing, because twins become more likely.',
      ),
      (
        'If all is normal already',
        'Tablets alone do not help when eggs are being released.',
      ),
    ],
    'Never take these from a chemist without a doctor’s scan and plan.',
    ['whoFert', 'nhsFertTreat'],
    'fertility',
  ),
  Lesson(
    'fert-iui',
    'IUI: placing sperm in the womb',
    'fertility',
    2,
    [
      (
        'What happens',
        'His sample is washed, and the strongest sperm go into your womb through a thin tube. It takes minutes, without anaesthesia.',
      ),
      (
        'Who it suits',
        'Couples with open tubes and enough moving sperm, often when no cause is found.',
      ),
      (
        'With tablets',
        'It works better with tablets that help an egg release. Most couples try three to six times.',
      ),
    ],
    'Ask when you would stop and try something else. Agree it before you begin.',
    ['whoFert', 'nhsFertTreat'],
    'fertility',
  ),
  Lesson(
    'fert-ivf',
    'IVF, step by step',
    'fertility',
    3,
    [
      (
        '1. Injections',
        'Daily for about two weeks, so that several eggs grow. Scans and blood tests watch them.',
      ),
      (
        '2. Collecting the eggs',
        'A needle through the vagina, about 20 minutes, with medicine that makes you sleepy.',
      ),
      (
        '3. In the laboratory',
        'Eggs and sperm are put together. Not every egg grows, and that is normal.',
      ),
      (
        '4. Back to the womb',
        'After 3 to 5 days, one embryo is placed through a thin tube. Others can be frozen.',
      ),
      (
        '5. The wait',
        'A pregnancy test about two weeks later, on the day the clinic gives.',
      ),
    ],
    'One round takes 3 to 6 weeks. Many couples need more than one, so plan for that from the start.',
    ['nhsIvf', 'nhsFertTreat'],
    'fertility',
  ),
  Lesson(
    'fert-icsi',
    'ICSI: one sperm into one egg',
    'fertility',
    2,
    [
      (
        'What it is',
        'Part of IVF. In the laboratory, one sperm is injected into each egg.',
      ),
      (
        'When it helps',
        'Very few or weak sperm, sperm taken from the testicle, or eggs that did not fertilise before.',
      ),
      (
        'When it does not',
        'If his sperm are normal it adds cost without more babies. WHO advises IVF alone in unexplained cases.',
      ),
    ],
    'Ask why it is advised for you, and what it costs on top.',
    ['hfeaIcsi', 'whoFert'],
    'fertility',
  ),
  Lesson(
    'fert-unexplained',
    'When every test is normal',
    'fertility',
    2,
    [
      (
        'It is common',
        'The tests did not find a reason. That does not mean there is no reason, or no treatment.',
      ),
      (
        'Waiting can be a plan',
        'Of couples who do not conceive in the first year, about half do in the second. Your age decides how long to wait.',
      ),
      ('Then', 'IUI with tablets comes first, and IVF after that.'),
    ],
    'Make a plan with dates: when to come back, and what comes next.',
    ['whoFert', 'nhsFertTest'],
    'fertility',
  ),
  Lesson(
    'fert-warning',
    'Warning signs during treatment',
    'fertility',
    2,
    [
      (
        'Ovaries that react too strongly',
        'Mild bloating is common after injections. It can become serious (OHSS), most often with PCOS or many eggs.',
      ),
      (
        'After the eggs are collected',
        'Spotting and cramps are usual. Fever or heavy bleeding is not.',
      ),
      (
        'A positive test with pain',
        'A pregnancy can settle outside the womb, even after IVF.',
      ),
      (
        'Keep the number',
        'Ask for the clinic’s number for nights and Sundays, and save it.',
      ),
    ],
    'Go to hospital now for a fast swelling belly, vomiting, very little dark urine, breathlessness, chest pain, a swollen painful leg, sudden one-sided pain, or pain with a positive test.',
    ['ohss', 'hfeaRisk'],
    'obgyn',
  ),
  Lesson(
    'fert-law',
    'Your rights at a fertility clinic',
    'fertility',
    2,
    [
      (
        'A registered clinic',
        'By law every fertility clinic and bank in India must be registered. Ask to see the certificate.',
      ),
      (
        'You must be told',
        'The chances, the risks, the other choices and the cost, before you sign. Nothing may be done without your written consent.',
      ),
      (
        'Ages',
        'These treatments may be given to women above 21 and below 50, and men above 21 and below 55.',
      ),
      (
        'Never boy or girl',
        'Choosing the sex, or telling you it, is a crime. Leave a clinic that offers it.',
      ),
      (
        'Complaints',
        'Every clinic must have a grievance cell. Ask how to reach it.',
      ),
    ],
    'Take the papers home and read them. Do not sign on the day of the procedure.',
    ['artAct'],
    'fertility',
  ),
  Lesson(
    'fert-cost',
    'What it may cost',
    'fertility',
    2,
    [
      (
        'One round of IVF',
        'In an ICMR study, couples paid about ₹1.1 lakh on average in government hospitals and ₹2.4 lakh in private ones.',
      ),
      (
        'What is often left out',
        'Injections, scans, freezing, yearly storage, travel and days off work.',
      ),
      (
        'Ask for it in writing',
        'The price of one full round, and what you pay if it is stopped midway.',
      ),
      (
        'Insurance',
        'Very few policies cover it. Check yours, and your employer’s, before you start.',
      ),
    ],
    'Decide together how much you can spend, and how many rounds, before the first one.',
    ['ivfCost'],
    'fertility',
  ),
  Lesson(
    'fert-extras',
    'Extras a clinic may offer',
    'fertility',
    2,
    [
      (
        'What they are',
        'Added tests, glue, scratches, drips or special pictures of the embryo, sold on top of IVF.',
      ),
      (
        'Do they work?',
        'For most, there is no good proof of more babies. Ordinary IVF works without them.',
      ),
      (
        'Three questions',
        'What is the proof? What can go wrong? What does it cost?',
      ),
    ],
    'The same money may do more good as another ordinary round.',
    ['hfeaExtras'],
    'fertility',
  ),
  Lesson(
    'fert-feelings',
    'Looking after the two of you',
    'fertility',
    2,
    [
      (
        'It is a real loss',
        'Each period can feel like grief. That is not weakness.',
      ),
      (
        'Family questions',
        'Agree on one short answer, such as “We are seeing a doctor.” You owe nobody more.',
      ),
      (
        'Stay a couple',
        'Keep some days with no talk of tests. Sex need not always be about a baby.',
      ),
      ('You may stop', 'A break, or an end, is a choice and not a failure.'),
    ],
    'Talk to someone if you cry most days, cannot sleep, or anyone at home blames or hurts you. Tele-MANAS is free on 14416, day and night.',
    ['nhsFertTest', 'infert'],
    'counsellor',
  ),
  Lesson(
    'fert-donor',
    'Donor eggs and donor sperm',
    'fertility',
    2,
    [
      (
        'When',
        'If there are no healthy eggs or sperm, or to avoid passing on a serious illness.',
      ),
      (
        'From a registered bank only',
        'Donors are tested for infections. Eggs come from women of 23 to 35, sperm from men of 21 to 55.',
      ),
      (
        'The child is yours',
        'The law treats the baby as your own child. The donor has no claim.',
      ),
      ('Talk first', 'See a counsellor together, and take the time you need.'),
    ],
    'Refuse any donor arranged outside a registered bank.',
    ['artAct', 'nhsFertTreat'],
    'fertility',
  ),
  Lesson(
    'fert-freeze',
    'Saving eggs or sperm for later',
    'fertility',
    2,
    [
      (
        'Before cancer treatment',
        'Some treatments harm eggs and sperm. Ask before the first dose, as saving them can be quick.',
      ),
      (
        'To have a baby later',
        'It works better at a younger age. It is a chance, not a promise.',
      ),
      (
        'How',
        'Sperm need one sample. Eggs need about two weeks of injections and a small procedure.',
      ),
    ],
    'Tell your cancer doctor on day one that you may want children.',
    ['hfeaFreeze', 'nhsFertTest'],
    'fertility',
  ),
  Lesson(
    'fert-second',
    'When the second baby is slow',
    'fertility',
    2,
    [
      (
        'It is common',
        'Having had one baby does not mean the next will come easily. Things change with age, weight and health.',
      ),
      (
        'What may be new',
        'An infection or surgery after the last birth, irregular periods, or a change in his health.',
      ),
      (
        'The same rule',
        'See a doctor after a year of trying, or after 6 months if you are over 35. Both of you are tested again.',
      ),
    ],
    'Go sooner if your periods changed after the last birth, or that birth had an infection or an operation.',
    ['infert', 'nhsFert'],
    'fertility',
  ),
  Lesson(
    'fert-adopt',
    'Adopting a child',
    'fertility',
    2,
    [
      (
        'A family in its own right',
        'It is another way to become parents, whenever you are ready.',
      ),
      (
        'One lawful way',
        'You register on the government’s adoption website (CARA). A social worker visits, and then you wait for a match.',
      ),
      (
        'Never directly',
        'Do not take a baby from a hospital, an agent or a message on social media. It is a crime, and the child can be taken back.',
      ),
    ],
    'Start at cara.wcd.gov.in, or ask your District Child Protection Unit.',
    ['cara', 'iap099'],
    'counsellor',
  ),
];

const fertilityMyths = <Myth>[
  Myth(
    'm-fert-relax',
    'fertility',
    'Just relax and it will happen.',
    false,
    'Severe stress can upset periods, but blocked tubes or low sperm need treatment, not a holiday. Feeling worried is normal, and not your fault.',
    ['nhsFert'],
    lesson: 'fert-feelings',
  ),
  Myth(
    'm-fert-strong',
    'fertility',
    'If he is healthy and sex is normal, his sperm must be fine.',
    false,
    'Most men with low sperm feel perfectly well. Only a semen test can tell.',
    ['nhsFertCause'],
    lesson: 'fert-him',
  ),
  Myth(
    'm-fert-had-one',
    'fertility',
    'If you already have a child, you cannot have a fertility problem.',
    false,
    'It is common the second time too, and both of you should be tested.',
    ['infert'],
    lesson: 'fert-second',
  ),
  Myth(
    'm-fert-age-him',
    'fertility',
    'Only the woman’s age matters.',
    false,
    'Hers matters more. But a man’s fertility also falls with age, more slowly.',
    ['asrmTry'],
    lesson: 'fert-him',
  ),
  Myth(
    'm-fert-daily',
    'fertility',
    'Sex every 2 or 3 days is enough.',
    true,
    'Sperm live for several days, so some are always waiting. You need not count days.',
    ['nhsFert'],
    lesson: 'fert-change',
  ),
  Myth(
    'm-fert-legs',
    'fertility',
    'You must lie with your legs up after sex.',
    false,
    'Sperm are on their way within minutes. What runs out does not matter.',
    ['asrmTry'],
    lesson: 'infertility',
  ),
  Myth(
    'm-fert-pcos',
    'fertility',
    'With PCOS you cannot have a baby.',
    false,
    'Most women with PCOS do. Many need only a weight change or a few days of tablets.',
    ['whoPcos', 'whoFert'],
    lesson: 'fert-tablets',
  ),
  Myth(
    'm-fert-pill',
    'fertility',
    'Contraceptive pills cause infertility.',
    false,
    'Fertility returns when you stop them. After the injection it can take some months longer.',
    ['nhsFertTest'],
    lesson: 'fert-her',
  ),
  Myth(
    'm-fert-ivf-sure',
    'fertility',
    'IVF always works.',
    false,
    'It helps many couples, but not every time. Age is the biggest reason. Ask for the chance at your age.',
    ['nhsIvf'],
    lesson: 'fert-ivf',
  ),
  Myth(
    'm-fert-ivf-weak',
    'fertility',
    'Children born after IVF are weak.',
    false,
    'Most are healthy and grow like any others. The main risk comes from twins or triplets, so one embryo at a time is safer.',
    ['hfeaRisk'],
    lesson: 'fert-ivf',
  ),
  Myth(
    'm-fert-two',
    'fertility',
    'Putting in two or three embryos is better.',
    false,
    'It mainly makes twins more likely, and twins are riskier for you and for them.',
    ['hfeaRisk', 'nhsIvf'],
    lesson: 'fert-ivf',
  ),
  Myth(
    'm-fert-amh',
    'fertility',
    'A low AMH means you can never be pregnant.',
    false,
    'It only hints at how many eggs IVF may give. It does not measure your chance of a natural pregnancy.',
    ['whoFert'],
    lesson: 'fert-reserve',
  ),
  Myth(
    'm-fert-steroid',
    'fertility',
    'Gym steroids can stop a man making sperm.',
    true,
    'So can testosterone injections. It often recovers after stopping, but can take many months.',
    ['infert'],
    lesson: 'fert-him',
  ),
  Myth(
    'm-fert-tobacco',
    'fertility',
    'Tobacco makes it harder to have a baby, for men and for women.',
    true,
    'It harms eggs and sperm. Stopping is one of the best things both of you can do.',
    ['whoFert', 'infert'],
    lesson: 'fert-change',
  ),
  Myth(
    'm-fert-bed',
    'fertility',
    'After an embryo is placed, you must stay in bed.',
    false,
    'It cannot fall out. Studies found that lying down does not help. Get up and go on with your day.',
    ['asrmBed'],
    lesson: 'fert-ivf',
  ),
];

/// The tests, in the order they are usually done, and who each is for.
class FertilityTest {
  const FertilityTest(this.id, this.name, this.why, this.when, this.lesson);
  final String id, name, why, when, lesson;
}

const testsForHim = [
  FertilityTest(
    'semen',
    'Semen test',
    'Counts the sperm and how well they move',
    'After 2 to 7 days without ejaculating',
    'fert-semen',
  ),
];
const testsForHer = [
  FertilityTest(
    'egg',
    'Is an egg released?',
    'A blood test for progesterone',
    'About 7 days before your next period',
    'fert-tests-her',
  ),
  FertilityTest(
    'thyroid',
    'Thyroid',
    'Too much or too little can stop eggs',
    'Any day',
    'fert-tests-her',
  ),
  FertilityTest(
    'scan',
    'Scan of the womb and ovaries',
    'Finds fibroids, cysts and PCOS',
    'Best in the first days after a period',
    'fert-tests-her',
  ),
  FertilityTest(
    'rubella',
    'Rubella and blood count',
    'To be ready for a pregnancy',
    'Any day',
    'fert-tests-her',
  ),
  FertilityTest(
    'tubes',
    'Are the tubes open?',
    'Dye or fluid, with an X-ray or a scan',
    'After a period, before an egg is released',
    'fert-tubes',
  ),
];

/// What an ordinary semen report says, and the lowest value usually seen in
/// men who became fathers within a year (WHO, 2021).
const semenLimits = <(String, String, String, double, double)>[
  ('volume', 'Volume', 'mL', 1.4, 20),
  ('count', 'Sperm in each mL', 'million', 16, 1000),
  ('motile', 'Moving (total)', '%', 42, 100),
  ('forward', 'Moving forward', '%', 30, 100),
  ('shape', 'Normal shape', '%', 4, 100),
];

/// The names of the values below the usual, out of those filled in.
List<String> semenLow(Map<String, double> x) => [
  for (final (id, name, _, low, _) in semenLimits)
    if (x[id] case final v? when v < low) name,
];

enum FertilityTurn { now, soon, wait }

/// When to see a doctor. After a year of trying, after six months from the age
/// of 35, and straight away with a known reason.
FertilityTurn fertilityTurn({
  required int months,
  int? age,
  bool reason = false,
}) {
  if (reason || (age != null && age >= 40)) return FertilityTurn.now;
  final wait = age != null && age >= 35 ? 6 : 12;
  if (months >= wait) return FertilityTurn.now;
  return months >= wait - 2 ? FertilityTurn.soon : FertilityTurn.wait;
}

const fertilityReasons = [
  'Periods more than 35 days apart, or none',
  'Very painful periods, or endometriosis',
  'An infection or surgery in the belly or womb',
  'Two or more miscarriages',
  'Cancer treatment, for either of you',
  'He had testicle surgery, injury or mumps',
  'He takes, or took, gym steroids',
  'Sex is painful or difficult',
];

const clinicQuestions = [
  'What do you think the reason is, and how sure are you?',
  'What happens if we wait six months?',
  'At my age, out of 100 couples like us, how many take a baby home?',
  'How many embryos will you place, and why?',
  'What will one full round cost, with medicines and freezing?',
  'Which extras are you suggesting, and what is the proof?',
  'Whom do we call at night or on a Sunday?',
  'May we see your registration certificate?',
];
