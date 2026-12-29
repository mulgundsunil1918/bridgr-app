import 'cycle.dart';
import 'feeding.dart';
import 'fertility.dart';
import 'lessons_extra.dart';
import 'lessons_iap.dart';
import 'lessons_more.dart';
import 'pregnancy.dart';
import 'models.dart';
import 'store.dart';

/// Where a lesson comes from. Indian bodies first; others only where they are
/// the clearest on that point.
class Ref {
  const Ref(this.body, this.title, this.year, this.url);
  final String body, title, year, url;
  String get line => '$body. $title${year.isEmpty ? '' : ', $year'}';
}

const refs = <String, Ref>{
  'icmrAnc': Ref(
    'ICMR and Ministry of Health',
    'Treatment workflow: antenatal care in a normal pregnancy',
    '2025',
    'https://www.icmr.gov.in/icmrobject/uploads/STWs/1771568619_ante-natalmanagementofnormalpregnancy-7.pdf',
  ),
  'icmrJaundice': Ref(
    'ICMR and Ministry of Health',
    'Treatment workflow: neonatal jaundice',
    '2024',
    'https://icmr.gov.in/icmrobject/uploads/STWs/1726568620_neonatal_jaundice.pdf',
  ),
  'icmrTriage': Ref(
    'ICMR and Ministry of Health',
    'Treatment workflow: newborn emergencies',
    '2024',
    'https://icmr.gov.in/icmrobject/uploads/STWs/1726568620_neonatal_emergency_triage.pdf',
  ),
  'jssk': Ref(
    'Ministry of Health',
    'Janani Shishu Suraksha Karyakram',
    '2022',
    'https://pib.gov.in/PressReleasePage.aspx?PRID=1843841',
  ),
  'pmmvy': Ref(
    'Ministry of Women and Child Development',
    'Pradhan Mantri Matru Vandana Yojana',
    '2025',
    'https://pib.gov.in/PressReleasePage.aspx?PRID=2152087',
  ),
  'manas': Ref(
    'Ministry of Health',
    'Tele MANAS, the free mental health helpline',
    '2022',
    'https://pib.gov.in/PressReleasePage.aspx?PRID=1866498',
  ),
  'rcogLoss': Ref(
    'RCOG, United Kingdom',
    'Early miscarriage, information for patients',
    '',
    'https://www.rcog.org.uk/for-the-public/browse-our-patient-information/early-miscarriage-patient-information-leaflet/',
  ),
  'nin': Ref(
    'ICMR-NIN',
    'Dietary Guidelines for Indians',
    '2024',
    'https://nin.res.in/downloads/DGI_Booklet_English_CMYK.pdf',
  ),
  'gdm': Ref(
    'Ministry of Health',
    'Diagnosis and management of diabetes in pregnancy',
    '2018',
    'https://nhm.gov.in/New_Updates_2018/NHM_Components/RMNCH_MH_Guidelines/Gestational-Diabetes-Mellitus.pdf',
  ),
  'amb': Ref(
    'Ministry of Health',
    'Anemia Mukt Bharat',
    '2023',
    'https://pib.gov.in/PressReleasePage.aspx?PRID=1910377',
  ),
  'hbnc': Ref(
    'Ministry of Health',
    'Home based newborn care',
    '2014',
    'https://nhm.gov.in/images/pdf/programmes/child-health/guidelines/Revised_Home_Based_New_Born_Care_Operational_Guidelines_2014.pdf',
  ),
  'hbyc': Ref(
    'Ministry of Health',
    'Home based care for the young child',
    '2018',
    'https://hbnc-hbyc.mohfw.gov.in/documents/hbyc',
  ),
  'kmc': Ref(
    'Ministry of Health',
    'Kangaroo mother care resource material',
    '',
    'https://nhm.gov.in/New-Update-2022-24/CH-Programmes/MNC-&-KMC-Resource-Material/KMC-PPT.pdf',
  ),
  'maa': Ref(
    'Ministry of Health',
    'MAA breastfeeding programme, operational guidelines',
    '2016',
    'https://nhm.hp.gov.in/storage/app/media/Operational_Guidelines-MAA.pdf',
  ),
  'diarrhoea': Ref(
    'Ministry of Health',
    'Stop Diarrhoea campaign: ORS and zinc',
    '2024',
    'https://pib.gov.in/PressReleasePage.aspx?PRID=2028350',
  ),
  'nhmFever': Ref(
    'Ministry of Health',
    'Guidelines on use of syrup paracetamol following vaccinations',
    '',
    'https://nhm.gov.in/New_Updates_2018/NHM_Components/Immunization/Guildelines_for_immunization/Paracetamol_Guidelines.pdf',
  ),
  'iapAcvip': Ref(
    'Indian Academy of Pediatrics',
    'Vaccine recommendations of the advisory committee (ACVIP)',
    '2025',
    'https://doi.org/10.1007/s13312-026-00311-w',
  ),
  'needles': Ref(
    'CDC, United States',
    'Vaccine administration: needle gauge and length',
    '2026',
    'https://www.cdc.gov/vaccines/hcp/admin/downloads/vaccine-administration-needle-length.pdf',
  ),
  'cdcSide': Ref(
    'CDC, United States',
    'Possible side effects from vaccines',
    '2024',
    'https://www.cdc.gov/vaccines/basics/possible-side-effects.html',
  ),
  'cdcTyphoid': Ref(
    'CDC, United States',
    'Typhoid vaccine information',
    '2019',
    'https://www.cdc.gov/vaccines/hcp/current-vis/typhoid.html',
  ),
  'cdcJe': Ref(
    'CDC, United States',
    'Japanese encephalitis vaccine information',
    '2019',
    'https://www.cdc.gov/vaccines/hcp/current-vis/japanese-encephalitis.html',
  ),
  'chop': Ref(
    'Children’s Hospital of Philadelphia',
    'Fever and vaccines',
    '',
    'https://www.chop.edu/vaccine-education-center/vaccine-safety/other-vaccine-safety-concerns/fever-and-vaccines',
  ),
  'priceA': Ref(
    'Medyzen',
    'Printed prices on Tata 1mg',
    'November 2026',
    'https://www.medyzen.in/vaccines',
  ),
  'priceB': Ref(
    'PharmEasy',
    'Vaccine prices',
    'December 2026',
    'https://pharmeasy.in/vaccines/',
  ),
  'priceC': Ref(
    'Babynama',
    'Baby vaccination cost in India',
    'September 2026',
    'https://babynama.com/blog/vaccination/baby-vaccination-cost-india',
  ),
  'priceD': Ref(
    'TinyDose',
    'Baby vaccination cost in India',
    'July 2026',
    'https://alpstack.com/tinydose/blog/baby-vaccination-cost-india-2026-government-vs-private',
  ),
  'priceE': Ref(
    'Tata 1mg',
    'Varilrix vaccine, printed price',
    'December 2026',
    'https://www.1mg.com/drugs/varilrix-vaccine-38084',
  ),
  'priceF': Ref(
    'Tata 1mg and PharmEasy',
    'Adacel vaccine, printed price',
    'December 2026',
    'https://pharmeasy.in/online-medicine-order/adacel-vaccine-85580',
  ),
  'uip': Ref(
    'Ministry of Health',
    'National vaccination schedule',
    '2026',
    'https://static.pib.gov.in/WriteReadData/specificdocs/documents/2026/mar/doc2026320830601.pdf',
  ),
  'hpv': Ref(
    'Ministry of Health',
    'HPV vaccination for girls of 14',
    '2026',
    'https://pib.gov.in/PressReleasePage.aspx?PRID=2233906',
  ),
  'rop': Ref(
    'Indian Pediatrics',
    'Finding and treating eye trouble in babies born early',
    '2016',
    'https://indianpediatrics.net/supplnov2016/S93.pdf',
  ),
  'iucd': Ref(
    'Ministry of Health',
    'Copper-T after childbirth, reference manual',
    '2010',
    'https://nhm.gov.in/images/pdf/programmes/family-planing/guidelines/PPIUCD%20Reference%20Manual.pdf',
  ),
  'asha': Ref(
    'Ministry of Health',
    'Contraceptive choices, ASHA booklet',
    '2017',
    'https://hbnc-hbyc.mohfw.gov.in/assets/document/Asha_Booklet_2017.pdf',
  ),
  'iapVitD': Ref(
    'Indian Academy of Pediatrics',
    'Preventing vitamin D deficiency and rickets',
    '2022',
    'https://indianpediatrics.net/feb2022/142.pdf',
  ),
  'iapSkin': Ref(
    'Indian Academy of Pediatrics',
    'Guidelines for pediatric skin care',
    '2021',
    'https://indianpediatrics.net/feb2021/feb-153-161.htm',
  ),
  'iapFeed': Ref(
    'Indian Academy of Pediatrics',
    'Infant and young child feeding guidelines',
    '2016',
    'https://www.indianpediatrics.net/aug2016/aug-703-713.htm',
  ),
  'iapScreen': Ref(
    'Indian Academy of Pediatrics',
    'Screen time and digital wellness',
    '2022',
    'https://www.indianpediatrics.net/mar2022/235.pdf',
  ),
  'iapParents': Ref(
    'Indian Academy of Pediatrics',
    'Guidelines for parents',
    '',
    'https://iapindia.org/guidelines-for-parents/',
  ),
  'fogsiAnc': Ref(
    'FOGSI',
    'Routine antenatal care for healthy pregnant women',
    '',
    'https://fogsi.org/wp-content/uploads/2024/08/Binder_Routine-Antenatal-Care-for-the-Healthy-Pregnant-Women.pdf',
  ),
  'fogsiVac': Ref(
    'FOGSI',
    'Vaccination in pregnancy',
    '2026',
    'https://www.fogsi.org/wp-content/uploads/2026/05/Fogsi-Vaccination-In-Pregnancy.pdf',
  ),
  'fogsiPost': Ref(
    'FOGSI',
    'Contraception after pregnancy, practical handbook',
    '2024',
    'https://www.fogsi.org/wp-content/uploads/2024/10/practical-handbook-on-post-regnancy.pdf',
  ),
  'mhs': Ref(
    'Ministry of Health',
    'Menstrual hygiene scheme',
    '',
    'https://nhm.gov.in/index1.php?lang=1&level=3&sublinkid=1021&lid=391',
  ),
  'whoBf': Ref(
    'WHO',
    'Breastfeeding: questions and answers',
    '2024',
    'https://www.who.int/news-room/questions-and-answers/item/breastfeeding',
  ),
  'whoAnaemia': Ref(
    'WHO',
    'Anaemia',
    '2025',
    'https://www.who.int/news-room/fact-sheets/detail/anaemia',
  ),
  'whoPcos': Ref(
    'WHO',
    'Polycystic ovary syndrome',
    '2026',
    'https://www.who.int/news-room/fact-sheets/detail/polycystic-ovary-syndrome',
  ),
  'whoMeno': Ref(
    'WHO',
    'Menopause',
    '2024',
    'https://www.who.int/news-room/fact-sheets/detail/menopause',
  ),
  'nhsFood': Ref(
    'NHS, United Kingdom',
    'Foods to avoid in pregnancy',
    '2026',
    'https://www.nhs.uk/pregnancy/keeping-well/foods-to-avoid/',
  ),
  'nhsMove': Ref(
    'NHS, United Kingdom',
    'Exercise in pregnancy',
    '2026',
    'https://www.nhs.uk/pregnancy/keeping-well/exercise/',
  ),
  'nhsSleep': Ref(
    'NHS, United Kingdom',
    'Tiredness and sleep in pregnancy',
    '',
    'https://www.nhs.uk/pregnancy/common-symptoms/tiredness/',
  ),
  // Carried over from the first lessons: named documents without a checked link.
  'rcog57': Ref('RCOG', 'Reduced fetal movements, guideline 57', '', ''),
  'figo': Ref('FIGO', 'What counts as a normal period', '2018', ''),
  'whoFp': Ref('WHO', 'Family planning handbook', '2022', ''),
  'whoBirth': Ref('WHO', 'Care during childbirth', '2018', ''),
  'whoPnc': Ref('WHO', 'Care after birth', '2022', ''),
  'whoFood': Ref('WHO', 'Complementary feeding', '2023', ''),
  'aapSleep': Ref(
    'American Academy of Pediatrics',
    'A parent’s guide to safe sleep',
    '2022',
    'https://www.healthychildren.org/English/ages-stages/baby/sleep/Pages/a-parents-guide-to-safe-sleep.aspx',
  ),
  'niceFever': Ref('NICE, United Kingdom', 'Fever in under fives', '', ''),
  'screening': Ref(
    'Ministry of Health',
    'Screening for common cancers, diabetes and blood pressure',
    '',
    '',
  ),
  'unicef': Ref(
    'UNICEF',
    'Guidance on menstrual health and hygiene',
    '2019',
    '',
  ),
  'cdcCleft': Ref('CDC, United States', 'About cleft lip and palate', '', ''),
  'whoVaccine': Ref('WHO', 'Vaccine safety questions and answers', '', ''),
  'cdcMilk': Ref('CDC, United States', 'Storing breast milk', '', ''),
  'upadhyay': Ref(
    'Upadhyay and others',
    'Depression after birth in India, WHO Bulletin',
    '2017',
    '',
  ),
  ...moreRefs,
  ...extraRefs,
  ...fertilityRefs,
  ...feedingRefs,
  ...iapRefs,
};

/// Things about a person that bring a lesson forward.
///
/// `known` is for a condition only some children or pregnancies have. It is never put in front
/// of a family. They find it in the full list or by searching.
enum Cond { early, highBp, trying, avoiding, loss, many, known }

class Lesson {
  const Lesson(
    this.id,
    this.title,
    this.stage,
    this.points,
    this.when,
    this.sources,
    this.need, {
    this.from,
    this.to,
    this.cond,
  });

  /// `stage` is women, pregnancy, birth, newborn, childhood or development.
  final String id, title, stage, when, need;
  final List<(String, String)> points;

  /// Keys of [refs].
  final List<String> sources;

  /// When it matters most: weeks in pregnancy, days from birth after that.
  final int? from, to;
  final Cond? cond;
}

const _m = 30, _y = 365;

const lessons = <Lesson>[
  Lesson(
    'after-loss',
    'After losing a pregnancy',
    'women',
    [
      (
        'It was not your fault',
        'About one in five pregnancies ends early, often for no reason anyone can find. Work, travel, food or an argument did not cause it.',
      ),
      (
        'What your body does',
        'Bleeding is often heavy for a day or so, then eases over one to two weeks. Use pads, and rest when you can.',
      ),
      (
        'Ask about your blood group',
        'If your group is a negative one, ask your doctor whether you need an injection called anti-D.',
      ),
      (
        'What comes next',
        'A period usually comes in four to six weeks. You could become pregnant before it. Most women who lose one pregnancy go on to have a healthy one.',
      ),
      (
        'Grief has no timetable',
        'Partners grieve too. Tele MANAS, on 14416, is free, at any hour, in many languages.',
      ),
    ],
    'Go to hospital now if a pad is soaked every hour, or with fever, a bad smell, strong pain, or fainting.',
    ['rcogLoss', 'manas'],
    'obgyn',
    cond: Cond.loss,
  ),
  // ---- Periods and women's health -----------------------------------------
  Lesson(
    'normal-period',
    'What is a normal period?',
    'women',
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
    ['figo'],
    'women',
  ),
  Lesson(
    'pads',
    'Pads, cups and cloth',
    'women',
    [
      (
        'Use what suits you',
        'Pads, tampons, a menstrual cup or clean cloth are all fine. None of them affects virginity or having children.',
      ),
      (
        'Change it often',
        'Pads and cloth every 4 to 6 hours. Tampons within 8 hours. Empty a cup at least twice a day.',
      ),
      (
        'Cloth and cups',
        'Wash cloth with soap and dry it in full sun, not hidden away damp. Boil a cup between periods.',
      ),
      (
        'Plain water is enough',
        'Wash outside only. Scented washes and douching cause itching and infection.',
      ),
    ],
    'See a doctor for itching, a bad smell, sores, or a high fever with a rash while using a tampon or cup.',
    ['mhs', 'unicef'],
    'women',
  ),
  Lesson(
    'irregular',
    'Periods that come and go',
    'women',
    [
      (
        'Common, and worth checking',
        'Stress, weight changes, thyroid trouble and polycystic ovaries (PCOS, now also called PMOS) can all change your periods.',
      ),
      (
        'Signs of PCOS',
        'Periods far apart, hair on the chin or chest, and acne that will not go. About 1 in 10 women has it, and most do not know.',
      ),
      (
        'It can be treated',
        'Sleep, movement and food make a real difference, and there are good medicines. Most women with PCOS can have children.',
      ),
      (
        'It is not only about periods',
        'Ask for blood sugar, blood pressure and cholesterol checks too.',
      ),
    ],
    'See a doctor if your periods are often more than 38 days apart, or have stopped for three months.',
    ['whoPcos'],
    'women',
  ),
  Lesson(
    'protection',
    'Ways to avoid pregnancy',
    'women',
    [
      (
        'Fit and forget',
        'A copper-T or hormone coil works for years. Fewer than 1 in 100 women get pregnant in a year. It comes out whenever you want a baby.',
      ),
      (
        'Every day, or every three months',
        'Pills and the three-month injection work well when taken on time. A doctor checks which suits you.',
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
    'Had sex without protection? See a doctor or chemist today. An emergency pill works best straight away, and up to 5 days at most. A copper-T fitted within 5 days works even better.',
    ['asha', 'whoFp'],
    'women',
    cond: Cond.avoiding,
  ),
  Lesson(
    'planning',
    'Getting ready for a baby',
    'women',
    [
      (
        'Folic acid first',
        'Start before you get pregnant. It protects the baby’s brain and spine in the very first weeks. Ask your doctor which one is right for you.',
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
    ['amb', 'nin'],
    'women',
    cond: Cond.trying,
  ),
  Lesson(
    'checks',
    'Checks worth having',
    'women',
    [
      (
        'A cervical screen from 30',
        'It finds changes years before cancer. In India it is offered every 5 years from 30 to 65, free at many government centres.',
      ),
      (
        'The HPV vaccine',
        'It prevents most cervical cancer. Best between 9 and 14, and still useful later. Government (NIS) gives it to girls of 14.',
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
    ['screening', 'hpv'],
    'women',
  ),
  Lesson(
    'low-blood',
    'Tired all the time? Check your blood',
    'women',
    [
      (
        'Very common',
        'More than half of women in India have low blood (anaemia). Heavy periods are a frequent cause.',
      ),
      (
        'How it feels',
        'Tired, dizzy, short of breath on stairs, headaches, cold hands. Many women feel nothing at all.',
      ),
      (
        'A simple blood test tells',
        'Iron is the usual cause, but not the only one. Test first, then treat.',
      ),
      (
        'Food that helps',
        'Greens, dal, ragi, dates, egg or meat, with something sour. Keep tea and coffee away from meals.',
      ),
    ],
    'See a doctor if you are breathless at rest, faint, or bleed heavily every month.',
    ['whoAnaemia', 'amb'],
    'women',
  ),
  Lesson(
    'menopause',
    'When periods are ending',
    'women',
    [
      (
        'Usually between 45 and 55',
        'Periods change for a few years, then stop. A full year without one means menopause.',
      ),
      (
        'What you may notice',
        'Hot flushes, poor sleep, dryness, low mood. There is good treatment for all of them.',
      ),
      (
        'You can still get pregnant',
        'Over 50, use protection until 12 months after your last period. Under 50, for 2 years.',
      ),
      (
        'Look after bones and heart',
        'Walk, lift something heavy twice a week, eat calcium-rich food and check blood pressure.',
      ),
    ],
    'See a doctor for any bleeding after menopause, or if periods stop before 40.',
    ['whoMeno'],
    'women',
  ),

  // ---- Pregnancy ----------------------------------------------------------
  Lesson(
    'visits',
    'Your check-ups, one by one',
    'pregnancy',
    [
      (
        'First visit, as early as you can',
        'Height, weight, blood pressure, a blood count, blood group and a urine test. Sugar, HIV, hepatitis B and syphilis are checked too.',
      ),
      (
        '4 to 6 months',
        'A detailed scan of the baby at 18 to 20 weeks. Iron and calcium tablets, one worm tablet, and the second tetanus injection.',
      ),
      (
        '7 to 8 months',
        'Blood count and urine again, and how the baby is growing. Sugar is tested again after 24 weeks.',
      ),
      (
        'The last month',
        'How the baby is lying, your blood pressure, and your plan for the day. Many doctors see you every week or two.',
      ),
    ],
    'Between visits, do not wait for the next date if something feels wrong. Go the same day.',
    ['icmrAnc', 'fogsiAnc'],
    'obgyn',
    from: 4,
    to: 20,
  ),
  Lesson(
    'schemes',
    'Money help from the government',
    'pregnancy',
    [
      (
        'Free care in a government hospital',
        'The birth, a caesarean, medicines, tests, blood, food and transport cost nothing. A sick baby is covered too. This is called JSSK.',
      ),
      (
        '₹5,000 for a first child',
        'Paid to your bank account in two parts under PMMVY. If your second child is a girl, ₹6,000 is paid after the birth.',
      ),
      (
        'Cash for giving birth in a hospital',
        'JSY pays an amount that depends on your state and on whether you live in a village or a town.',
      ),
      (
        'Register early',
        'Do it in the first months. Keep your Aadhaar, bank details and mother and child card together.',
      ),
    ],
    'Ask your ASHA, ANM or anganwadi worker which of these you can get. Rules and amounts change.',
    ['jssk', 'pmmvy'],
    'obgyn',
    from: 4,
    to: 40,
  ),
  Lesson(
    'nausea',
    'Feeling sick in early pregnancy',
    'pregnancy',
    [
      (
        'It usually settles',
        'Most women feel better by 14 to 16 weeks. It does not harm the baby.',
      ),
      (
        'Small and often',
        'Something dry before you get up. Little meals every 2 or 3 hours. Sip water between meals, not with them.',
      ),
      (
        'Ginger may help',
        'So may cold food, which smells less. Leave out whatever turns your stomach.',
      ),
      (
        'Ask for medicine',
        'There are safe ones. You do not have to suffer through it.',
      ),
    ],
    'Go in if you cannot keep water down for a day, pass very little dark urine, feel faint, or vomit blood.',
    ['icmrAnc'],
    'obgyn',
    from: 5,
    to: 15,
  ),
  Lesson(
    'iron',
    'Iron, folic acid and calcium',
    'pregnancy',
    [
      (
        'Folic acid now, iron from the fourth month',
        'Folic acid protects the brain and spine early on. Iron builds your blood for the birth.',
      ),
      (
        'Iron with water or lemon',
        'Not with milk, tea or coffee. If it upsets you, take it after food or at night.',
      ),
      (
        'Calcium at a different time',
        'Taken together, calcium stops the iron going in. Take calcium with a meal and iron hours apart.',
      ),
      (
        'Black stools are normal',
        'So is mild constipation. Water, fruit and greens help. Do not stop without asking.',
      ),
    ],
    'Tell your doctor if you are breathless, have a racing heart, or cannot take the tablets at all.',
    ['icmrAnc', 'amb'],
    'obgyn',
    from: 10,
    to: 40,
  ),
  Lesson(
    'eating',
    'Eating in pregnancy',
    'pregnancy',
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
        'Alcohol, tobacco in any form, unboiled milk, raw egg or meat, liver, and cut fruit left standing. Keep coffee to a cup or two.',
      ),
    ],
    'See a doctor if you cannot keep food or water down for a day, or if you are losing weight.',
    ['nin', 'nhsFood'],
    'nutrition',
    from: 6,
    to: 36,
  ),
  Lesson(
    'exercise',
    'Moving in pregnancy',
    'pregnancy',
    [
      (
        'It is good for both of you',
        'It lowers the chance of diabetes and high blood pressure, and helps sleep and mood.',
      ),
      (
        'Half an hour, most days',
        'Walking, swimming or pregnancy yoga. If you are new to it, begin with 10 minutes.',
      ),
      (
        'You should be able to talk',
        'If you cannot finish a sentence, slow down. Drink water and stay cool.',
      ),
      (
        'Skip these',
        'Anything with a risk of falling or a knock to the belly. After 16 weeks, do not lie flat on your back for long.',
      ),
    ],
    'Stop and call your doctor for bleeding, leaking water, chest pain, dizziness or painful tightenings. Ask first if your doctor has told you to rest.',
    ['nhsMove', 'icmrAnc'],
    'physio',
    from: 8,
    to: 38,
  ),
  Lesson(
    'mother-vaccines',
    'Vaccines for you, for two',
    'pregnancy',
    [
      (
        'Tetanus and diphtheria (Td)',
        'Government (NIS). Two doses four weeks apart, or one booster if you had them in the last 3 years.',
      ),
      (
        'Whooping cough (Tdap)',
        'One dose between 27 and 36 weeks, in every pregnancy. It protects your baby before the first vaccines.',
      ),
      (
        'Flu',
        'One injection. Flu is much harder on pregnant women, and the protection passes to the baby.',
      ),
      (
        'Not in pregnancy',
        'Live vaccines such as measles, rubella and chickenpox wait until after the birth.',
      ),
    ],
    'Call your doctor for a high fever after any vaccine, or if you were near someone with measles or chickenpox.',
    ['fogsiVac', 'icmrAnc'],
    'obgyn',
    from: 14,
    to: 36,
  ),
  Lesson(
    'scans',
    'Your scans, and what they look for',
    'pregnancy',
    [
      (
        'Early scan',
        'Where the pregnancy is, how many babies, and the best estimate of your due date.',
      ),
      (
        '11 to 13 weeks',
        'A closer look, often with a blood test, for the chance of some conditions. It gives a chance, not an answer.',
      ),
      (
        '18 to 20 weeks',
        'Head to toe: heart, spine, limbs, organs and the placenta. This is the one not to miss.',
      ),
      ('Later, if needed', 'To check growth and the water around the baby.'),
    ],
    'Ask what a result means before you leave. Finding out or telling the sex of the baby is against the law in India.',
    ['icmrAnc', 'fogsiAnc'],
    'scan',
    from: 6,
    to: 21,
  ),
  Lesson(
    'sugar',
    'Sugar in pregnancy',
    'pregnancy',
    [
      (
        'Anyone can get it',
        'You will usually feel nothing, so every woman is tested: at the first visit, and again at 24 to 28 weeks.',
      ),
      (
        'The test',
        'You drink a sweet glucose drink and give blood two hours later.',
      ),
      (
        'If it is high',
        'Smaller meals more often, more dal and vegetables, less polished rice and sweets, and a walk after food. Some women need medicine.',
      ),
      (
        'After the birth',
        'It usually goes away. Get tested again at 6 weeks, then every year.',
      ),
    ],
    'Call your doctor for shaking, sweating or confusion if you take sugar medicine, or if the baby moves less.',
    ['gdm', 'icmrAnc'],
    'obgyn',
    from: 20,
    to: 30,
  ),
  Lesson(
    'pressure',
    'High blood pressure in pregnancy',
    'pregnancy',
    [
      (
        'Know your number',
        '140/90 or more is high. Sit quietly for 5 minutes first, feet flat, arm resting at heart level.',
      ),
      (
        'Why it matters',
        'With protein in the urine it can be pre-eclampsia, which is dangerous for both of you and can come on fast.',
      ),
      (
        'It can be treated',
        'There are medicines that are safe in pregnancy. Do not stop them because you feel well.',
      ),
    ],
    'Go to hospital now for 160/110 or more, a bad headache, flashing lights or blurred sight, pain under the ribs, sudden swelling of the face, or a fit.',
    ['icmrAnc', 'fogsiAnc'],
    'obgyn',
    from: 20,
    to: 42,
    cond: Cond.highBp,
  ),
  Lesson(
    'movements',
    'Your baby’s movements',
    'pregnancy',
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
    ['rcog57', 'icmrAnc'],
    'obgyn',
    from: 24,
    to: 42,
  ),
  Lesson(
    'sleep-side',
    'Sleeping well, on your side',
    'pregnancy',
    [
      (
        'From 28 weeks, go to sleep on your side',
        'Left or right, both are fine. Falling asleep on your back is linked to a higher chance of losing the baby.',
      ),
      (
        'Woke up on your back?',
        'Do not worry. Just turn over and go back to sleep.',
      ),
      (
        'Get comfortable',
        'A pillow behind your back and one between your knees. A light, early dinner helps heartburn.',
      ),
    ],
    'Tell your doctor about loud snoring with gasping, or itching all over, mostly on palms and soles.',
    ['nhsSleep', 'icmrAnc'],
    'obgyn',
    from: 26,
    to: 41,
  ),
  Lesson(
    'ready',
    'Getting ready for the day',
    'pregnancy',
    [
      (
        'Where, and how you will get there',
        'Choose the hospital. Save the driver’s number and 108. Work out the way at night, too.',
      ),
      (
        'Who comes with you',
        'One person to stay beside you, and one to look after things at home.',
      ),
      (
        'Papers and blood',
        'Keep your records, ID and insurance in the bag. Know your blood group and who could donate.',
      ),
      ('Pack by 34 weeks', 'The hospital bag list in Track has everything.'),
    ],
    'If you live more than an hour away, ask your doctor about staying closer near your date.',
    ['icmrAnc'],
    'obgyn',
    from: 30,
    to: 40,
  ),
  Lesson(
    'labour',
    'How to tell labour has started',
    'pregnancy',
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
    ['whoBirth', 'icmrAnc'],
    'obgyn',
    from: 34,
    to: 42,
  ),
  Lesson(
    'warning',
    'Signs that cannot wait',
    'pregnancy',
    [
      ('Bleeding or leaking water', 'Any amount, at any week.'),
      (
        'Bad headache, blurred sight or a fit',
        'These can be signs of dangerously high blood pressure.',
      ),
      (
        'Fever, burning urine or vomiting that will not stop',
        'Infections can start labour early.',
      ),
      ('Itching all over', 'It can mean the liver needs checking.'),
      ('Baby moving less, after 28 weeks', 'Do not wait for tomorrow.'),
    ],
    'Call 108 or go to the nearest hospital with a labour ward. Do not wait for your own doctor to be free.',
    ['icmrAnc'],
    'obgyn',
    from: 4,
    to: 42,
  ),

  // ---- After birth, for the mother ----------------------------------------
  Lesson(
    'recovery',
    'Recovering from birth',
    'birth',
    [
      (
        'Bleeding fades over weeks',
        'Bright red at first, then pink, then pale. It can last up to six weeks.',
      ),
      (
        'Eat and drink normally',
        'Dal, vegetables, fruit, egg and plenty of water. Avoiding foods slows healing. Keep taking iron and calcium.',
      ),
      (
        'Move a little each day',
        'Short walks lower the risk of clots. Start pelvic floor squeezes when it feels comfortable.',
      ),
    ],
    'Go in if you soak a pad in an hour, or have fever, a bad headache, chest pain or one swollen leg.',
    ['whoPnc', 'amb'],
    'nurse',
    from: 0,
    to: 42,
  ),
  Lesson(
    'caesarean',
    'After a caesarean',
    'birth',
    [
      (
        'Up and walking within a day',
        'Slowly, with help. It prevents clots and gets your tummy working.',
      ),
      (
        'Keep the cut clean and dry',
        'A daily bath is fine once your doctor says so. Pat dry. Loose cotton, nothing tight on the line.',
      ),
      (
        'Lift nothing heavier than your baby',
        'For six weeks. Roll to your side before you sit up.',
      ),
      (
        'You can breastfeed straight away',
        'Lying on your side, or with the baby tucked under your arm, keeps weight off the cut.',
      ),
    ],
    'Go in for fever, a cut that is red, open, wet or smells, heavy bleeding, or a painful swollen leg.',
    ['whoPnc'],
    'obgyn',
    from: 0,
    to: 45,
  ),
  Lesson(
    'breasts',
    'Full or blocked breasts',
    'birth',
    [
      (
        'Full and hard',
        'Feed often. Press out a little milk first so the baby can hold on. Warm cloth before, cool cloth after.',
      ),
      (
        'A tender lump',
        'Keep feeding from that side and stroke gently towards the nipple. The milk is safe.',
      ),
      ('Rest and drink', 'Loose clothes and sleep help as much as anything.'),
    ],
    'See a doctor the same day for a red, hot, painful area with fever or shivering.',
    ['maa', 'iapFeed', 'iap039'],
    'lactation',
    from: 0,
    to: 60,
  ),
  Lesson(
    'mood',
    'Feeling low after birth',
    'birth',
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
    ['whoPnc', 'upadhyay'],
    'counsellor',
    from: 3,
    to: 300,
  ),
  Lesson(
    'after-protection',
    'Avoiding pregnancy after a baby',
    'birth',
    [
      (
        'You can get pregnant before a period',
        'Sometimes within weeks of the birth. Plan before you leave the hospital.',
      ),
      (
        'Copper-T at the birth',
        'It can be placed within 48 hours, even after a caesarean, and does not affect milk.',
      ),
      (
        'Safe while breastfeeding',
        'Condoms, copper-T, and some pills and injections. The usual combined pill waits until your baby is older.',
      ),
      (
        'Give your body time',
        'Two years between a birth and the next pregnancy is safer for you and both children.',
      ),
    ],
    'See a doctor if you had sex without protection, or if you have strong pain or fever after a copper-T.',
    ['fogsiPost', 'iucd', 'asha'],
    'women',
    from: 0,
    to: 180,
  ),

  // ---- Newborn ------------------------------------------------------------
  Lesson(
    'first-feed',
    'The first days of breastfeeding',
    'newborn',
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
        'Watch for early hunger signs',
        'Licking lips, turning the head, hands to the mouth. Crying is a late sign.',
      ),
      (
        'Only breast milk for 6 months',
        'No water, honey, ghutti or gripe water. Vitamin D drops, ORS or medicine from your doctor are fine.',
      ),
    ],
    'Ask for help if there are fewer than 6 wet nappies a day after day 5, or if your baby is too sleepy to feed.',
    ['iapFeed', 'whoBf', 'maa'],
    'lactation',
    from: 0,
    to: 14,
  ),
  Lesson(
    'latch',
    'Holding and latching, step by step',
    'newborn',
    [
      (
        'Bring the baby to you',
        'Sit back and get comfortable. Tummy to tummy, with ear, shoulder and hip in one line. Support the whole body.',
      ),
      (
        'Nose to nipple, then wait',
        'Let the mouth open wide like a yawn, then bring the baby in quickly, chin first.',
      ),
      (
        'What a good latch looks like',
        'Mouth wide open, lower lip turned out, chin touching the breast, and more of the dark area seen above than below.',
      ),
      (
        'What it feels like',
        'A pull, not a pinch. You will hear slow swallows. If it hurts, slide a clean finger into the corner of the mouth and start again.',
      ),
    ],
    'See a breastfeeding helper if it still hurts after the first few seconds, or your nipples are cracked or bleeding.',
    ['maa', 'iapFeed', 'iap039'],
    'lactation',
    from: 0,
    to: 30,
  ),
  Lesson(
    'enough-milk',
    'Is my baby getting enough milk?',
    'newborn',
    [
      (
        'Count wet nappies',
        '6 or more a day after the fifth day, with pale urine, means enough milk is going in.',
      ),
      (
        'Watch the weight',
        'Babies lose a little at first and are back to birth weight by about 2 weeks.',
      ),
      (
        'These do not mean low milk',
        'Soft breasts, feeding often, a fussy evening, or not being able to express much.',
      ),
      (
        'More feeding makes more milk',
        'Feed on demand, and at night too. Bottles and top-ups lower your supply.',
      ),
    ],
    'See a doctor if wet nappies are few, urine is dark, your baby is hard to wake, or is not back to birth weight by 2 weeks.',
    ['whoBf', 'iapFeed', 'iap039'],
    'lactation',
    from: 3,
    to: 120,
  ),
  Lesson(
    'express',
    'Expressing and storing milk',
    'newborn',
    [
      (
        'By hand is enough',
        'Wash hands. Thumb and fingers either side of the dark area, press back towards the chest, squeeze, release. Move around.',
      ),
      (
        'Keep it cool and clean',
        'A clean, covered steel or glass container. Up to 4 hours in a cool room, sooner in a hot one. In the fridge, use it within 24 hours, or 4 days at most if the power never goes.',
      ),
      (
        'Warm it gently',
        'Stand it in warm water. Do not boil it or use a microwave. Throw away what is left after a feed.',
      ),
      (
        'Give it by cup or spoon',
        'A small cup or paladai is safer than a bottle, and easy to clean.',
      ),
    ],
    'Ask your doctor before storing milk for a baby who was born early or is unwell. The times are shorter.',
    ['maa', 'cdcMilk', 'iapFeed', 'iap039'],
    'lactation',
    from: 14,
    to: 270,
  ),
  Lesson(
    'vitamin-d',
    'Vitamin D drops',
    'newborn',
    [
      (
        'Every baby, from the first days',
        'Breast milk is the best food there is, but it has very little vitamin D. Babies need drops every day until the first birthday.',
      ),
      (
        'It builds strong bones',
        'Without it, legs can bow and walking comes late. This is called rickets.',
      ),
      (
        'Check the bottle every time',
        'Brands differ in strength, so the same number of drops can be too much from another bottle. Ask your doctor how much of yours to give.',
      ),
      (
        'How to give it',
        'Drop it slowly inside the cheek, or on a clean spoon. Same time each day. Set a reminder here.',
      ),
      (
        'Sunlight is not a replacement',
        'A young baby’s skin burns easily. After one year, food and outdoor play usually give enough.',
      ),
    ],
    'Call your doctor if you gave much more than advised, or your baby is vomiting, very thirsty or constipated.',
    ['iapVitD', 'iapFeed'],
    'paediatrician',
    from: 0,
    to: _y,
  ),
  Lesson(
    'nappies',
    'Nappies: changing, and avoiding a rash',
    'newborn',
    [
      (
        'Change often',
        'About every 2 hours in a newborn, every 3 to 4 hours later, and at once after a stool.',
      ),
      (
        'Clean gently, front to back',
        'Cotton or soft cloth with lukewarm water. Pat dry, do not rub. If you use wipes, choose ones without perfume or alcohol.',
      ),
      (
        'Cloth is a good choice',
        'Wash in warm water and dry in full sun. Fold the nappy below the cord stump. Disposable ones are fine for nights and travel.',
      ),
      (
        'Let the skin breathe',
        'Some time without a nappy every day. No powder in the folds.',
      ),
      (
        'If it turns red',
        'Change more often and put on a thick layer of zinc oxide or plain petroleum jelly each time.',
      ),
    ],
    'See a doctor if the rash lasts more than 3 days, has blisters, pus or bright red patches with spots around, or your baby has fever.',
    ['iapSkin', 'iapParents'],
    'paediatrician',
    from: 0,
    to: 2 * _y,
  ),
  Lesson(
    'bath',
    'Bathing your baby',
    'newborn',
    [
      (
        'Sponge first, tub later',
        'Wait a day, then wipe with a soft, damp cloth until the cord falls off and the navel is dry. After that, use the tub. Ask first if your baby is small or early.',
      ),
      (
        'Warm room, warm water',
        'Test it with your wrist or elbow. 5 to 10 minutes is plenty, and 2 or 3 times a week is enough in cold weather.',
      ),
      (
        'Have everything ready',
        'Towel, clothes and nappy within reach. One hand always on the baby. Never leave, even for a moment.',
      ),
      (
        'Very little soap',
        'A mild, unscented baby cleanser if you need one. No dettol, besan or bubble bath. Pat dry, folds too.',
      ),
    ],
    'See a doctor for a red or peeling patch that spreads, blisters, or pus.',
    ['iapSkin'],
    'paediatrician',
    from: 0,
    to: 120,
  ),
  Lesson(
    'cord',
    'Looking after the cord',
    'newborn',
    [
      (
        'Clean, dry and nothing on it',
        'No oil, powder, ash, turmeric or ghee. It dries and falls off on its own, usually in 1 to 2 weeks.',
      ),
      (
        'If it gets dirty',
        'Wash with clean lukewarm water and dry it well. Clean hands before and after.',
      ),
      (
        'Leave it open to the air',
        'Fold the nappy below it. No binders or bandages.',
      ),
    ],
    'Go the same day if the skin around it is red, it smells, has pus or keeps bleeding, or it is still there after 3 weeks.',
    ['iapSkin', 'hbnc'],
    'paediatrician',
    from: 0,
    to: 21,
  ),
  Lesson(
    'warmth',
    'Keeping warm, skin to skin',
    'newborn',
    [
      (
        'The warmest place is your chest',
        'Baby in only a nappy and cap, upright between your breasts, covered with a cloth. Fathers and grandparents can do it too.',
      ),
      (
        'One layer more than you',
        'In cool weather add a cap and socks. In summer, light cotton is enough.',
      ),
      (
        'Feel the tummy and the feet',
        'Both warm is right. Warm tummy with cold feet means add a layer. Hot and sweaty means take one off.',
      ),
    ],
    'Go now if your baby feels cold and does not warm up with skin to skin, or feels hot and is not feeding.',
    ['kmc', 'hbnc'],
    'paediatrician',
    from: 0,
    to: 45,
  ),
  Lesson(
    'early-baby',
    'Babies born early or small',
    'newborn',
    [
      (
        'Kangaroo care, many hours a day',
        'Skin to skin on your chest keeps the baby warm, helps weight gain and lowers infections. Go on with it at home. Wipe, do not bathe, until your baby is 2.5 kg.',
      ),
      (
        'Your milk matters even more',
        'If the baby cannot suck yet, express often and give it by cup, spoon or tube as the nurses show you.',
      ),
      (
        'One eye check that cannot wait',
        'Born before 34 weeks or under 2 kg? The eyes must be checked within 30 days of birth, sooner if born before 28 weeks. It prevents blindness.',
      ),
      (
        'Extra drops',
        'Iron from about a month, and vitamin D. Your doctor will tell you how much.',
      ),
      (
        'Count from the due date',
        'Judge smiling, sitting and growth by the corrected age until 2 years. Vaccines go by the real birthday.',
      ),
    ],
    'Go now if your baby stops breathing for a moment, turns blue, feeds less, feels cold or is very sleepy.',
    ['rop', 'kmc', 'iapFeed', 'iap051'],
    'neonatologist',
    from: 0,
    to: 120,
    cond: Cond.early,
  ),
  Lesson(
    'jaundice',
    'Yellow skin in newborns',
    'newborn',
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
      ('Keep feeding', 'Often, day and night. It helps the yellow leave.'),
    ],
    'Go today if your baby is yellow in the first 24 hours, has yellow palms or soles, pale stools or dark urine, feeds poorly or is very sleepy.',
    ['icmrJaundice', 'jaundiceBaby', 'iap053'],
    'paediatrician',
    from: 0,
    to: 21,
  ),
  Lesson(
    'safe-sleep',
    'Safe sleep',
    'newborn',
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
      (
        'Warm, not hot',
        'One layer more than you are wearing is enough. Sweating, flushed skin or a hot chest means too warm. Keep the face uncovered.',
      ),
      (
        'Asleep in a car seat, swing or sling?',
        'Move your baby to a flat, firm bed, on the back, as soon as you can.',
      ),
    ],
    'Call 108 if your baby is blue, limp or not breathing normally.',
    ['aapSleep', 'iapParents'],
    'paediatrician',
    from: 0,
    to: _y,
  ),
  Lesson(
    'crying',
    'When the crying will not stop',
    'newborn',
    [
      (
        'It peaks at 6 weeks',
        'Many healthy babies cry for 2 or 3 hours a day. It eases by 3 to 4 months.',
      ),
      (
        'Go through the list',
        'Hungry, wet, hot, cold, tired? Then hold close, rock, sing or walk.',
      ),
      (
        'If you feel at breaking point',
        'Put your baby down safely on the back, close the door and breathe for 5 minutes. Never shake a baby.',
      ),
    ],
    'Go in for a high or weak cry, fever, green vomit, a hard belly, blood in the stool, or not feeding.',
    ['iapParents', 'icmrTriage'],
    'paediatrician',
    from: 14,
    to: 120,
  ),
  Lesson(
    'first-tests',
    'Tests worth asking for in the first weeks',
    'newborn',
    [
      (
        'Hearing',
        'A quick, painless test, ideally before you go home and always by one month. Early help means your child can learn to talk.',
      ),
      (
        'A heel-prick blood test',
        'After 2 days. It looks for a slow thyroid and other hidden problems that are treatable if found early.',
      ),
      (
        'Oxygen level',
        'A light on the hand and foot, after 24 hours. It can pick up some heart problems.',
      ),
      (
        'Head to toe',
        'Eyes, heart, hips, spine and private parts, by a doctor, before you leave.',
      ),
    ],
    'Missed one? Ask at the next visit. It is late, but not too late.',
    ['iapParents'],
    'paediatrician',
    from: 0,
    to: 45,
  ),
  Lesson(
    'massage',
    'Oil massage',
    'newborn',
    [
      (
        'Gentle is the point',
        'Babies enjoy it and sleep better. Light strokes, warm room, short nails, no jewellery.',
      ),
      (
        'Which oil',
        'Coconut, sunflower or plain mineral oil. Mustard and olive oil can harm a baby’s skin.',
      ),
      (
        'When',
        'An hour or two after a feed. Before the bath in summer, after it in winter.',
      ),
      (
        'Leave these out',
        'No oil in the nose, ears or on the cord. No pressing the head, nose or breasts into shape.',
      ),
    ],
    'Stop and see a doctor if a rash appears. Ask first if your baby was born early.',
    ['iapSkin'],
    'paediatrician',
    from: 7,
    to: 240,
  ),

  // ---- Growing child ------------------------------------------------------
  Lesson(
    'after-vaccine',
    'After a vaccine',
    'childhood',
    [
      (
        'Wait 30 minutes at the clinic',
        'Serious reactions are very rare and happen early, where they can be treated.',
      ),
      (
        'What is normal',
        'A mild fever, a sore or slightly swollen leg, and a cranky day or two.',
      ),
      (
        'What helps',
        'Extra feeds and cuddles, and a cool cloth on the spot. No rubbing, no oil. Fever medicine only if fever comes, never before the vaccine.',
      ),
      (
        'Mild cold? Still go',
        'A runny nose or low fever is no reason to miss a date. Missed doses can be caught up.',
      ),
    ],
    'Go in for trouble breathing, swelling of the face, a fit, crying for more than 3 hours, or fever beyond 2 days.',
    ['nhmFever', 'uip', 'iapParents', 'iap012'],
    'paediatrician',
    from: 0,
    to: 2 * _y,
  ),
  Lesson(
    'play-baby',
    'Playing with your baby',
    'childhood',
    [
      (
        'You are the best toy',
        'Hold your baby close, talk, sing, and copy the sounds that come back.',
      ),
      (
        'Safe things from the kitchen',
        'Steel cups, a spoon, a bright cloth. Nothing smaller than a lemon.',
      ),
      (
        'Look at books together',
        'Point, name and turn pages, even before the first word.',
      ),
      ('No walkers', 'They cause falls and burns, and do not help walking.'),
    ],
    'Ask for a check if your baby does not smile by 2 months or hold the head by 4 months.',
    ['hbyc', 'iapParents'],
    'development',
    from: 21,
    to: 270,
  ),
  Lesson(
    'solids',
    'Starting solid food',
    'childhood',
    [
      (
        'At 6 months',
        'When your baby sits with support, holds the head steady and shows interest in food. Breast milk goes on alongside.',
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
    ['iapFeed', 'whoFood', 'nin'],
    'nutrition',
    from: 5 * _m,
    to: 9 * _m,
  ),
  Lesson(
    'how-much',
    'How much, how often?',
    'childhood',
    [
      (
        '6 to 8 months',
        '2 or 3 small meals a day, a few spoons each, well mashed.',
      ),
      (
        '9 to 11 months',
        '3 or 4 meals, about half a katori, with soft lumps and pieces to pick up.',
      ),
      (
        '1 to 2 years',
        '3 or 4 meals, close to a full katori, plus a snack or two. Family food, cut small.',
      ),
      (
        'You choose what, your child chooses how much',
        'Sit together, own plate, no screen, no forcing. Wash everyone’s hands first.',
      ),
    ],
    'See a doctor if your child refuses most food for a week, or the growth line goes flat or falls.',
    ['iapFeed'],
    'nutrition',
    from: 6 * _m,
    to: 2 * _y,
  ),
  Lesson(
    'iron-child',
    'Iron syrup and worm tablets',
    'childhood',
    [
      (
        'Iron from 6 months',
        'Milk alone no longer gives enough. The government gives a syrup twice a week, free, up to 5 years. Your ASHA or Anganwadi has it.',
      ),
      (
        'Food first, too',
        'Dal, greens, ragi, egg, meat, with something sour. More than 2 cups (500 mL) of milk a day crowds iron out.',
      ),
      (
        'Worm tablets from 1 year',
        'Twice a year, on National Deworming Day. They are free and safe.',
      ),
      (
        'Vitamin A from 9 months',
        'Drops with the measles vaccine, then every 6 months up to 5 years.',
      ),
    ],
    'See a doctor if your child looks pale, tires easily, or eats mud or chalk.',
    ['amb', 'hbyc', 'iap069'],
    'paediatrician',
    from: 6 * _m,
    to: 5 * _y,
  ),
  Lesson(
    'loose-stools',
    'Loose motions: ORS and zinc',
    'childhood',
    [
      (
        'Start ORS at once',
        'One packet in one litre of clean water. Small sips after every loose stool. Throw it away after 24 hours.',
      ),
      (
        'Zinc for 14 days',
        'Even if the stools stop early. It makes this one shorter and the next one less likely. The health centre gives it free, and will tell you how much.',
      ),
      (
        'Keep feeding',
        'Breast milk, khichdi, curd, banana. Food helps the gut heal.',
      ),
      (
        'Do not give',
        'Medicines to stop the motions, leftover antibiotics, cola or packaged juice.',
      ),
    ],
    'Go now for blood in the stool, sunken eyes, no urine for 6 to 8 hours, vomiting everything, or a very sleepy child.',
    ['diarrhoea', 'hbyc', 'iap062'],
    'paediatrician',
    from: 2 * _m,
    to: 5 * _y,
  ),
  Lesson(
    'fever',
    'Fever in children',
    'childhood',
    [
      (
        'How the child looks matters more than the number',
        'A child who drinks, plays between bouts and passes urine as usual is most likely coping.',
      ),
      (
        'Measure it, do not guess',
        'A warm forehead can mislead you. Hold a digital thermometer in the armpit. 38 °C (100.4 °F) or more is a fever, and the armpit reads a little low.',
      ),
      (
        'Small sips and light clothes',
        'Offer drinks, breast milk or light food often. Do not wrap the child up. No ice, cold water or alcohol on the skin.',
      ),
      (
        'Medicine is for comfort',
        'It need not bring the number down to normal. The right amount depends on weight, so ask your doctor. Do not use what was given to a brother or sister.',
      ),
      (
        'Most fevers need no antibiotic',
        'Viruses cause most of them, and antibiotics do not work on viruses. Your doctor will say if this one is different.',
      ),
    ],
    'See a doctor today for any fever under 3 months (37.5 °C or more under the arm), above 40 °C (104 °F), or beyond 3 days. Go now if the child is drowsy, breathing fast, stiff in the neck, vomiting everything or not drinking.',
    ['iapParents', 'niceFever', 'iap030'],
    'paediatrician',
    from: 0,
    to: 12 * _y,
  ),
  Lesson(
    'cough',
    'Coughs and colds',
    'childhood',
    [
      (
        'Most are viruses',
        '6 to 8 a year is normal in small children. Antibiotics do not help.',
      ),
      (
        'What helps',
        'Warm drinks, salt-water nose drops, rest, and honey in warm water, but only after the first birthday.',
      ),
      (
        'No cough syrup for little ones',
        'They do not work, and some have been dangerous. Never give one without a doctor.',
      ),
    ],
    'Go now for fast breathing, ribs pulling in, a wheeze, blue lips, or a child who cannot drink.',
    ['iapParents', 'hbyc'],
    'paediatrician',
    from: 0,
    to: 6 * _y,
  ),
  Lesson(
    'teeth',
    'Looking after milk teeth',
    'childhood',
    [
      (
        'From the first tooth',
        'Brush twice a day. Fluoride toothpaste the size of a rice grain, and a pea from 3 years.',
      ),
      ('Help until about 7', 'Small hands miss the back teeth.'),
      (
        'Last thing at night',
        'After brushing, only water. No milk or juice in bed.',
      ),
      ('First dentist visit', 'By the first birthday, then every 6 months.'),
    ],
    'See a dentist for brown or white spots, pain, a swollen gum, or no tooth by 18 months.',
    ['iapTeeth', 'nhsTeeth', 'iapParents'],
    'paediatrician',
    from: 5 * _m,
    to: 7 * _y,
  ),
  Lesson(
    'talking',
    'Helping your child talk',
    'childhood',
    [
      (
        'Talk through the day',
        'Name what you see and do. Your home language is the right language, and two or three are fine.',
      ),
      (
        'Wait for the reply',
        'Count to five in your head. A sound or a point is a reply.',
      ),
      (
        'Books, songs and stories',
        'The same one again is good. Let your child turn the page.',
      ),
    ],
    'Ask for a check if there is no babble or pointing by 12 months, no words by 18 months, or no two-word phrases by 2 years, or if your child loses words.',
    ['iapParents', 'hbyc'],
    'development',
    from: 8 * _m,
    to: 3 * _y,
  ),
  Lesson(
    'screens',
    'Screens',
    'childhood',
    [
      ('Under 2', 'None, except a video call with family.'),
      ('2 to 5', 'Up to an hour a day, sitting with you. Less is better.'),
      ('5 to 10', 'Under 2 hours, after play, sleep, study and family time.'),
      (
        'Make it easy',
        'No phones at meals or in the bedroom, and off an hour before sleep. That goes for grown-ups too.',
      ),
    ],
    'Ask for help if your child cannot stop, sleeps badly, or talks and plays less than before.',
    ['iapScreen', 'iap005'],
    'development',
    from: 6 * _m,
    to: 10 * _y,
  ),
  Lesson(
    'home-safe',
    'A safer home',
    'childhood',
    [
      (
        'Kitchen and hot things',
        'Handles turned in, tea out of reach, no cooking on the floor near a crawler.',
      ),
      (
        'Water',
        'Empty every bucket. A child can drown in a few inches, in silence.',
      ),
      (
        'Lock it away',
        'Medicines, phenyl, kerosene, button batteries and magnets. Never in drink bottles.',
      ),
      (
        'On the road',
        'A child seat in the car, and a child helmet on a two-wheeler.',
      ),
    ],
    'Swallowed something, or a bad burn or fall? Cool a burn under running water for 20 minutes, do not make a child vomit, and call 108.',
    ['hbyc', 'iapParents'],
    'paediatrician',
    from: 5 * _m,
    to: 6 * _y,
  ),
  Lesson(
    'fussy',
    'The fussy eater',
    'childhood',
    [
      (
        'Growth slows after one',
        'So does hunger. A child who is playing and growing is eating enough.',
      ),
      (
        'Offer it again',
        'It can take ten tries to like something new. One familiar food on every plate.',
      ),
      (
        'Set times, no grazing',
        'Three meals and two snacks. Milk no more than two cups a day.',
      ),
      (
        'No tonics needed',
        'Appetite syrups and health drinks are mostly sugar.',
      ),
    ],
    'See a doctor for weight loss, choking or gagging on most foods, or only a handful of foods for months.',
    ['iapFeed', 'nin'],
    'nutrition',
    from: 14 * _m,
    to: 7 * _y,
  ),
  Lesson(
    'potty',
    'Leaving nappies behind',
    'childhood',
    [
      (
        'Watch the child, not the calendar',
        'Usually between 2 and 3: dry for two hours, tells you when wet, can pull clothes down.',
      ),
      (
        'Make it a routine',
        'After waking and after meals, a few minutes, feet supported.',
      ),
      (
        'Praise the try',
        'Accidents are part of it. Scolding slows it down. Nights come much later.',
      ),
    ],
    'See a doctor for hard or painful stools, pain on passing urine, or wetting that starts again after months of being dry.',
    ['iapParents'],
    'paediatrician',
    from: 20 * _m,
    to: 4 * _y,
  ),

  // ---- Older children ------------------------------------------------------
  Lesson(
    'first-period',
    'Before the first period',
    'development',
    [
      (
        'Talk early',
        'It usually comes between 10 and 15, about two years after breasts begin. Better heard from you first.',
      ),
      (
        'It is healthy, not dirty',
        'She can cook, pray, bathe, swim and play sport.',
      ),
      ('Pack a small pouch', 'Two pads and spare underwear in the school bag.'),
      (
        'Uneven at first',
        'Periods can come and go for a year or two before they settle.',
      ),
    ],
    'See a doctor if there is no period by 15, pain that stops her going to school, or very heavy bleeding.',
    ['figo', 'iapParents'],
    'women',
    from: 9 * _y,
    to: 15 * _y,
  ),
  Lesson(
    'hpv',
    'The HPV vaccine',
    'development',
    [
      (
        'It prevents cancer',
        'It stops the virus that causes most cancer of the cervix.',
      ),
      (
        'Government (NIS), for girls of 14',
        'One dose, at government centres. Private clinics give it from 9 years, to boys too.',
      ),
      (
        'It works best early',
        'Long before anyone is at risk. It has no effect on periods or having children.',
      ),
    ],
    'Tell the clinic about any earlier vaccine allergy. Sit for 15 minutes afterwards, as some teenagers faint.',
    ['hpv', 'uip'],
    'paediatrician',
    from: 9 * _y,
    to: 16 * _y,
  ),
  Lesson(
    'teen',
    'Staying close through the teens',
    'development',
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
    ['iapParents', 'iapScreen', 'iap026'],
    'counsellor',
    from: 10 * _y,
    to: 19 * _y,
  ),
  ...moreLessons,
  ...extraLessons,
  ...fertilityLessons,
  ...feedingLessons,
  ...iapLessons,
];

Lesson? lesson(String id) => lessons.where((l) => l.id == id).firstOrNull;

/// The lessons that matter for this person now, most pressing first.
List<Lesson> lessonsFor(Store s, Member m) {
  final now = s.now;
  final on = <Cond>{
    if (m.isChild && (m.pretermWeeks ?? 40) < 37) Cond.early,
    if (m.isPregnant && m.babies > 1) Cond.many,
    if (s.measures
            .where((x) => x.memberId == m.id && x.kind == 'bp')
            .fold<Measure?>(
              null,
              (a, b) => a == null || b.at.isAfter(a.at) ? b : a,
            )
        case final x? when x.value >= 140 || (x.value2 ?? 0) >= 90)
      Cond.highBp,
  };
  final List<String> stages;
  int? at;
  if (m.isPregnant) {
    stages = const ['pregnancy'];
    at = Pregnancy.weeksAt(m.edd!, now);
  } else if (cyclic(m, now)) {
    stages = const ['women'];
    final goal = Cycle.of(s.measures, m, now).goal;
    if (goal == CycleGoal.baby) on.add(Cond.trying);
    if (goal == CycleGoal.avoid) on.add(Cond.avoiding);
    if (s.grieving(m)) on.add(Cond.loss);
  } else if (m.isChild) {
    stages = const ['newborn', 'childhood', 'development'];
    at = m.dob == null ? null : daysBetween(m.dob!, now);
  } else {
    stages = const ['birth'];
    at = m.birthDate == null ? null : daysBetween(m.birthDate!, now);
  }
  bool fits(Lesson l) {
    if (!stages.contains(l.stage)) return false;
    if (l.cond == Cond.known) return false;
    if (l.cond == Cond.early && !on.contains(Cond.early)) return false;
    if (l.cond == Cond.loss && !on.contains(Cond.loss)) return false;
    if (l.cond == Cond.many && !on.contains(Cond.many)) return false;
    if (l.id == 'first-period' && m.sex == Sex.boy) return false;
    if (m.sex == Sex.girl && l.id == 'boys-care') return false;
    // Not what a woman who hopes for a baby, or has just lost one, should meet
    // on her own page. Search and the full list still have them.
    if ((on.contains(Cond.loss) || on.contains(Cond.trying)) &&
        const {'abortion', 'family-complete'}.contains(l.id)) {
      return false;
    }
    if (at == null || l.from == null) return true;
    return at >= l.from! && at <= l.to!;
  }

  // What applies for a short time comes before what applies for years.
  int rank(Lesson l) => l.cond != null && on.contains(l.cond)
      ? -1
      : (l.to == null ? 1 << 20 : l.to! - l.from!);
  final list = lessons.where(fits).toList();
  final order = {for (final (i, l) in list.indexed) l.id: i};
  return list..sort((a, b) {
    final d = rank(a).compareTo(rank(b));
    return d != 0 ? d : order[a.id]!.compareTo(order[b.id]!);
  });
}
