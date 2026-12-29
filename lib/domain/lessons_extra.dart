import 'lessons.dart';

/// The newest lessons, and where each one comes from.
const extraRefs = <String, Ref>{
  'missed': Ref(
    'NHS, United Kingdom',
    'Missed or late periods',
    '',
    'https://www.nhs.uk/symptoms/missed-or-late-periods/',
  ),
  'ptest': Ref(
    'NHS, United Kingdom',
    'Doing a pregnancy test',
    '',
    'https://www.nhs.uk/pregnancy/trying-for-a-baby/doing-a-pregnancy-test/',
  ),
  'ectopic': Ref(
    'NHS, United Kingdom',
    'Ectopic pregnancy',
    '',
    'https://www.nhs.uk/conditions/ectopic-pregnancy/',
  ),
  'spottingRef': Ref(
    'NHS, United Kingdom',
    'Bleeding between periods or after sex',
    '',
    'https://www.nhs.uk/symptoms/vaginal-bleeding-between-periods-or-after-sex/',
  ),
  'bv': Ref(
    'NHS, United Kingdom',
    'Bacterial vaginosis',
    '',
    'https://www.nhs.uk/conditions/bacterial-vaginosis/',
  ),
  'pid': Ref(
    'NHS, United Kingdom',
    'Pelvic inflammatory disease',
    '',
    'https://www.nhs.uk/conditions/pelvic-inflammatory-disease-pid/',
  ),
  'vaginismus': Ref(
    'NHS, United Kingdom',
    'Vaginismus',
    '',
    'https://www.nhs.uk/conditions/vaginismus/',
  ),
  'cyst': Ref(
    'NHS, United Kingdom',
    'Ovarian cyst',
    '',
    'https://www.nhs.uk/conditions/ovarian-cyst/',
  ),
  'prolapseRef': Ref(
    'NHS, United Kingdom',
    'Pelvic organ prolapse',
    '',
    'https://www.nhs.uk/conditions/pelvic-organ-prolapse/',
  ),
  'uthy': Ref(
    'NHS, United Kingdom',
    'Underactive thyroid',
    '',
    'https://www.nhs.uk/conditions/underactive-thyroid-hypothyroidism/',
  ),
  'hirsut': Ref(
    'NHS, United Kingdom',
    'Excessive hair growth',
    '',
    'https://www.nhs.uk/symptoms/hirsutism/',
  ),
  'osteo': Ref(
    'NHS, United Kingdom',
    'Osteoporosis',
    '',
    'https://www.nhs.uk/conditions/osteoporosis/',
  ),
  'iudRef': Ref(
    'NHS, United Kingdom',
    'Copper coil',
    '',
    'https://www.nhs.uk/contraception/methods-of-contraception/iud-coil/what-is-it/',
  ),
  'vasectomyRef': Ref(
    'NHS, United Kingdom',
    'Vasectomy',
    '',
    'https://www.nhs.uk/contraception/methods-of-contraception/vasectomy-male-sterilisation/what-is-it/',
  ),
  'femster': Ref(
    'NHS, United Kingdom',
    'Female sterilisation',
    '',
    'https://www.nhs.uk/contraception/methods-of-contraception/female-sterilisation/what-is-it/',
  ),
  'mtp': Ref(
    'Ministry of Health',
    'Medical Termination of Pregnancy (Amendment)',
    '2021',
    'https://pib.gov.in/PressReleasePage.aspx?PRID=1705381',
  ),
  'whoAbortion': Ref(
    'WHO',
    'Abortion',
    '',
    'https://www.who.int/news-room/fact-sheets/detail/abortion',
  ),
  'thal': Ref(
    'Indian Academy of Pediatrics',
    'Thalassaemia, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-067-Thallasemia-IAP-parental-Guidelines.pdf',
  ),
  'genetic': Ref(
    'Indian Academy of Pediatrics',
    'Preventing genetic conditions, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-095-Preventing-Genetic-defects-IAP-Parental-Guidelines-28112021.pdf',
  ),
  'violence': Ref(
    'WHO',
    'Violence against women',
    '',
    'https://www.who.int/news-room/fact-sheets/detail/violence-against-women',
  ),
  'osc': Ref(
    'Ministry of Women and Child Development',
    'Women’s helpline 181 and One Stop Centres',
    '2026',
    'https://pib.gov.in/PressReleasePage.aspx?PRID=2245904',
  ),
  'signsRef': Ref(
    'NHS, United Kingdom',
    'Signs that you may be pregnant',
    '',
    'https://www.nhs.uk/pregnancy/trying-for-a-baby/signs-and-symptoms-that-might-mean-youre-pregnant/',
  ),
  'bleedpreg': Ref(
    'NHS, United Kingdom',
    'Vaginal bleeding in pregnancy',
    '',
    'https://www.nhs.uk/pregnancy/related-conditions/common-symptoms/vaginal-bleeding/',
  ),
  'mhpreg': Ref(
    'NHS, United Kingdom',
    'Mental health in pregnancy',
    '',
    'https://www.nhs.uk/pregnancy/keeping-well/mental-health/',
  ),
  'asthmaPreg': Ref(
    'NHS, United Kingdom',
    'Asthma and pregnancy',
    '',
    'https://www.nhs.uk/pregnancy/existing-health-conditions/asthma/',
  ),
  'epilepsyPreg': Ref(
    'NHS, United Kingdom',
    'Epilepsy and pregnancy',
    '',
    'https://www.nhs.uk/pregnancy/existing-health-conditions/epilepsy/',
  ),
  'hepbRef': Ref(
    'NHS, United Kingdom',
    'Hepatitis B',
    '',
    'https://www.nhs.uk/conditions/hepatitis-b/',
  ),
  'small': Ref(
    'RCOG, United Kingdom',
    'Having a small baby',
    '',
    'https://www.rcog.org.uk/for-the-public/browse-our-patient-information/having-a-small-baby/',
  ),
  'premature': Ref(
    'NHS, United Kingdom',
    'Premature labour and birth',
    '',
    'https://www.nhs.uk/pregnancy/labour-and-birth/signs-of-labour/premature-labour-and-birth/',
  ),
  'csec': Ref(
    'NHS, United Kingdom',
    'Caesarean section',
    '',
    'https://www.nhs.uk/conditions/caesarean-section/',
  ),
  'vbacRef': Ref(
    'RCOG, United Kingdom',
    'Birth after a caesarean',
    '',
    'https://www.rcog.org.uk/for-the-public/browse-our-patient-information/birth-after-previous-caesarean/',
  ),
  'stages': Ref(
    'NHS, United Kingdom',
    'The stages of labour',
    '',
    'https://www.nhs.uk/pregnancy/labour-and-birth/what-happens/the-stages-of-labour-and-birth/',
  ),
  'assistedRef': Ref(
    'NHS, United Kingdom',
    'Forceps or vacuum delivery',
    '',
    'https://www.nhs.uk/pregnancy/labour-and-birth/what-happens/forceps-or-vacuum-delivery/',
  ),
  'perineal': Ref(
    'RCOG, United Kingdom',
    'Lowering the chance of a tear',
    '',
    'https://www.rcog.org.uk/for-the-public/perineal-tears-and-episiotomies-in-childbirth/reducing-your-risk-of-perineal-tears/',
  ),
  'labour': Ref(
    'Ministry of Labour',
    'Women and the Code on Social Security',
    '2025',
    'https://static.pib.gov.in/WriteReadData/specificdocs/documents/2025/nov/doc20251127708501.pdf',
  ),
  'sixweek': Ref(
    'NHS, United Kingdom',
    'Your 6-week check',
    '',
    'https://www.nhs.uk/baby/support-and-services/your-6-week-postnatal-check/',
  ),
  'hairloss': Ref(
    'American Academy of Dermatology',
    'Hair loss in new mothers',
    '',
    'https://www.aad.org/public/diseases/hair-loss/insider/new-moms',
  ),
  'postbody': Ref(
    'NHS, United Kingdom',
    'Your body after pregnancy',
    '',
    'https://www.nhs.uk/baby/support-and-services/your-post-pregnancy-body/',
  ),
  'fitbaby': Ref(
    'NHS, United Kingdom',
    'Keeping fit with a baby',
    '',
    'https://www.nhs.uk/baby/support-and-services/keeping-fit-and-healthy-with-a-baby/',
  ),
  'tiredbaby': Ref(
    'NHS, United Kingdom',
    'Sleep and tiredness after a baby',
    '',
    'https://www.nhs.uk/baby/support-and-services/sleep-and-tiredness-after-having-a-baby/',
  ),
  'pnd': Ref(
    'NHS, United Kingdom',
    'Postnatal depression',
    '',
    'https://www.nhs.uk/mental-health/conditions/post-natal-depression/overview/',
  ),
  'stopbf': Ref(
    'NHS, United Kingdom',
    'How to stop breastfeeding',
    '',
    'https://www.nhs.uk/baby/breastfeeding-and-bottle-feeding/breastfeeding/how-to-stop/',
  ),
  'arrivalRef': Ref(
    'Indian Academy of Pediatrics',
    'Preparing for a newborn, for parents',
    '2021',
    'https://iapindia.org/pdf/1409-Ch-049-How-Do-I-Prepare-for-Arrival-of-My-Newborn-Baby.pdf',
  ),
  'jaundiceBaby': Ref(
    'NHS, United Kingdom',
    'Jaundice in babies',
    '',
    'https://www.nhs.uk/conditions/jaundice-in-babies/',
  ),
  'ddh': Ref(
    'NHS, United Kingdom',
    'Loose hips in babies',
    '',
    'https://www.nhs.uk/conditions/developmental-dysplasia-of-the-hip/',
  ),
  'hipswad': Ref(
    'International Hip Dysplasia Institute',
    'Hip-healthy wrapping',
    '',
    'https://hipdysplasia.org/hip-healthy-swaddling/',
  ),
  'foreskin': Ref(
    'NHS, United Kingdom',
    'Tight foreskin',
    '',
    'https://www.nhs.uk/conditions/phimosis/',
  ),
  'testicle': Ref(
    'NHS, United Kingdom',
    'Undescended testicles',
    '',
    'https://www.nhs.uk/conditions/undescended-testicles/',
  ),
  'babysleep': Ref(
    'NHS, United Kingdom',
    'Helping your baby to sleep',
    '',
    'https://www.nhs.uk/baby/caring-for-a-newborn/helping-your-baby-to-sleep/',
  ),
  'colds': Ref(
    'NHS, United Kingdom',
    'Colds and coughs in children',
    '',
    'https://www.nhs.uk/baby/health/colds-coughs-and-ear-infections-in-children/',
  ),
  'chd': Ref(
    'Indian Academy of Pediatrics',
    'Heart problems from birth, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-055CHDIAPParentalGuidelines.pdf',
  ),
  'aapCpr': Ref(
    'American Academy of Pediatrics',
    'New resuscitation guidelines for babies and children',
    '2025',
    'https://www.healthychildren.org/English/news/Pages/AHA-and-AAP-release-update-CPR-guidelines-to-help-save-young-lives.aspx',
  ),
  'cpr': Ref(
    'NHS, United Kingdom',
    'How to resuscitate a child',
    '',
    'https://www.nhs.uk/baby/first-aid-and-safety/first-aid/how-to-resuscitate-a-child/',
  ),
  'snakeStg': Ref(
    'Ministry of Health',
    'Treatment guidelines for snake bite',
    '',
    'https://ncdc.mohfw.gov.in/uploads/pdf/Standard-Treatment-Guidelines-for-Management-of-Snake-Bite.pdf',
  ),
  'whoSnake': Ref(
    'WHO',
    'Snakebite',
    '',
    'https://www.who.int/news-room/fact-sheets/detail/snakebite-envenoming',
  ),
  'cutsRef': Ref(
    'NHS, United Kingdom',
    'Cuts and grazes',
    '',
    'https://www.nhs.uk/conditions/cuts-and-grazes/',
  ),
  'broken': Ref(
    'NHS, United Kingdom',
    'Broken arm or wrist',
    '',
    'https://www.nhs.uk/conditions/broken-arm-or-wrist/',
  ),
  'allergyRef': Ref(
    'NHS, United Kingdom',
    'Food allergy',
    '',
    'https://www.nhs.uk/conditions/food-allergy/',
  ),
  'anaph': Ref(
    'NHS, United Kingdom',
    'Severe allergic reaction',
    '',
    'https://www.nhs.uk/conditions/anaphylaxis/',
  ),
  'bronchio': Ref(
    'NHS, United Kingdom',
    'Bronchiolitis',
    '',
    'https://www.nhs.uk/conditions/bronchiolitis/',
  ),
  'saans': Ref(
    'Ministry of Health',
    'SAANS, childhood pneumonia',
    '',
    'https://nhm.hp.gov.in/storage/app/media/Saans%20leaflet_complete.pdf',
  ),
  'whoPneumonia': Ref(
    'WHO',
    'Pneumonia in children',
    '',
    'https://www.who.int/news-room/fact-sheets/detail/pneumonia',
  ),
  'croupRef': Ref(
    'NHS, United Kingdom',
    'Croup',
    '',
    'https://www.nhs.uk/conditions/croup/',
  ),
  'sorethroat': Ref(
    'NHS, United Kingdom',
    'Sore throat',
    '',
    'https://www.nhs.uk/symptoms/sore-throat/',
  ),
  'rash': Ref(
    'Indian Academy of Pediatrics',
    'Fever with a rash, for parents',
    '2021',
    'https://iapindia.org/pdf/0409-Ch-031-IAP-Parental-Guideline-Fever-with-Rash.pdf',
  ),
  'dandv': Ref(
    'NHS, United Kingdom',
    'Diarrhoea and vomiting',
    '',
    'https://www.nhs.uk/symptoms/diarrhoea-and-vomiting/',
  ),
  'rap': Ref(
    'Indian Academy of Pediatrics',
    'Tummy pain that returns, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-065-RAP-IAP-Parental-Guidelines.pdf',
  ),
  'stomach': Ref(
    'NHS, United Kingdom',
    'Stomach ache',
    '',
    'https://www.nhs.uk/symptoms/stomach-ache/',
  ),
  'measles': Ref(
    'WHO',
    'Measles',
    '',
    'https://www.who.int/news-room/fact-sheets/detail/measles',
  ),
  'typh': Ref(
    'Indian Academy of Pediatrics',
    'Typhoid, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-032-Typhoid-IAP-Parental-Guideline-13122021.pdf',
  ),
  'hep': Ref(
    'Indian Academy of Pediatrics',
    'Viral hepatitis, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-33-IAP-Parental-Guide-on-Viral-Hepatitis.pdf',
  ),
  'tbi': Ref(
    'Indian Academy of Pediatrics',
    'TB in children, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-035-Tuberculosis-in-Children-13122021.pdf',
  ),
  'whoTb': Ref(
    'WHO',
    'Tuberculosis',
    '',
    'https://www.who.int/news-room/fact-sheets/detail/tuberculosis',
  ),
  'conj': Ref(
    'NHS, United Kingdom',
    'Conjunctivitis',
    '',
    'https://www.nhs.uk/conditions/conjunctivitis/',
  ),
  'ringwormRef': Ref(
    'NHS, United Kingdom',
    'Ringworm',
    '',
    'https://www.nhs.uk/conditions/ringworm/',
  ),
  'impetigoRef': Ref(
    'NHS, United Kingdom',
    'Impetigo',
    '',
    'https://www.nhs.uk/conditions/impetigo/',
  ),
  'heatrash': Ref(
    'NHS, United Kingdom',
    'Heat rash',
    '',
    'https://www.nhs.uk/conditions/heat-rash-prickly-heat/',
  ),
  'growing': Ref(
    'NHS, United Kingdom',
    'Growing pains',
    '',
    'https://www.nhs.uk/conditions/growing-pains/',
  ),
  'rhin': Ref(
    'Indian Academy of Pediatrics',
    'Allergic nose, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-082AllergicRhinitsIAPParentalGuideline.pdf',
  ),
  'amr': Ref(
    'WHO',
    'Antimicrobial resistance',
    '',
    'https://www.who.int/news-room/fact-sheets/detail/antimicrobial-resistance',
  ),
  'fcough': Ref(
    'Indian Academy of Pediatrics',
    'Fever with cough, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-080-Fever-and-cough-IAP-Parental-Guidelines-28112021.pdf',
  ),
  'grow': Ref(
    'Indian Academy of Pediatrics',
    'A child who is not growing well, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-058-Not-Growing-Well-IAP-Parental-Guideline.pdf',
  ),
  'supp': Ref(
    'Indian Academy of Pediatrics',
    'Nutritional supplements, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-046-Nut-Supplements-IAP-Parental-Guideline-31102021.pdf',
  ),
  'glueear': Ref(
    'NHS, United Kingdom',
    'Glue ear',
    '',
    'https://www.nhs.uk/conditions/glue-ear/',
  ),
  'stam': Ref(
    'Indian Academy of Pediatrics',
    'Stammering, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-016-Stammering-IAP-parental-Guideline-02122021.pdf',
  ),
  'stammerRef': Ref(
    'NHS, United Kingdom',
    'Stammering',
    '',
    'https://www.nhs.uk/conditions/stammering/',
  ),
  'hyper': Ref(
    'Indian Academy of Pediatrics',
    'The restless child, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-019-IAP-Parental-Guideline-Hyperactive-Child.pdf',
  ),
  'adhd': Ref(
    'NHS, United Kingdom',
    'ADHD in children',
    '',
    'https://www.nhs.uk/conditions/adhd-children-teenagers/',
  ),
  'sld': Ref(
    'Indian Academy of Pediatrics',
    'Learning difficulty, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-020-SLD-IAP-Parental-Guideline-02122021.pdf',
  ),
  'toysRef': Ref(
    'Indian Academy of Pediatrics',
    'Toys, play and sports, for parents',
    '2021',
    'https://iapindia.org/pdf/IAP-Parental-Guidelines-Ch-007-Toys-plays-sports-08042021.pdf',
  ),
  'nut12': Ref(
    'Indian Academy of Pediatrics',
    'Food from 1 to 2 years, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-042-Nutrition-1-2-years-IAP-Parental-Guideline-31102021.pdf',
  ),
  'internetRef': Ref(
    'UNICEF',
    'Keeping your child safe online',
    '',
    'https://www.unicef.org/parenting/child-care/keep-your-child-safe-online',
  ),
  'roads': Ref(
    'WHO',
    'Road traffic injuries',
    '',
    'https://www.who.int/news-room/fact-sheets/detail/road-traffic-injuries',
  ),
  'eatd': Ref(
    'Indian Academy of Pediatrics',
    'Eating disorders, for parents',
    '2021',
    'https://iapindia.org/pdf/IAP-Parental-Guidelines-Eating-Disorders-Anorexia-and-Bulimia.pdf',
  ),
  'eatdis': Ref(
    'NHS, United Kingdom',
    'Eating disorders',
    '',
    'https://www.nhs.uk/mental-health/feelings-symptoms-behaviours/behaviours/eating-disorders/overview/',
  ),
  'cdcHepb': Ref(
    'CDC, United States',
    'Hepatitis B or C and breastfeeding',
    '',
    'https://www.cdc.gov/breastfeeding-special-circumstances/hcp/illnesses-conditions/hepatitis-b-c.html',
  ),
  'whoPreterm': Ref(
    'WHO',
    'Preterm birth',
    '',
    'https://www.who.int/news-room/fact-sheets/detail/preterm-birth',
  ),
  'cyber': Ref(
    'Ministry of Home Affairs',
    'Helpline 1930 and the cyber crime portal',
    '2024',
    'https://www.pib.gov.in/PressReleasePage.aspx?PRID=2085609',
  ),
};

const extraLessons = <Lesson>[
  Lesson(
    'late-period',
    'When a period is late',
    'women',
    [
      (
        'Take a test first',
        'A home test works from the first day of a missed period, at any time of day.',
      ),
      (
        'It is not always pregnancy',
        'Stress, sudden weight change, hard exercise, breastfeeding, thyroid trouble, PCOS and the years before menopause can all delay it.',
      ),
      (
        'Note the date',
        'Cycles shift now and then. A record shows whether it is once, or a pattern.',
      ),
    ],
    'See a doctor if you miss three in a row. Go the same day if a period is late and you have tummy pain, bleeding or faintness.',
    ['missed', 'ptest', 'ectopic'],
    'obgyn',
  ),
  Lesson(
    'spotting',
    'Bleeding between periods or after sex',
    'women',
    [
      (
        'The cause is often small',
        'Birth control, dryness, an infection, fibroids, or a small growth called a polyp.',
      ),
      (
        'Have it checked every time',
        'Once in a while it is an early sign of cancer of the cervix, when it can be treated well.',
      ),
      (
        'Before you go',
        'Write down the dates, how much you bled, and any pills you take. You may ask for a woman doctor.',
      ),
    ],
    'Go the same day if you have also missed a period and have tummy pain.',
    ['spottingRef', 'cervix'],
    'obgyn',
  ),
  Lesson(
    'fishy-smell',
    'Discharge with a fishy smell',
    'women',
    [
      (
        'What it is',
        'The normal balance of germs in the vagina is upset. It is called bacterial vaginosis, and it is not a sign of being dirty.',
      ),
      (
        'How it differs from thrush',
        'Thin, greyish discharge with a strong smell, often after sex. Itching is unusual.',
      ),
      (
        'It is easily treated',
        'With antibiotic tablets or gel. It can come back. Washing inside makes that more likely.',
      ),
    ],
    'See a doctor, and soon if you are pregnant.',
    ['bv', 'discharge'],
    'obgyn',
  ),
  Lesson(
    'pelvic-infection',
    'Low tummy pain from an infection',
    'women',
    [
      (
        'What it is',
        'An infection that has moved up into the womb and tubes, often passed on through sex.',
      ),
      (
        'Signs',
        'Pain low in the tummy, pain deep inside during sex, unusual discharge, or bleeding between periods.',
      ),
      (
        'Treat it early',
        'Antibiotics cure it. Left alone, it can make it hard to have a baby. A partner needs treatment too.',
      ),
    ],
    'See a doctor today for these signs. Go to hospital for strong or sudden pain, heavy bleeding, or if you may be pregnant.',
    ['pid', 'sti'],
    'obgyn',
  ),
  Lesson(
    'painful-sex',
    'When sex hurts',
    'women',
    [
      (
        'It is common, and it has causes',
        'Dryness, thrush, an infection, endometriosis, or healing after a birth.',
      ),
      (
        'Muscles can tighten by themselves',
        'This is called vaginismus. You are not doing it on purpose, and it can be treated.',
      ),
      (
        'What helps',
        'Time, a water-based lubricant, and stopping when it hurts. Gentle exercises and talking therapy work well.',
      ),
    ],
    'See a doctor if it keeps hurting. You may ask for a woman, and take someone with you.',
    ['vaginismus', 'endo'],
    'obgyn',
  ),
  Lesson(
    'ovary-cyst',
    'A cyst on the ovary',
    'women',
    [
      (
        'Very common',
        'A small bag of fluid. Many form as part of the monthly cycle and are found by chance on a scan.',
      ),
      (
        'Most go away',
        'Within a few months, without treatment. Your doctor may repeat the scan.',
      ),
      (
        'Most are not cancer',
        'The chance is a little higher after menopause, so those are checked more closely.',
      ),
    ],
    'Go to hospital for sudden, strong tummy pain, above all with vomiting.',
    ['cyst'],
    'obgyn',
  ),
  Lesson(
    'prolapse',
    'A feeling of something coming down',
    'women',
    [
      (
        'What it is',
        'The womb, bladder or bowel sags into the vagina. It is more common after births and after 50.',
      ),
      (
        'How it feels',
        'Heaviness, a lump, leaking urine, or trouble passing urine or stool.',
      ),
      (
        'There is a lot you can do',
        'Pelvic floor exercises, treating constipation, and not lifting heavy things. A support ring or an operation helps when these are not enough.',
      ),
    ],
    'See a doctor for any lump in or near the vagina. There is no need to live with it quietly.',
    ['prolapseRef', 'incont'],
    'obgyn',
  ),
  Lesson(
    'thyroid',
    'Thyroid trouble',
    'women',
    [
      (
        'What it does',
        'The thyroid is a small gland in the neck. When it is slow, the whole body slows down.',
      ),
      (
        'Signs',
        'Very tired, always cold, gaining weight, dry skin, hair fall, low mood, heavy or uneven periods.',
      ),
      (
        'A blood test tells',
        'Treatment is one tablet a day. Take it regularly, and have the blood test when asked.',
      ),
    ],
    'See a doctor for these signs, for a swelling in the neck, or before you plan a baby. Do not stop the tablet when you become pregnant.',
    ['uthy', 'meds'],
    'obgyn',
  ),
  Lesson(
    'facial-hair',
    'Thick hair on the face or body',
    'women',
    [
      (
        'Why it happens',
        'Hormones. PCOS, now also called PMOS, is the most common cause. Some medicines can do it too.',
      ),
      (
        'Fine hair is normal',
        'Light, soft hair on the face is not a problem and often increases with age.',
      ),
      (
        'It can be treated',
        'Removing hair is safe and does not make it grow thicker. Medicines can help when hormones are the cause.',
      ),
    ],
    'See a doctor if your periods are uneven too. Go soon if thick hair appears suddenly or your voice gets deeper.',
    ['hirsut', 'whoPcos'],
    'obgyn',
  ),
  Lesson(
    'bones',
    'Strong bones',
    'women',
    [
      (
        'Bones thin quietly',
        'Most of all after menopause. The first sign may be a bone that breaks after a small fall.',
      ),
      (
        'Build them now',
        'Milk, curd, ragi, til and greens. Sunlight for vitamin D. Walking, climbing stairs and lifting weights.',
      ),
      (
        'What weakens them',
        'Tobacco, alcohol, being underweight, and long courses of steroid tablets.',
      ),
    ],
    'See a doctor for back pain that stays, getting shorter, or any break from a small fall.',
    ['osteo', 'nin'],
    'obgyn',
  ),
  Lesson(
    'copper-t',
    'Living with a copper-T',
    'women',
    [
      (
        'What to expect',
        'It works at once and lasts 5 or 10 years, depending on the kind. A trained doctor or nurse puts it in within minutes.',
      ),
      (
        'The first months',
        'Periods can be heavier, longer or more painful. This often settles.',
      ),
      (
        'When you want a baby',
        'It is taken out, and you can become pregnant straight away.',
      ),
      (
        'It does not stop infections',
        'Use a condom as well if there is a chance of one.',
      ),
    ],
    'See a doctor for strong tummy pain, fever, a smell, a missed period, or if you or your partner can feel the hard part.',
    ['iudRef', 'asha'],
    'obgyn',
  ),
  Lesson(
    'family-complete',
    'When your family is complete',
    'women',
    [
      (
        'For men: vasectomy',
        'A small procedure of about half an hour, with the area made numb. It does not change strength or sex.',
      ),
      (
        'For women: tying the tubes',
        'An operation on the tubes. Periods and hormones stay the same.',
      ),
      (
        'Think of both as permanent',
        'Undoing them often fails. If you are not sure, a copper-T gives years of protection.',
      ),
      (
        'After a vasectomy',
        'Use other protection until a test shows no sperm is left.',
      ),
    ],
    'Talk to a doctor together. Go back for fever, swelling, or pain that grows.',
    ['vasectomyRef', 'femster', 'asha'],
    'obgyn',
  ),
  Lesson(
    'abortion',
    'Ending a pregnancy safely',
    'women',
    [
      (
        'It is legal in India',
        'Up to 20 weeks with one doctor’s opinion. From 20 to 24 weeks, for some groups such as survivors of rape and minors, with two.',
      ),
      (
        'Your name is protected',
        'The law does not allow your details to be shared. A failed method of birth control is an accepted reason.',
      ),
      (
        'Go to a registered hospital',
        'It is very safe when a trained person does it. Pills bought without a check can be dangerous, above all if the pregnancy is in a tube.',
      ),
      ('Earlier is simpler', 'If you are thinking about it, ask this week.'),
    ],
    'Go to hospital now if a pad is soaked every hour, or for fever, a bad smell, fainting or strong pain.',
    ['mtp', 'whoAbortion'],
    'obgyn',
  ),
  Lesson(
    'thalassaemia',
    'One blood test before you plan a baby',
    'women',
    [
      (
        'What thalassaemia is',
        'The body cannot make healthy blood. A child with the serious form needs blood for life.',
      ),
      (
        'Carriers feel well',
        'You can carry the gene and never know. A blood test tells you.',
      ),
      (
        'Why both of you',
        'One carrier is not a problem. When both are, each pregnancy has a 1 in 4 chance of the serious form.',
      ),
    ],
    'Ask for the test before or early in pregnancy, and see a specialist if both of you carry it, or if it runs in the family.',
    ['thal', 'genetic'],
    'lab',
  ),
  Lesson(
    'safe-home',
    'If someone at home hurts you',
    'women',
    [
      (
        'It is not your fault',
        'Nearly 1 in 3 women in the world has lived through this. Hitting, forcing sex, threats and control all count.',
      ),
      (
        'One number, day and night',
        'Call 181, the women’s helpline. In danger, call 112.',
      ),
      (
        'One Stop Centres',
        'Medical care, legal advice, police help, counselling and a place to stay, under one roof. 181 can tell you the nearest.',
      ),
      (
        'Plan ahead',
        'Keep your papers, some money and a phone number with someone you trust.',
      ),
    ],
    'Get medical care after any injury or forced sex, even if you do not want to go to the police. If you are pregnant, go the same day.',
    ['violence', 'osc'],
    'counsellor',
  ),
  Lesson(
    'just-found',
    'You have just found out',
    'pregnancy',
    [
      (
        'Common first signs',
        'A missed period, sore breasts, tiredness, feeling sick, and passing urine more often.',
      ),
      (
        'Do these this week',
        'Start folic acid, stop tobacco and alcohol, and book your first visit.',
      ),
      ('Tell your doctor every medicine', 'Do not stop any on your own.'),
      (
        'Register early',
        'At your health centre or hospital. You get a mother and child card, and the government benefits begin from here.',
      ),
    ],
    'Go the same day for bleeding, strong tummy pain on one side, or faintness.',
    ['signsRef', 'icmrAnc', 'meds'],
    'obgyn',
    from: 4,
    to: 10,
  ),
  Lesson(
    'early-bleeding',
    'Bleeding in the first months',
    'pregnancy',
    [
      (
        'It is common',
        'Many women who bleed a little go on to have healthy babies. It still needs a check every time.',
      ),
      (
        'What will be done',
        'A scan, and sometimes blood tests. Take your blood group report with you.',
      ),
      (
        'If the pregnancy is in a tube',
        'Pain on one side, pain at the tip of the shoulder, or faintness are signs. It cannot continue, and needs care at once.',
      ),
      ('Use a pad', 'It shows how much you are bleeding. No tampons.'),
    ],
    'Go to hospital now for heavy bleeding, strong pain, shoulder pain or fainting. For spotting, call your doctor the same day.',
    ['bleedpreg', 'ectopic'],
    'obgyn',
    from: 4,
    to: 20,
  ),
  Lesson(
    'mood-preg',
    'Worry and low mood in pregnancy',
    'pregnancy',
    [
      (
        'It can begin now',
        'Not only after the birth. Feeling anxious or low is common, and it is not a failing.',
      ),
      (
        'What helps',
        'Talk to someone you trust, move a little each day, rest, and do one thing you enjoy.',
      ),
      (
        'Treatment is safe',
        'Talking therapy works. There are medicines your doctor can choose for you and the baby.',
      ),
    ],
    'See your doctor if it lasts two weeks. Do not stop medicines for your mood by yourself. Tele-MANAS is 14416, day and night.',
    ['mhpreg', 'manas'],
    'counsellor',
    from: 4,
    to: 42,
  ),
  Lesson(
    'illness-before',
    'If you already have an illness',
    'pregnancy',
    [
      (
        'Tell them at the first visit',
        'Asthma, fits, sugar, blood pressure, heart or thyroid trouble. You may need extra visits.',
      ),
      (
        'Keep taking your medicines',
        'An attack or a fit is usually more dangerous than the medicine. Your doctor may change the kind or the amount.',
      ),
      (
        'Asthma',
        'Most inhalers are safe in pregnancy. Keep your reliever close.',
      ),
      (
        'Fits',
        'Most women with epilepsy have healthy babies. See your specialist before or early in pregnancy.',
      ),
    ],
    'Call the same day if you need your reliever more, have a fit, or your sugar or pressure is out of range.',
    ['asthmaPreg', 'epilepsyPreg', 'meds'],
    'obgyn',
    from: 4,
    to: 42,
  ),
  Lesson(
    'hepb-mother',
    'If a blood test finds an infection',
    'pregnancy',
    [
      (
        'Why everyone is tested',
        'Hepatitis B, HIV and syphilis can be silent, and can pass to the baby. All of them can be managed.',
      ),
      (
        'Hepatitis B',
        'Your baby gets extra protection soon after birth, and all the later doses on time. You can breastfeed.',
      ),
      (
        'HIV and syphilis',
        'Medicine in pregnancy makes it far less likely that the baby is infected.',
      ),
      ('It stays private', 'Your partner should be tested and treated too.'),
    ],
    'Tell the labour room team when you arrive, so everything is ready for the baby.',
    ['hepbRef', 'cdcHepb', 'icmrAnc'],
    'obgyn',
    from: 6,
    to: 41,
  ),
  Lesson(
    'small-baby',
    'If your baby is measuring small',
    'pregnancy',
    [
      (
        'Many small babies are healthy',
        'Some are simply small, like their parents. Others are not getting enough from the placenta.',
      ),
      (
        'You will be watched closely',
        'Extra scans show the growth and the blood flow. You may be asked to give birth early.',
      ),
      (
        'What you can do',
        'Stop all tobacco, eat well, keep your blood pressure visits, and know your baby’s movements.',
      ),
    ],
    'Go to hospital now if your baby moves less, or differently.',
    ['small', 'rcog57'],
    'obgyn',
    from: 24,
    to: 41,
    cond: Cond.known,
  ),
  Lesson(
    'early-labour',
    'Labour that starts too soon',
    'pregnancy',
    [
      (
        'Before 37 weeks is early',
        'About 1 baby in 10 comes early. Quick care makes a big difference.',
      ),
      (
        'Signs',
        'Tightenings that come regularly, pains like a period, a new backache, or fluid leaking.',
      ),
      (
        'What the hospital can do',
        'Injections that help the baby’s lungs, and medicines that may delay the birth for a little.',
      ),
    ],
    'Go to hospital now for any of these signs. Choose one with a newborn unit if you can.',
    ['premature', 'whoPreterm'],
    'obgyn',
    from: 20,
    to: 37,
  ),
  Lesson(
    'csection',
    'If you need a caesarean',
    'pregnancy',
    [
      (
        'Why it may be needed',
        'The baby is not head-down, the placenta is low, blood pressure is dangerous, labour is stuck, or the baby is in trouble.',
      ),
      (
        'What happens',
        'A needle in the back numbs you from the waist down. You are awake. It usually takes under an hour, and your baby is born in the first few minutes.',
      ),
      (
        'Ask before you agree',
        'Why now? What if we wait? What are the risks for me, and for the next baby?',
      ),
      (
        'Hold your baby soon',
        'Skin to skin and breastfeeding can begin in the operating room or just after.',
      ),
    ],
    'A planned one is usually done after 39 weeks. Go in sooner if labour starts, your waters break or you bleed.',
    ['csec', 'whoBirth'],
    'obgyn',
    from: 28,
    to: 41,
  ),
  Lesson(
    'vbac',
    'After an earlier caesarean',
    'pregnancy',
    [
      (
        'You may have a choice',
        'After one caesarean, about 3 in 4 women who go into labour by themselves have a normal birth.',
      ),
      (
        'Ask what suits you',
        'The reason for the last one, the kind of cut, and the gap between births all matter.',
      ),
      (
        'Choose the hospital with care',
        'It should be able to do a caesarean and give blood at any hour.',
      ),
    ],
    'Go to hospital as soon as labour starts, and at once for bleeding or pain that does not stop between tightenings.',
    ['vbacRef'],
    'obgyn',
    from: 12,
    to: 41,
  ),
  Lesson(
    'birth-room',
    'What happens in the labour room',
    'pregnancy',
    [
      (
        'Opening up',
        'The longest part. It can take many hours with a first baby. Walk, change position, sip water and eat something light.',
      ),
      (
        'Pushing',
        'You will feel a strong urge. Any position that is comfortable is fine, not only lying flat.',
      ),
      (
        'The placenta',
        'It comes out within minutes. An injection helps the womb tighten, so you bleed less.',
      ),
      (
        'The first hour',
        'Your baby lies on your chest and starts to feed. The cord is cut after a minute or so.',
      ),
    ],
    'Ask for someone you trust to stay with you. Say it aloud if something feels wrong.',
    ['stages', 'whoBirth'],
    'obgyn',
    from: 30,
    to: 42,
  ),
  Lesson(
    'assisted',
    'When a birth needs a little help',
    'pregnancy',
    [
      (
        'Why',
        'You are very tired, the baby is not moving down, or the heartbeat is slowing.',
      ),
      (
        'How',
        'A soft cup on the baby’s head, or smooth curved spoons called forceps. The doctor pulls gently while you push.',
      ),
      (
        'Afterwards',
        'You may have a cut and stitches. The baby may have a mark or a swelling on the head, which fades in days.',
      ),
    ],
    'You should be told why, and asked first. See a doctor later for leaking, or stitches that open.',
    ['assistedRef', 'tear'],
    'obgyn',
    from: 32,
    to: 42,
  ),
  Lesson(
    'prepare-body',
    'Getting your body ready for birth',
    'pregnancy',
    [
      (
        'Massage from 35 weeks',
        'Gently stretching the skin between the vagina and the bottom, a few minutes a day, can lower the chance of a tear. Clean hands, short nails.',
      ),
      (
        'Keep moving',
        'Walk every day. Practise squatting with support if it is comfortable.',
      ),
      (
        'Learn to let go',
        'Breathing slowly out while the pelvic floor relaxes. Practise it in Track.',
      ),
    ],
    'Do not do the massage if your waters have broken, you are bleeding, or you have an infection.',
    ['perineal', 'nhsMove'],
    'physio',
    from: 34,
    to: 41,
  ),
  Lesson(
    'work-leave',
    'Work and maternity leave',
    'pregnancy',
    [
      (
        'Up to 26 weeks with pay',
        'Up to 8 of them can be before the birth. You need 80 days of work with the employer in the 12 months before your due date.',
      ),
      (
        'If you adopt',
        '12 weeks for adopting a small baby, and for a mother whose baby is born through surrogacy.',
      ),
      (
        'When you return',
        'Two breaks a day to feed the baby until 15 months. A crèche where 50 or more people work. Work from home if your employer agrees.',
      ),
      (
        'At work now',
        'Sit when you can, drink water, and stay away from chemicals, heavy lifting and long standing.',
      ),
    ],
    'Give your employer written notice early, with your due date. Ask your doctor for a letter if your work is heavy or risky.',
    ['labour'],
    'obgyn',
    from: 6,
    to: 40,
  ),
  Lesson(
    'six-weeks',
    'Your own check at six weeks',
    'birth',
    [
      (
        'It is about you',
        'Bleeding, stitches, blood pressure, leaking, feeding, sleep and mood.',
      ),
      (
        'Tests that may be due',
        'Blood count. Sugar, if it was high in pregnancy. A cervix test, if it was missed.',
      ),
      (
        'Take a list',
        'Pain in sex, birth control and going back to work are all fair questions.',
      ),
    ],
    'Do not wait for six weeks if you have fever, heavy bleeding, a swollen leg, a bad headache, or feel very low.',
    ['sixweek', 'whoPnc'],
    'obgyn',
    from: 28,
    to: 70,
  ),
  Lesson(
    'hair-fall',
    'Hair fall after a baby',
    'birth',
    [
      (
        'It is normal',
        'Hormones fall after the birth, and hair that stayed in pregnancy comes out together. It often starts around three months.',
      ),
      (
        'It grows back',
        'Usually full again by your baby’s first birthday. No oil or tablet is needed.',
      ),
      (
        'Check tiny fingers and toes',
        'A loose hair can wrap tightly around one. Look if your baby cries for no clear reason.',
      ),
    ],
    'See a doctor if you have bald patches, or it is still heavy after a year. Your iron and thyroid may need a test.',
    ['hairloss'],
    'obgyn',
    from: 45,
    to: 365,
  ),
  Lesson(
    'tummy-gap',
    'A gap in the tummy muscles',
    'birth',
    [
      (
        'What it is',
        'The two long muscles down the front move apart in pregnancy, usually by about two fingers.',
      ),
      (
        'Check it lying down',
        'Knees bent, lift your head and shoulders, and feel above and below the navel.',
      ),
      (
        'It closes slowly',
        'Mostly by 8 weeks. Pelvic floor and gentle deep tummy exercises help. Leave sit-ups for later.',
      ),
    ],
    'See a doctor or physiotherapist if the gap is still clear after 8 weeks, or you have back pain or a bulge.',
    ['postbody'],
    'physio',
    from: 0,
    to: 365,
  ),
  Lesson(
    'moving-again',
    'Getting moving again',
    'birth',
    [
      (
        'Start small',
        'Short walks, stretches and pelvic floor squeezes, as soon as you feel ready.',
      ),
      (
        'Wait for the check',
        'Running, jumping and heavy weights are for after your six-week visit. After a caesarean, take longer.',
      ),
      (
        'Go gently',
        'Your joints stay loose for some months. A good bra and shoes help.',
      ),
    ],
    'Stop and see a doctor if you bleed more, leak, or feel heaviness below.',
    ['fitbaby'],
    'physio',
    from: 1,
    to: 365,
  ),
  Lesson(
    'broken-nights',
    'Getting through broken nights',
    'birth',
    [
      (
        'Sleep when the baby sleeps',
        'The housework can wait. Ask someone to hold the phone calls and the visitors.',
      ),
      (
        'Share the night',
        'You feed. Someone else changes the nappy and settles the baby.',
      ),
      (
        'Get out each day',
        'A walk in daylight helps you sleep better at night.',
      ),
    ],
    'Tell a doctor if you cannot sleep even when the baby does, or feel hopeless. This can be depression, and it is treatable.',
    ['tiredbaby', 'pnd'],
    'counsellor',
    from: 0,
    to: 365,
  ),
  Lesson(
    'partner',
    'For fathers and partners',
    'birth',
    [
      (
        'Skin to skin is for you too',
        'Hold your baby against your chest. It works just as well, and it calms you both.',
      ),
      (
        'Guard her rest and food',
        'Bring water at every feed. Limit visitors. Take one night task as your own.',
      ),
      (
        'Speak up for her',
        'In hospital and at home, ask what she wants and say it for her.',
      ),
      ('You can feel low as well', 'Fathers get depression after a birth too.'),
    ],
    'Get help if you feel low or angry for two weeks. Tele-MANAS is 14416. If she talks of harming herself or the baby, stay with her and call now.',
    ['pnd', 'kmc'],
    'counsellor',
    from: 0,
    to: 365,
  ),
  Lesson(
    'stopping-feeds',
    'When you stop breastfeeding',
    'birth',
    [
      (
        'There is no fixed day',
        'WHO and Indian doctors advise breast milk up to 2 years or longer, along with food.',
      ),
      (
        'Go slowly',
        'Drop one feed at a time, over weeks. The night feed often goes last.',
      ),
      (
        'Offer something else',
        'A cuddle, a story, water in a cup, or a snack.',
      ),
      (
        'Look after your breasts',
        'Press out a little milk if they feel tight.',
      ),
    ],
    'See a doctor for a hot, painful breast with fever.',
    ['stopbf', 'iapFeed'],
    'lactation',
    from: 180,
    to: 1000,
  ),
  Lesson(
    'first-days-home',
    'The first days at home',
    'newborn',
    [
      (
        'A calm, warm room',
        'Clean, no smoke, away from the fan and the door. If you use an AC, keep it at 25°C or above.',
      ),
      (
        'What to expect',
        'Wet nappies are few for three days, then 7 or 8 a day by the end of the first week.',
      ),
      (
        'Visitors can wait',
        'Anyone with a cold, fever or loose motions should stay away. Everyone washes their hands first.',
      ),
      (
        'Before you leave the hospital',
        'Take the vaccine card, the date of the next visit, and a number to call at night.',
      ),
    ],
    'Go to hospital at any hour if the baby feeds poorly, is very sleepy, breathes fast, or feels hot or cold.',
    ['arrivalRef', 'iapSick'],
    'paediatrician',
    from: 0,
    to: 14,
  ),
  Lesson(
    'stool-colours',
    'What the nappy tells you',
    'newborn',
    [
      (
        'The first days',
        'Black and sticky at first. Then green, then yellow and seedy.',
      ),
      (
        'How often',
        'Several times a day, or once in several days, can both be normal in a breastfed baby who is well.',
      ),
      (
        'Two colours that are not normal',
        'Pale, like cream or chalk, and red with blood. Take a photo for the doctor.',
      ),
    ],
    'See a doctor today for pale stools, dark yellow urine, or blood. Pale stools with yellow skin can mean liver trouble that needs early treatment.',
    ['arrivalRef', 'jaundiceBaby'],
    'paediatrician',
    from: 0,
    to: 120,
  ),
  Lesson(
    'healthy-hips',
    'Healthy hips',
    'newborn',
    [
      (
        'Every baby’s hips are checked',
        'A loose hip does not hurt, so it is easy to miss. It is more common in girls, in bottom-down babies and in some families.',
      ),
      (
        'Wrap loosely',
        'Legs should bend up and out, like a frog. Never tie them straight and tight.',
      ),
      (
        'Carry with the legs apart',
        'On your hip or in a carrier, with the knees spread.',
      ),
    ],
    'See a doctor if one leg looks shorter, moves less or drags, the hip clicks, or the child limps on starting to walk.',
    ['ddh', 'hipswad'],
    'paediatrician',
    from: 0,
    to: 365,
  ),
  Lesson(
    'boys-care',
    'Looking after a baby boy',
    'newborn',
    [
      (
        'Do not pull the skin back',
        'The foreskin is meant to be tight. It loosens by itself, often after 5 years. Pulling causes tears and scars.',
      ),
      ('Wash the outside', 'Plain warm water is enough.'),
      (
        'Feel for two',
        'Both testicles should be in the bag. One or both may take a few weeks to come down.',
      ),
    ],
    'See a doctor if one is missing at 3 months, or for swelling, a weak stream, pain or fever. Go now for a sudden painful swelling.',
    ['foreskin', 'testicle'],
    'paediatrician',
    from: 0,
    to: 1825,
  ),
  Lesson(
    'night-day',
    'Learning night from day',
    'newborn',
    [
      (
        'Newborns do not know night',
        'They wake to feed, and they need to. It gets better over months.',
      ),
      (
        'Days bright, nights dull',
        'Curtains open and normal noise by day. At night, low light, a quiet voice and no play.',
      ),
      (
        'A short routine',
        'Bath or wipe, clean clothes, feed, song, bed. The same each evening.',
      ),
      (
        'Your bed is not a failure',
        'Keep the baby’s own flat space within reach.',
      ),
    ],
    'See a doctor if the baby is too sleepy to feed, or snores or stops breathing in sleep.',
    ['babysleep', 'aapSleep'],
    'paediatrician',
    from: 7,
    to: 365,
  ),
  Lesson(
    'blocked-nose',
    'A blocked nose',
    'newborn',
    [
      (
        'Babies breathe through the nose',
        'So a small block sounds loud and makes feeding hard.',
      ),
      (
        'What helps',
        'A drop or two of salt-water nose drops before feeds, and shorter feeds more often.',
      ),
      ('What not to use', 'No balm, camphor, oil in the nose, or cold syrups.'),
    ],
    'Go now if breathing is fast or hard, the ribs pull in, or the baby cannot feed. See a doctor for any fever under 3 months.',
    ['colds', 'iapParents'],
    'paediatrician',
    from: 0,
    to: 730,
  ),
  Lesson(
    'baby-heart',
    'Signs of a heart problem',
    'newborn',
    [
      (
        'What to notice at feeds',
        'Stopping often to rest, taking more than 20 minutes, sweating, or breathing fast.',
      ),
      (
        'Other signs',
        'Slow weight gain, blue lips or tongue, or chest infections again and again.',
      ),
      (
        'It may not show at birth',
        'Some holes in the heart are heard only after some weeks. That is why early check-ups matter.',
      ),
      (
        'Many can be put right',
        'Some close by themselves. Others need medicine or an operation.',
      ),
    ],
    'Go now for blue lips or hard breathing. See a doctor this week for the other signs.',
    ['chd'],
    'specialist',
    from: 0,
    to: 730,
  ),
  Lesson(
    'not-breathing',
    'If a child is not breathing',
    'childhood',
    [
      (
        'Tap and shout',
        'No answer? Send someone to call 108, on loudspeaker. Lay the child on the back.',
      ),
      (
        'Open the airway',
        'Lift the chin. Tilt the head back gently, but keep a baby’s head level. Look for breathing for 10 seconds.',
      ),
      (
        'Give 5 breaths',
        'Cover the mouth, and the nose too in a baby. Each breath should lift the chest.',
      ),
      (
        'Then 30 pushes and 2 breaths',
        'Push hard and fast in the middle of the chest, about a third of its depth. Hold a baby’s chest in both hands and push with two thumbs. Use one hand for a child.',
      ),
      ('Do not stop', 'Go on until help comes or the child breathes.'),
    ],
    'Learn this in a class before you need it. If you are alone, call 108 on loudspeaker and start at once. No phone near you? Do it for one minute first.',
    ['aapCpr', 'cpr', 'iapAid'],
    'paediatrician',
    from: 0,
    to: 6570,
  ),
  Lesson(
    'snake-bite',
    'A snake bite',
    'childhood',
    [
      (
        'Keep the child still',
        'Fear and movement spread the poison. Say that most snakes are not poisonous.',
      ),
      ('Take off rings, bangles and shoes', 'The limb will swell.'),
      (
        'Keep the limb still',
        'Tie it to a stick or board, as for a broken bone, and carry the child.',
      ),
      (
        'Do not',
        'Tie a tight band, cut, suck, put ice, or go to a healer. Do not chase the snake.',
      ),
    ],
    'Go to a big hospital at once, even if there is no pain. The treatment that works is anti-venom. Call 108.',
    ['snakeStg', 'whoSnake'],
    'clinic',
    from: 180,
    to: 6570,
  ),
  Lesson(
    'cuts',
    'Cuts and scrapes',
    'childhood',
    [
      (
        'Press first',
        'A clean cloth, firmly, until it stops. If something is stuck in it, press beside it and leave it in.',
      ),
      (
        'Wash with clean water',
        'Then pat dry and cover. No turmeric, coffee powder or cotton stuck to it.',
      ),
      ('Watch it', 'Redness that spreads, pus or more pain means infection.'),
    ],
    'Go to hospital if it will not stop, is deep, wide or dirty, or is a bite. Ask if a tetanus injection is due.',
    ['cutsRef', 'iapAid'],
    'clinic',
    from: 180,
    to: 6570,
  ),
  Lesson(
    'broken-bone',
    'It may be broken',
    'childhood',
    [
      (
        'Signs',
        'Pain, swelling, a bent shape, or a child who will not use the arm or leg.',
      ),
      (
        'Keep it still',
        'Support it with a sling, a pillow or a folded newspaper. Do not pull it straight.',
      ),
      ('Cold helps', 'Ice wrapped in cloth, for up to 20 minutes.'),
      ('Nothing by mouth', 'An operation may be needed.'),
    ],
    'Go to hospital the same day. Go now if the bone shows, the limb is numb, pale or cold, or the neck or back may be hurt.',
    ['broken', 'iapAid'],
    'clinic',
    from: 365,
    to: 6570,
  ),
  Lesson(
    'allergy-food',
    'Food allergy',
    'childhood',
    [
      (
        'How it shows',
        'A raised itchy rash, swollen lips or eyes, vomiting, or wheezing, usually soon after eating.',
      ),
      ('Common ones', 'Milk, egg, nuts, wheat, fish and prawns.'),
      (
        'Do not cut foods on a guess',
        'Write down what was eaten and when. Test with a doctor before leaving out a food group.',
      ),
      (
        'Tell everyone',
        'School, grandparents and friends should know, and know what to do.',
      ),
    ],
    'Call 108 for swelling of the tongue or throat, trouble breathing, or a child who turns limp or pale. Lay them down while you wait, or sitting up if breathing is hard.',
    ['allergyRef', 'anaph'],
    'specialist',
    from: 180,
    to: 6570,
  ),
  Lesson(
    'bronchiolitis',
    'A wheezy chest cold in a baby',
    'childhood',
    [
      (
        'What it is',
        'A virus in the smallest breathing tubes, mostly under 2 years. It starts like a cold.',
      ),
      (
        'The worst days',
        'Usually day 3 to day 5. The cough can last three weeks.',
      ),
      (
        'What helps',
        'Small feeds more often, salt-water nose drops, and clean air. Antibiotics do not help.',
      ),
      ('Keep it away', 'Clean hands, and no smoke near the baby.'),
    ],
    'Go now for pauses in breathing, grunting, ribs pulling in, blue lips, or a baby who takes half the usual feeds or has no wet nappy in 12 hours.',
    ['bronchio'],
    'paediatrician',
    from: 30,
    to: 730,
  ),
  Lesson(
    'count-breaths',
    'Count the breaths',
    'childhood',
    [
      (
        'How to count',
        'When the child is calm or asleep, lift the shirt and count for one full minute.',
      ),
      (
        'Too fast is',
        '60 or more under 2 months. 50 or more from 2 to 11 months. 40 or more from 1 to 5 years.',
      ),
      (
        'Look at the ribs',
        'Skin pulling in below them with each breath means the lungs are working too hard.',
      ),
      (
        'Prevent it',
        'Vaccines on time, breast milk, clean hands, and no smoke in the kitchen.',
      ),
    ],
    'Fast breathing or ribs pulling in may be pneumonia. See a doctor today. Go now if the child cannot drink, or is blue or very sleepy.',
    ['saans', 'whoPneumonia'],
    'paediatrician',
    from: 0,
    to: 1825,
  ),
  Lesson(
    'croup',
    'A barking cough',
    'childhood',
    [
      (
        'What it is',
        'A virus swells the voice box. The cough sounds like a bark, the voice is hoarse, and nights are worse.',
      ),
      (
        'Stay calm',
        'Crying makes breathing harder. Hold the child upright on your lap.',
      ),
      (
        'Skip the steam',
        'It does not help, and hot water burns children. No cough syrup.',
      ),
    ],
    'See a doctor the same day, as one dose of medicine helps. Go now for a harsh sound when resting, ribs pulling in, blue lips or drooling.',
    ['croupRef'],
    'paediatrician',
    from: 90,
    to: 2190,
  ),
  Lesson(
    'sore-throat',
    'A sore throat',
    'childhood',
    [
      (
        'Most get better in a week',
        'They come with a cold, and antibiotics do not help.',
      ),
      (
        'What helps',
        'Cool or soft food, warm drinks and rest. Older children can gargle with salt water.',
      ),
      (
        'When it may be more',
        'High fever, swollen glands and white spots, without a cough. A doctor may test for a germ that needs a full course.',
      ),
    ],
    'Go now if the child cannot swallow, drools, or has noisy breathing. See a doctor for a fever beyond 3 days, or a rough red rash.',
    ['sorethroat', 'rash'],
    'paediatrician',
    from: 730,
    to: 6570,
  ),
  Lesson(
    'vomiting',
    'Vomiting',
    'childhood',
    [
      (
        'Little and often',
        'Wait ten minutes, then give ORS by the spoon. Too much at once comes back.',
      ),
      ('Keep breastfeeding', 'Shorter feeds, more often.'),
      ('Food when they ask', 'Plain food is fine. No juice or cola.'),
      ('Stay home', 'For two days after it stops, as it spreads easily.'),
    ],
    'Go now for green or bloody vomit, a stiff neck, a hard belly, a blow to the head, great sleepiness, or hardly any urine.',
    ['dandv', 'diarrhoea'],
    'paediatrician',
    from: 90,
    to: 4380,
  ),
  Lesson(
    'tummy-ache',
    'Tummy ache',
    'childhood',
    [
      (
        'Most have a simple cause',
        'Constipation is the most common. Worry, gas and skipped meals are next.',
      ),
      ('A good sign', 'The child still plays, eats and sleeps.'),
      (
        'What helps',
        'Rest, water, sitting on the toilet after meals, and a calm talk about school.',
      ),
      (
        'Do not mask it',
        'No painkiller or gas medicine again and again without a doctor.',
      ),
    ],
    'Go now if pain is severe, moves to the lower right side, or comes with green vomit, blood, a hard belly or fever. See a doctor if it wakes the child, or weight falls.',
    ['rap', 'stomach'],
    'paediatrician',
    from: 1095,
    to: 6570,
  ),
  Lesson(
    'fever-rash',
    'Fever with a rash',
    'childhood',
    [
      (
        'Most are viruses',
        'The rash often comes as the fever goes, and fades by itself.',
      ),
      (
        'Measles is different',
        'High fever, red eyes, runny nose and cough first. After about 3 days, a rash from the face downwards, while the fever climbs.',
      ),
      (
        'Press a glass on it',
        'Spots that do not fade under a glass need a hospital now.',
      ),
      ('Keep them home', 'Until the doctor says it is safe for others.'),
    ],
    'Go now for spots that do not fade, a stiff neck, great sleepiness or fast breathing. See a doctor the same day if you think of measles.',
    ['rash', 'measles'],
    'paediatrician',
    from: 90,
    to: 6570,
  ),
  Lesson(
    'typhoid',
    'Typhoid',
    'childhood',
    [
      (
        'How it shows',
        'A fever that climbs over days, with a dull, tired child, tummy pain, and loose or hard stools.',
      ),
      (
        'The right test',
        'A blood culture, before antibiotics. The Widal test alone often misleads.',
      ),
      (
        'Finish the course',
        'The fever can take up to a week to go, even with the right medicine.',
      ),
      (
        'Prevent it',
        'Boiled or filtered water, clean hands, hot food and the vaccine. A child who had typhoid still needs the vaccine.',
      ),
    ],
    'See a doctor for any fever beyond 3 days. Go now for bleeding, a swollen hard belly, or confusion.',
    ['typh', 'iapAcvip'],
    'paediatrician',
    from: 365,
    to: 6570,
  ),
  Lesson(
    'yellow-eyes',
    'Yellow eyes in an older child',
    'childhood',
    [
      (
        'Usually hepatitis A',
        'A virus from water or food. Fever and vomiting first, then dark urine and yellow eyes.',
      ),
      (
        'Food is medicine',
        'A normal diet, with salt, oil, turmeric, egg and dal. The liver needs energy to heal.',
      ),
      (
        'No herbal cures',
        'Some harm the liver. Ask before any medicine, even paracetamol.',
      ),
      (
        'Back to school',
        'When the yellow has gone and the child is eating well.',
      ),
    ],
    'Go now for confusion, great sleepiness, bleeding, or vomiting that will not stop. Ask about the hepatitis A vaccine for the others.',
    ['hep'],
    'paediatrician',
    from: 365,
    to: 6570,
  ),
  Lesson(
    'tb-child',
    'TB in children',
    'childhood',
    [
      (
        'When to think of it',
        'Cough or fever beyond two weeks, weight that falls or stays still, or someone at home with TB.',
      ),
      (
        'It can be cured',
        'With tablets for at least 6 months. Government centres give them.',
      ),
      (
        'Never stop early',
        'The child feels well within weeks, but the germs are not gone.',
      ),
      (
        'Do not shut the child away',
        'TB spreads through the air, not plates or food. Most children do not pass it on.',
      ),
    ],
    'See a doctor if anyone at home is found to have TB. Small children may need medicine to prevent it.',
    ['tbi', 'whoTb'],
    'paediatrician',
    from: 0,
    to: 6570,
  ),
  Lesson(
    'red-eyes',
    'Red, sticky eyes',
    'childhood',
    [
      (
        'Usually harmless',
        'A virus, a germ or an allergy. It clears within two weeks.',
      ),
      (
        'Clean gently',
        'Cooled boiled water and cotton, from the nose outwards. A new piece for each eye.',
      ),
      ('Stop it spreading', 'Wash hands, and do not share towels or pillows.'),
      ('No leftover drops', 'Drops with steroid can harm the eye.'),
    ],
    'Go the same day for a baby under one month, pain, trouble seeing, or light that hurts. See a doctor if it is not better in two weeks.',
    ['conj'],
    'paediatrician',
    from: 30,
    to: 6570,
  ),
  Lesson(
    'ringworm',
    'A ring-shaped itchy rash',
    'childhood',
    [
      (
        'It is not a worm',
        'It is a fungus. It likes warm, damp skin, and spreads by touch, towels and pets.',
      ),
      (
        'Treat it fully',
        'Use the cream for the whole time you are told, even after it fades.',
      ),
      (
        'Avoid mixed creams',
        'Creams with steroid from the chemist hide it and make it spread.',
      ),
      (
        'Dry and clean',
        'Loose cotton, dry folds, and your own towel, washed often.',
      ),
    ],
    'See a doctor if it is on the scalp, is spreading, or is no better in two weeks.',
    ['ringwormRef'],
    'paediatrician',
    from: 180,
    to: 6570,
  ),
  Lesson(
    'crusty-sores',
    'Crusty sores on the skin',
    'childhood',
    [
      (
        'What you see',
        'Small blisters that burst and leave golden crusts, often near the nose and mouth.',
      ),
      ('It spreads fast', 'By touch, towels and scratching. Keep nails short.'),
      (
        'It is easy to treat',
        'With a cream or an antibiotic from the doctor. After 48 hours of treatment it no longer spreads.',
      ),
    ],
    'See a doctor soon. Go the same day for fever, a hot, red, painful patch, or sores in a baby.',
    ['impetigoRef'],
    'paediatrician',
    from: 30,
    to: 5475,
  ),
  Lesson(
    'prickly-heat',
    'Prickly heat',
    'childhood',
    [
      (
        'What it is',
        'Small itchy bumps where sweat is trapped. It is harmless.',
      ),
      ('Cool the skin', 'Loose cotton, a fan, cool baths and plenty to drink.'),
      (
        'Keep it simple',
        'No thick creams, oil or heavy powder. They block the skin more.',
      ),
    ],
    'See a doctor if there is pus, fever, or it is not gone in a few days.',
    ['heatrash'],
    'paediatrician',
    from: 0,
    to: 2190,
  ),
  Lesson(
    'growing-pains',
    'Leg pains at night',
    'childhood',
    [
      (
        'How they feel',
        'An ache in both legs in the evening, gone by morning. Common from 3 to 12 years.',
      ),
      ('What helps', 'Rubbing the legs, a warm cloth, and a hug.'),
      (
        'They are harmless',
        'And they do not come from growing, in spite of the name.',
      ),
    ],
    'See a doctor if it is in one leg or one joint, hurts in the morning, or comes with a limp, swelling, fever, bruises or weight loss.',
    ['growing'],
    'paediatrician',
    from: 1095,
    to: 4380,
  ),
  Lesson(
    'allergic-nose',
    'Sneezing every morning',
    'childhood',
    [
      (
        'Cold or allergy?',
        'An allergy itches, has clear water and no fever, and goes on for weeks.',
      ),
      (
        'Common triggers',
        'House dust, damp walls, pets, pollen, smoke and incense.',
      ),
      (
        'At home',
        'Wash sheets in hot water each week, sun the mattress, wet-mop, and keep soft toys off the bed.',
      ),
      (
        'Nose sprays work',
        'They act where the trouble is. Use them as told, not only on bad days.',
      ),
    ],
    'See a doctor if it spoils sleep or school, or there is snoring, wheezing or a cough at night.',
    ['rhin'],
    'paediatrician',
    from: 1095,
    to: 6570,
  ),
  Lesson(
    'antibiotics',
    'Antibiotics: when they help',
    'childhood',
    [
      (
        'They kill bacteria, not viruses',
        'Most colds, coughs, sore throats and loose motions are viruses.',
      ),
      (
        'They can do harm',
        'Loose motions, rashes, and germs that no longer respond when a medicine is really needed.',
      ),
      (
        'Three rules',
        'Only when a doctor prescribes. The full course. Never leftovers, and never someone else’s.',
      ),
      (
        'A good question',
        '“Is this a virus or bacteria? What happens if we wait?”',
      ),
    ],
    'Go back if the child is no better after 2 days on an antibiotic, or gets a rash or swelling.',
    ['amr', 'fcough'],
    'paediatrician',
    from: 0,
    to: 6570,
  ),
  Lesson(
    'short-child',
    'Is my child too short?',
    'childhood',
    [
      (
        'Height mostly comes from the parents',
        'Some children also grow late, and catch up in their teens.',
      ),
      (
        'The line matters more than the number',
        'Measure every 6 months, and see it on the growth chart.',
      ),
      (
        'What helps',
        'Good food, sleep, play, and treating illness. No powder, tonic or hanging bar adds height.',
      ),
    ],
    'See a doctor if the line goes flat, your child is much shorter than others of the same age, or puberty is very early or late.',
    ['grow', 'supp', 'iap022'],
    'paediatrician',
    from: 730,
    to: 5475,
  ),
  Lesson(
    'glue-ear',
    'Not hearing well after a cold',
    'childhood',
    [
      (
        'What it is',
        'Sticky fluid behind the eardrum. Sounds become dull. It does not always hurt.',
      ),
      (
        'Signs',
        'Loud TV, “what?” again and again, unclear speech, or not listening in class.',
      ),
      (
        'It often clears by itself',
        'Within 3 months. Speak face to face, and ask for a front seat at school.',
      ),
    ],
    'Ask for a hearing test if it goes on beyond 3 months, or speech is falling behind.',
    ['glueear'],
    'hearing',
    from: 365,
    to: 3650,
  ),
  Lesson(
    'stammer',
    'Stammering',
    'childhood',
    [
      (
        'Common while speech is growing',
        'It usually begins between 2 and 5 years. Many children outgrow it.',
      ),
      (
        'It is nobody’s fault',
        'It is not from fear, copying or low intelligence.',
      ),
      (
        'How to help',
        'Slow down your own speech. Keep eye contact. Wait. Do not finish the sentence, correct or say “relax”.',
      ),
    ],
    'See a speech therapist if it lasts beyond 6 months, gets worse, or the child avoids talking.',
    ['stam', 'stammerRef'],
    'development',
    from: 730,
    to: 4380,
  ),
  Lesson(
    'restless',
    'Very restless, or far away',
    'childhood',
    [
      (
        'All children are lively',
        'It may be ADHD when it is far more than others of that age, in two or more places, and it gets in the way.',
      ),
      (
        'Two sides',
        'Always moving, interrupting, cannot wait. Or losing things, dreaming, not finishing. The second is often missed in girls.',
      ),
      (
        'It is not bad parenting',
        'Scolding does not help. Small steps, clear routines and quick praise do.',
      ),
      (
        'It can be treated',
        'With training for parents, help at school, and sometimes medicine.',
      ),
    ],
    'See a child doctor if both you and the teacher notice it, and it goes on.',
    ['hyper', 'adhd'],
    'development',
    from: 1460,
    to: 6570,
  ),
  Lesson(
    'learning-hard',
    'When reading or maths stay hard',
    'childhood',
    [
      (
        'A bright child who struggles',
        'A specific learning difficulty affects reading, writing or numbers, not intelligence.',
      ),
      (
        'Signs',
        'Mixing up letters, slow reading, poor spelling, and avoiding homework.',
      ),
      (
        'Check the simple things first',
        'Eyes, ears, sleep, and trouble at school.',
      ),
      (
        'Help that works',
        'Special teaching, and extra time in exams, which school boards allow with a certificate.',
      ),
    ],
    'Ask for an assessment if the child still struggles after extra help at home and school.',
    ['sld'],
    'development',
    from: 2190,
    to: 5475,
  ),
  Lesson(
    'active-play',
    'Toys and active play',
    'childhood',
    [
      (
        'The best toys are simple',
        'Blocks, balls, dolls, crayons, pots and boxes. No small parts before 3 years.',
      ),
      ('Follow their lead', 'Say what you see, more than asking questions.'),
      (
        'Moving all day',
        'Small children need to be active through the day. From 5 years, at least an hour a day.',
      ),
      ('Sport is for fun', 'Try many. Do not push for medals.'),
    ],
    'Ask a doctor first if your child has asthma, a heart problem, or faints or has chest pain when running.',
    ['toysRef'],
    'paediatrician',
    from: 180,
    to: 4380,
  ),
  Lesson(
    'after-first',
    'Milk after the first birthday',
    'childhood',
    [
      ('Go on with breast milk', 'Up to 2 years or longer.'),
      (
        'How much other milk',
        '300 to 500 ml a day is enough. More fills the tummy and takes away iron.',
      ),
      ('Full cream, not skimmed', 'Small children need the fat.'),
      (
        'In a cup',
        'Not a bottle, and not in bed. No sugar, powder or chocolate drink.',
      ),
    ],
    'See a doctor if your child drinks a lot of milk and eats little, or looks pale.',
    ['nut12'],
    'nutrition',
    from: 330,
    to: 1095,
  ),
  Lesson(
    'online-safe',
    'Safe on the internet',
    'childhood',
    [
      (
        'Agree on rules together',
        'What they use, for how long, and in which room. Phones stay out of the bedroom.',
      ),
      (
        'Teach four things',
        'Do not share your name, school, photos or passwords. Not everyone is who they say. Nothing online is ever fully deleted. Tell me if something feels bad.',
      ),
      ('Stay curious', 'Play and watch with them. Ask, do not spy.'),
      (
        'If something happens',
        'Do not blame. Keep the messages, block, and report.',
      ),
    ],
    'For online crimes, call 1930 or use cybercrime.gov.in. The child helpline is 1098.',
    ['internetRef', 'cyber', 'iapScreen'],
    'counsellor',
    from: 1825,
    to: 6570,
  ),
  Lesson(
    'road-safe',
    'Safe on the road',
    'childhood',
    [
      (
        'In a car',
        'A child seat at the back. Never on a lap, and never in front.',
      ),
      (
        'On two wheels',
        'A child’s helmet that fits, with the strap closed. No child standing in front.',
      ),
      (
        'On foot',
        'Hold hands with young children. Look both ways, and wear bright colours in the dark.',
      ),
      (
        'Set the example',
        'Belt and helmet on, phone away. No driving before 18.',
      ),
    ],
    'After any crash, call 108. Do not move a child who may have hurt the neck unless there is danger.',
    ['roads', 'iapSafe'],
    'paediatrician',
    from: 0,
    to: 6570,
  ),
  Lesson(
    'eating-disorder',
    'When food becomes a worry',
    'development',
    [
      (
        'What to notice',
        'Skipping meals, fear of getting fat, eating in secret, going to the toilet after meals, or exercising too much.',
      ),
      (
        'It is an illness',
        'Not vanity or a phase. Boys get it too. Most recover with treatment.',
      ),
      (
        'What to say',
        '“I have noticed you are not yourself. I am worried.” Not about weight or looks.',
      ),
      ('At home', 'Eat together. No diet talk, and no teasing.'),
    ],
    'See a doctor soon for quick weight loss or missed periods. Go now for fainting, chest pain, or talk of dying.',
    ['eatd', 'eatdis'],
    'counsellor',
    from: 3285,
    to: 6935,
  ),
  Lesson(
    'gym',
    'Gym, sports and supplements',
    'development',
    [
      (
        'Start light',
        'Learn the right form with a trainer. More repeats, not more weight.',
      ),
      (
        'Food builds muscle',
        'Dal, egg, milk, paneer, nuts, fish and rest days.',
      ),
      (
        'Say no to powders and injections',
        'Many contain sugar, metals or hidden steroids, which can stop growth and harm the heart and liver.',
      ),
      ('Rest is training', '8 to 9 hours of sleep.'),
    ],
    'See a doctor for chest pain, fainting, or pain in a joint that lasts beyond a week.',
    ['supp', 'toysRef'],
    'paediatrician',
    from: 4380,
    to: 6935,
  ),
  Lesson(
    'teen-vaccines',
    'Vaccines in the teens',
    'development',
    [
      (
        'Tetanus and diphtheria',
        'Government (NIS) gives Td at 10 and at 16. Private clinics may give Tdap at 10 to 12.',
      ),
      (
        'HPV',
        'Government (NIS) for girls of 14. Private clinics give it from 9, to boys too.',
      ),
      (
        'Catch up',
        'Hepatitis B, MMR, chickenpox, typhoid and hepatitis A can still be given if they were missed.',
      ),
    ],
    'Take the old card. Sit for 15 minutes after an injection, as some teenagers faint.',
    ['uip', 'iapAcvip', 'iap011'],
    'vaccine',
    from: 3285,
    to: 6570,
  ),
];
