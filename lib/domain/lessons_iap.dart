// Written in our own words from the Indian Academy of Pediatrics' guidelines
// for parents. Each lesson links the chapter it comes from.
import 'lessons.dart';

const iapRefs = <String, Ref>{
  'iap006': Ref(
    'Indian Academy of Pediatrics',
    'Choosing a school, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-006-Selecting-the-School-IAP-Parental-Guideline-02122021.pdf',
  ),
  'iap008': Ref(
    'Indian Academy of Pediatrics',
    'Early childhood development, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-008ECD-Early-Childhood-Development.pdf',
  ),
  'iap021': Ref(
    'Indian Academy of Pediatrics',
    'Care of a child with intellectual disability, for parents',
    '2021',
    'https://iapindia.org/pdf/0409-Ch-021-IAP-Parental-Guideline-Intellectual-Disability.pdf',
  ),
  'iap022': Ref(
    'Indian Academy of Pediatrics',
    'How my child grows, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-22-IAP-Parental-Guide-for-How-My-Child-Grows.pdf',
  ),
  'iap023': Ref(
    'Indian Academy of Pediatrics',
    'Normal development and when to worry, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-023-IAP-Parental-Guideline-Normal-Development.pdf',
  ),
  'iap034': Ref(
    'Indian Academy of Pediatrics',
    'Suspecting a serious bacterial illness, for parents',
    '2021',
    'https://iapindia.org/pdf/IAP-Parental-Guideline-Suspecting-a-Serious-Bacterial-Illness.pdf',
  ),
  'iap036': Ref(
    'Indian Academy of Pediatrics',
    'Care of a child with HIV, for parents',
    '2021',
    'https://iapindia.org/pdf/2308-Guideline-for-Care-of-a-Child-with-HIV-Child-Born-to-HIV.pdf',
  ),
  'iap037': Ref(
    'Indian Academy of Pediatrics',
    'Care of a child with immune deficiency, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-037-Immune-Deficiency-IAP-Parental-Guideline-13122021.pdf',
  ),
  'iap041': Ref(
    'Indian Academy of Pediatrics',
    'Vitamins and minerals, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-041-Vitamins-and-Minerals-IAP-Parental-Guidelines-31102021.pdf',
  ),
  'iap043': Ref(
    'Indian Academy of Pediatrics',
    'Nutrition from 2 to 5 years, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-043-Nutrition-for-Preschoolers-2%E2%80%935-Years.pdf',
  ),
  'iap044': Ref(
    'Indian Academy of Pediatrics',
    'Nutrition from 5 to 12 years, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-044-Nutrition-5-12-y-IAP-Parental-Guidelines-28112021.pdf',
  ),
  'iap047': Ref(
    'Indian Academy of Pediatrics',
    'Preventing and caring for malnutrition, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-047-SAM-IAP-Parental-Guideline-31102021.pdf',
  ),
  'iap054': Ref(
    'Indian Academy of Pediatrics',
    'Birth defects, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-054BirthDefectsIAPParentalGuidelines.pdf',
  ),
  'iap056': Ref(
    'Indian Academy of Pediatrics',
    'Checking blood pressure in children, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-056-IAP-Parental-Guidelines-BP-Final.pdf',
  ),
  'iap057': Ref(
    'Indian Academy of Pediatrics',
    'Care after heart surgery, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-057CareAfterHeartsurgeryIAPParentalGuidelines.pdf',
  ),
  'iap059': Ref(
    'Indian Academy of Pediatrics',
    'Early and late puberty, for parents',
    '2021',
    'https://iapindia.org/pdf/2808-Guideline-for-Early-and-Late-Puberty.pdf',
  ),
  'iap060': Ref(
    'Indian Academy of Pediatrics',
    'Hypothyroidism, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-060-Hypothyroidism-IAP-Parental-Guidelines.pdf',
  ),
  'iap061': Ref(
    'Indian Academy of Pediatrics',
    'Care of a child with diabetes, for parents',
    '2021',
    'https://iapindia.org/pdf/guidlines-for-Care-of-a-child-with-Diabetes-Mellitus.pdf',
  ),
  'iap063': Ref(
    'Indian Academy of Pediatrics',
    'Caring for a child with coeliac disease, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-063-Celiac-Disease-IAP-Parental-Guideline.pdf',
  ),
  'iap066': Ref(
    'Indian Academy of Pediatrics',
    'Care of a child with chronic liver disease, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-066-Chronic-liver-disease-IAP-Parental-guidelines.pdf',
  ),
  'iap068': Ref(
    'Indian Academy of Pediatrics',
    'Haemophilia, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-068-Hemophilia-IAP-Parental-Guidelines.pdf',
  ),
  'iap070': Ref(
    'Indian Academy of Pediatrics',
    'Care of a child with leukaemia, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-070-Leukemia-IAP-Parental-guideline-07112021.pdf',
  ),
  'iap071': Ref(
    'Indian Academy of Pediatrics',
    'Care of children with cancer, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-071-Care-of-Cancer-IAP-Parental-Guideline-07112021.pdf',
  ),
  'iap072': Ref(
    'Indian Academy of Pediatrics',
    'Care after a bone marrow transplant, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-072-BMT-IAP-Parental-Guideline-07112021.pdf',
  ),
  'iap073': Ref(
    'Indian Academy of Pediatrics',
    'Care of childhood cancer survivors, for parents',
    '2021',
    'https://iapindia.org/pdf/Guideline-for-Care-of-Childhood-Cancer-Survivors.pdf',
  ),
  'iap074': Ref(
    'Indian Academy of Pediatrics',
    'Home care of a paralysed child, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-074-Care-of-paralysis-IAP-Parental-Guidelines.pdf',
  ),
  'iap075': Ref(
    'Indian Academy of Pediatrics',
    'Home care of a child with cerebral palsy, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-075-CP-IAP-Parental-Guidelines.pdf',
  ),
  'iap076': Ref(
    'Indian Academy of Pediatrics',
    'Care of a child with Duchenne muscular dystrophy, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-076-DMD-IAP-Parental-Guidelines.pdf',
  ),
  'iap077': Ref(
    'Indian Academy of Pediatrics',
    'Care of a child with epilepsy, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-077-Epilepsy-IAP-Parental-Guidelines.pdf',
  ),
  'iap078': Ref(
    'Indian Academy of Pediatrics',
    'What to do during a seizure, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-078-Seizure-management-IAP-Parental-Guidelines.pdf',
  ),
  'iap081': Ref(
    'Indian Academy of Pediatrics',
    'Care of a child with cystic fibrosis, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-081-IAP-Parental-Guidelines-Cystic-Fibrosis.pdf',
  ),
  'iap085': Ref(
    'Indian Academy of Pediatrics',
    'Home care on oxygen and ventilation, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-085HomeoxygentherapyIAPParentalGuideline.pdf',
  ),
  'iap086': Ref(
    'Indian Academy of Pediatrics',
    'Care of a child with recurrent cough, for parents',
    '2021',
    'https://iapindia.org/pdf/Guidelines-for-Recurrent-Cough.pdf',
  ),
  'iap087': Ref(
    'Indian Academy of Pediatrics',
    'Care of a child with nephrotic syndrome, for parents',
    '2021',
    'https://iapindia.org/pdf/Care-of-a-Child-with-Nephrotic-Syndrome.pdf',
  ),
  'iap089': Ref(
    'Indian Academy of Pediatrics',
    'Kidney and urinary anomalies at birth, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-089-CAKUT-IAP-Parental-Guidelines.pdf',
  ),
  'iap090': Ref(
    'Indian Academy of Pediatrics',
    'Care of a child with chronic kidney disease, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-090-CKD-IAP-Parental-Guidelines.pdf',
  ),
  'iap096': Ref(
    'Indian Academy of Pediatrics',
    'Care of a child with Down syndrome, for parents',
    '2021',
    'https://iapindia.org/pdf/care-of-child-with-down-syndrome.pdf',
  ),
  'iap097': Ref(
    'Indian Academy of Pediatrics',
    'Rheumatic disorders, for parents',
    '2021',
    'https://iapindia.org/pdf/2308-Guideline-for-Rheumatic-Disorders.pdf',
  ),
  'iap098': Ref(
    'Indian Academy of Pediatrics',
    'Child labour and rights of children, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-98-Rights-of-Children-IAP-Parental-Guideline-18112021.pdf',
  ),
  'iap099': Ref(
    'Indian Academy of Pediatrics',
    'I want to adopt a child, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-099-I-want-to-adopt-a-child-IAP-Parental-Guidelines-18112021.pdf',
  ),
  'iap100': Ref(
    'Indian Academy of Pediatrics',
    'Chronic disease in children, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-100-Care-of-chronic-illness-IAP-Parental-Guideline.pdf',
  ),
  'iap101': Ref(
    'Indian Academy of Pediatrics',
    'Care of a terminally ill child, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-101-Care-of-a-Terminally-Ill-Child-IAP-Parental-guidelines.pdf',
  ),
  'iapCovid': Ref(
    'Indian Academy of Pediatrics',
    'Coronavirus disease in children, for parents',
    '2021',
    'https://iapindia.org/pdf/IAP-Guideline-for-Coronavirus-Disease-2019-in-Children.pdf',
  ),
  'iap104': Ref(
    'Indian Academy of Pediatrics',
    'Yoga for children, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-104-Yoga-for-Children-IAP-Parental-Guidelines-02122021.pdf',
  ),
  'iap105': Ref(
    'Indian Academy of Pediatrics',
    'Feelings and family in a pandemic, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-105-Psychosocial-covid-issues-IAP-Parental-Guidelines-02122021.pdf',
  ),
  'iap005': Ref(
    'Indian Academy of Pediatrics',
    'Screen time, for parents',
    '2021',
    'https://iapindia.org/pdf/Screentime-Guidelines-for-Parents-Ch-005.pdf',
  ),
  'iap011': Ref(
    'Indian Academy of Pediatrics',
    'Vaccination, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-11-IAP-Parental-Guide-on-Vaccination.pdf',
  ),
  'iap012': Ref(
    'Indian Academy of Pediatrics',
    'After a vaccine, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-012-AEFI-IAP-Parental-Guideline-28112021.pdf',
  ),
  'iap026': Ref(
    'Indian Academy of Pediatrics',
    'Growing up: feelings and friends, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-026-Normal-Psychosocial-Development-in-Adolescents.pdf',
  ),
  'iap027': Ref(
    'Indian Academy of Pediatrics',
    'Mental health in the teens, for parents',
    '2021',
    'https://iapindia.org/pdf/guideline-Mental-Health-Issues-in-Adolescents.pdf',
  ),
  'iap030': Ref(
    'Indian Academy of Pediatrics',
    'Fever, for parents',
    '2021',
    'https://iapindia.org/pdf/IAP-Guidelines-for-Fever.pdf',
  ),
  'iap039': Ref(
    'Indian Academy of Pediatrics',
    'Breastfeeding, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-039-Breastfeeding.pdf',
  ),
  'iap051': Ref(
    'Indian Academy of Pediatrics',
    'Care of a low birth weight baby, for parents',
    '2021',
    'https://iapindia.org/pdf/1409-Ch-051-Guideline-for-Care-of-the-Low-Birthweight-Newborn.pdf',
  ),
  'iap053': Ref(
    'Indian Academy of Pediatrics',
    'Newborn jaundice, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-053-IAP-Parental-Guideline-Neonatal-Jaundice.pdf',
  ),
  'iap062': Ref(
    'Indian Academy of Pediatrics',
    'Diarrhoea, for parents',
    '2021',
    'https://iapindia.org/pdf/IAP-guidelines-for-DIARRHEA.pdf',
  ),
  'iap069': Ref(
    'Indian Academy of Pediatrics',
    'Anaemia, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-069-IAP-Parental-Guideline-Anemia.pdf',
  ),
  'iap083': Ref(
    'Indian Academy of Pediatrics',
    'An asthma attack, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-083-Acute-Asthma-IAP-Parental-Guideline.pdf',
  ),
  'childAct': Ref(
    'Ministry of Labour and Employment, Government of India',
    'Child and Adolescent Labour Act: under 14, and 14 to 18',
    '2016',
    'https://labour.gov.in/childlabour/child-labour-acts-and-rules',
  ),
};

const iapLessons = <Lesson>[
  Lesson(
    'school-start',
    'Choosing a first school',
    'childhood',
    3,
    [
      (
        'When',
        'After 3 years, a playful setting with other children helps. Before that, home and family are enough.',
      ),
      (
        'What matters most',
        'That your child feels at ease there. Look for kind teachers, small classes, clean toilets, safe drinking water and space to run.',
      ),
      (
        'Near is good',
        'A short, safe journey leaves time for play and sleep. Ask how the school bus is checked.',
      ),
      (
        'Which board',
        'If your work moves you often, choose one found in most cities. The best school is one that brings out your child’s strengths.',
      ),
      (
        'The first weeks',
        'Tears at the gate are common. Say goodbye calmly, never slip away, and come back when you said you would.',
      ),
    ],
    'Talk to someone if fear of school, tummy aches or tears go on beyond a few weeks.',
    ['iap006'],
    'counsellor',
    from: 900,
    to: 2200,
  ),
  Lesson(
    'early-years',
    'The first years build the brain',
    'childhood',
    3,
    [
      (
        'Fast growth',
        'Most of the brain is built between pregnancy and the second birthday. Food, sleep, touch and talk all feed it.',
      ),
      (
        'Talk, sing and smile',
        'Answer your baby’s sounds and faces. This back and forth is how speech and trust begin.',
      ),
      (
        'Read together',
        'Start with pictures from 4 to 6 months. A few minutes every day is enough, in any language you speak.',
      ),
      (
        'Put the phone away',
        'Babies need your eyes on them. No screen can take the place of a person.',
      ),
      (
        'Let the family join',
        'Brothers, sisters and grandparents teach sharing, waiting and play.',
      ),
    ],
    'See a doctor if your baby does not smile at people by 3 months, or does not turn to your voice.',
    ['iap008'],
    'development',
    from: 0,
    to: 1100,
  ),
  Lesson(
    'milestones-worry',
    'When to check on development',
    'childhood',
    3,
    [
      (
        'Every child has a pace',
        'Skills come in an order, but the age differs. The dates below are the outer limit, not the usual age.',
      ),
      (
        'Moving',
        'Get a check if there is no steady head by 4 months, no rolling by 6, no sitting alone by 9, no standing by 12, or no walking by 15.',
      ),
      (
        'At 18 months',
        'Get a check if there is not one word, no pointing or waving, or your child uses only one hand.',
      ),
      (
        'At 2 years',
        'Get a check if two words are not joined, or there is no running, pretend play or copying.',
      ),
      ('Born early', 'Count from the date your baby was due until 2 years.'),
    ],
    'Losing a skill your child already had needs a doctor soon, at any age. Do not wait and watch.',
    ['iap023'],
    'development',
    from: 100,
    to: 1300,
  ),
  Lesson(
    'slow-learner',
    'When learning and daily skills are slow',
    'childhood',
    3,
    [
      (
        'What it means',
        'Some children learn, speak and care for themselves later than others of their age. Doctors call it intellectual disability.',
      ),
      (
        'Get a full check',
        'Hearing, sight, thyroid and fits should be looked at, as some of these can be treated.',
      ),
      (
        'What helps',
        'Small steps, repeated often, with praise. Therapy for speech, movement and daily skills works best when it starts early.',
      ),
      (
        'School',
        'Many children do well in a regular school with support. Others learn better in a special one.',
      ),
      (
        'Your rights',
        'A disability certificate opens the door to help with schooling, travel, tax and care.',
      ),
    ],
    'See a doctor for fits, for loss of skills, or if your child may hurt themselves or others.',
    ['iap021'],
    'development',
    cond: Cond.known,
  ),
  Lesson(
    'pica',
    'Eating mud, chalk or paint',
    'childhood',
    2,
    [
      (
        'What it is',
        'Eating things that are not food for more than a month. Doctors call it pica.',
      ),
      (
        'Why',
        'It can go with low iron, zinc or calcium, too little food, or too little company. It is not naughtiness.',
      ),
      (
        'What to do',
        'Ask for a blood test for iron. Keep mud, chalk and flaking paint out of reach, and offer something to do instead.',
      ),
      (
        'Do not scold',
        'Attention, play and regular meals work better than punishment.',
      ),
    ],
    'See a doctor soon for tummy pain, vomiting, constipation or pale skin, or if your child may have swallowed something sharp or poisonous.',
    ['iapTantrum'],
    'paediatrician',
    from: 540,
    to: 3650,
  ),
  Lesson(
    'soiling',
    'Passing stool in the pants',
    'childhood',
    3,
    [
      (
        'It is not laziness',
        'In most children, old hard stool fills the bowel and soft stool leaks around it. Your child often cannot feel it.',
      ),
      (
        'Empty first',
        'A doctor can give medicine to clear the hard stool, then to keep it soft for some months. Do not stop early.',
      ),
      (
        'Sit after meals',
        '5 to 10 minutes on the toilet after food, with feet on a stool. Praise the sitting, not the result.',
      ),
      (
        'Food',
        'Fruit, vegetables, whole grains and water. Keep milk within limits.',
      ),
      (
        'Never shame',
        'Scolding makes a child hold back more. Tell the teacher quietly, and keep spare clothes at school.',
      ),
    ],
    'See a doctor for blood in the stool, a swollen tummy, vomiting, weight loss, or weak legs.',
    ['iapWet'],
    'paediatrician',
    from: 1460,
    to: 4400,
  ),
  Lesson(
    'how-they-grow',
    'How children grow',
    'childhood',
    3,
    [
      (
        'In the early years',
        'Growth is fastest in the first 2 years, then slows to about 5 to 6 cm a year until the teens.',
      ),
      (
        'In the teens',
        'Girls shoot up first, and slow down after periods begin. Boys start later and grow for longer.',
      ),
      (
        'One dot says little',
        'A row of dots on the chart shows the story. A line that follows the curves is what you want.',
      ),
      (
        'How often',
        'Measure at every vaccine visit, then twice a year. After 9 years, at least once a year.',
      ),
      (
        'What sets height',
        'Mostly the parents’ height, along with food, sleep, play and good health.',
      ),
    ],
    'See a doctor if the line goes flat or crosses two curves up or down, or if a dot falls outside the outer curves.',
    ['iap022'],
    'paediatrician',
    from: 300,
    to: 5100,
  ),
  Lesson(
    'thin-child',
    'Too thin: when food is not enough',
    'childhood',
    3,
    [
      (
        'Know the signs',
        'A flat line on the growth chart, loose skin, thin arms and legs, ribs that show, or being tired and often ill.',
      ),
      (
        'Make each meal count',
        'Add ghee or oil, dal, egg or curd to what your child already eats. Feed small amounts, five or six times a day.',
      ),
      (
        'Skip packets',
        'Juice, chips and health drinks cost more and give less than home food.',
      ),
      (
        'Free help',
        'The Anganwadi weighs children and gives food. Very thin children can be treated at a Nutrition Rehabilitation Centre in a government hospital.',
      ),
      (
        'After an illness',
        'Give one extra meal a day for two weeks, to catch up.',
      ),
    ],
    'Go to hospital the same day for swelling of both feet, refusing all food, being very sleepy, or cold skin.',
    ['iap047'],
    'nutrition',
    from: 180,
    to: 2200,
  ),
  Lesson(
    'food-toddler',
    'Food from 1 to 2 years',
    'childhood',
    3,
    [
      (
        'Family food',
        'Your child can now eat what the family eats, soft and cut small, with less salt and chilli.',
      ),
      (
        'How often',
        'Three meals and one or two snacks, with breast milk going on to 2 years and beyond.',
      ),
      (
        'Milk has a limit',
        'Too much milk fills the stomach and leaves no room for iron. Use it in cooking rather than glass after glass.',
      ),
      (
        'New foods take time',
        'A child may refuse a food 15 times before liking it. Offer a little, and do not force.',
      ),
      (
        'A sample day',
        'Idli with dal, a banana, rice with dal and greens, upma with curd, then khichdi at night.',
      ),
    ],
    'See a doctor if your child gains no weight for 2 to 3 months, or eats fewer than a handful of foods.',
    ['nut12'],
    'nutrition',
    from: 365,
    to: 730,
  ),
  Lesson(
    'food-preschool',
    'Food from 2 to 5 years',
    'childhood',
    3,
    [
      (
        'Smaller appetite is normal',
        'Growth slows after 2 years, so hunger does too. Look at the week, not one meal.',
      ),
      (
        'You choose what, they choose how much',
        'Put small servings on the plate. Let your child ask for more.',
      ),
      (
        'Let them help',
        'Washing vegetables, choosing fruit at the market and serving make new foods friendly.',
      ),
      (
        'No screen at meals',
        'A child who eats while watching does not notice being hungry or full.',
      ),
      (
        'Skip health drinks',
        'They are mostly sugar. If your family is vegetarian, milk, curd and paneer bring calcium and vitamin B12.',
      ),
    ],
    'See a doctor if your child is losing weight, is pale, or chokes often.',
    ['iap043'],
    'nutrition',
    from: 730,
    to: 1825,
  ),
  Lesson(
    'food-school',
    'Food from 5 to 12 years',
    'childhood',
    3,
    [
      (
        'Do not skip breakfast',
        'It helps a child think and stay active. Poha, idli, egg, paratha or milk with fruit all work.',
      ),
      (
        'Five kinds of food a day',
        'Grain, dal or egg or meat, milk or curd, vegetables and fruit.',
      ),
      (
        'A good tiffin',
        'Paratha with paneer, idli, sprouts, roasted chana, peanuts and whole fruit.',
      ),
      (
        'Drink water',
        'Leave out cola, energy drinks, tea and coffee. Keep sweets for special days.',
      ),
      ('Eat together', 'Children copy what is on your plate.'),
    ],
    'See a doctor for fast weight gain or loss, tiredness, pale skin, or fear of eating.',
    ['iap044'],
    'nutrition',
    from: 1825,
    to: 4400,
  ),
  Lesson(
    'vitamins',
    'Vitamins and minerals',
    'childhood',
    3,
    [
      (
        'Food comes first',
        'A mixed plate gives most vitamins. No tonic can take its place.',
      ),
      (
        'Vitamin D',
        'Food holds little. Babies get daily drops in the first year. Ask your doctor after that.',
      ),
      (
        'Iron',
        'Greens, dal, ragi, egg and meat, with something sour like lemon to help it in.',
      ),
      (
        'Vitamin B12',
        'Only from milk, curd, egg, fish and meat. Families who take none of these need a supplement.',
      ),
      (
        'Too much can harm',
        'Extra vitamin A, vitamin D and iron can make a child ill. Give only what a doctor has written down.',
      ),
    ],
    'See a doctor for bowed legs, poor sight at dusk, bleeding gums, or a very pale child. Take a child who swallows iron tablets to hospital at once.',
    ['iap041', 'supp'],
    'nutrition',
    from: 365,
    to: 6500,
  ),
  Lesson(
    'serious-infection',
    'Fever that may be serious',
    'childhood',
    2,
    [
      (
        'Most fevers pass',
        'A cold or a virus settles on its own. A few infections of the blood, brain, lungs, kidneys or bones need treatment fast.',
      ),
      (
        'Look at the child',
        'How your child looks and acts tells you more than the number on the thermometer.',
      ),
      (
        'Danger signs',
        'Not feeding, very sleepy or hard to wake, a cry that cannot be calmed, fast or hard breathing, blue lips, a fit, or vomiting every feed.',
      ),
      (
        'More danger signs',
        'Very little urine, cold hands and feet, a swollen soft spot, a joint that will not move, or a purple rash that does not fade when pressed.',
      ),
      (
        'Do not',
        'Give leftover antibiotics, rub with camphor, or wait for morning.',
      ),
    ],
    'Go to hospital at once for any danger sign. Any fever in a baby under 3 months needs a doctor the same day.',
    ['iap034'],
    'paediatrician',
    from: 0,
    to: 6500,
  ),
  Lesson(
    'weak-immunity',
    'Falling ill again and again',
    'childhood',
    3,
    [
      (
        'Colds are normal',
        'A young child can have up to 10 or 12 colds a year. If they grow well and are fine in between, all is well.',
      ),
      (
        'Signs that need tests',
        'Two pneumonias or four ear infections in a year, deep boils, mouth thrush that stays, or poor growth.',
      ),
      (
        'A family history',
        'Tell the doctor if a baby in the family died of infection, or if anyone has weak immunity from birth.',
      ),
      (
        'Living with it',
        'Clean hands, safe water, quick care for fever, and a note for the school. Some children need regular infusions.',
      ),
      (
        'Vaccines',
        'Ask before any live vaccine. The family around the child should be fully vaccinated.',
      ),
    ],
    'A child with known weak immunity needs a doctor the same day for any fever.',
    ['iap037'],
    'paediatrician',
    from: 180,
    to: 5500,
  ),
  Lesson(
    'hiv-child',
    'HIV: a child or a mother with HIV',
    'childhood',
    3,
    [
      (
        'Treatment works',
        'Daily medicine keeps the virus quiet. Children go to school, play sport and grow up.',
      ),
      (
        'For a mother with HIV',
        'Medicine in pregnancy makes the chance of passing it on very small. With treatment, breast milk is advised, and only breast milk for 6 months.',
      ),
      (
        'Testing the baby',
        'At birth, at 4 to 6 weeks, when breastfeeding ends, and at 18 months. Your baby takes medicine in the first weeks.',
      ),
      (
        'How it does not spread',
        'Hugging, sharing plates or toilets, playing, or mosquito bites.',
      ),
      (
        'Every dose counts',
        'Use a pill box and one fixed time. Government ART centres give the medicine and support.',
      ),
    ],
    'See a doctor the same day for fever, breathing trouble, white patches in the mouth, or contact with chickenpox.',
    ['iap036'],
    'paediatrician',
    cond: Cond.known,
  ),
  Lesson(
    'covid-child',
    'Covid in children',
    'childhood',
    2,
    [
      (
        'Usually mild',
        'Most children have a cold, cough, fever or loose stools for a few days.',
      ),
      (
        'Who needs more care',
        'Children with heart, kidney or lung disease, weak immunity or obesity.',
      ),
      (
        'At home',
        'Rest, fluids, and paracetamol for fever if your doctor has advised it. Keep breastfeeding.',
      ),
      (
        'Protect others',
        'Wash hands, cover coughs, and keep a sick child away from grandparents. No masks under 2 years.',
      ),
      (
        'Mind matters too',
        'After long time at home, children may be clingy or low. A steady daily routine helps.',
      ),
    ],
    'Go to hospital for fast breathing, blue lips, sleepiness, or poor drinking. See a doctor if fever returns with a rash and red eyes some weeks later.',
    ['iapCovid', 'iap105'],
    'paediatrician',
    from: 0,
    to: 6500,
  ),
  Lesson(
    'tummy-again',
    'Tummy pain that keeps coming',
    'childhood',
    3,
    [
      (
        'Often no disease',
        'A child who eats, plays and grows well between pains is rarely seriously ill. The pain is still real.',
      ),
      (
        'Look for the common causes',
        'Constipation is the first. Worry at school, skipped meals and too much milk are others.',
      ),
      (
        'Keep a diary',
        'Note the time, food, stool and what was happening that day.',
      ),
      (
        'At home',
        'Rest, a warm cloth, small sips of water and simple food. Do not give pain tablets on your own.',
      ),
      (
        'Keep life going',
        'School and play help the pain fade. Long absences make it harder.',
      ),
    ],
    'Go to hospital for pain low on the right, green or bloody vomit, blood in stool, or a hard swollen tummy. See a doctor for pain that wakes your child, weight loss or fever.',
    ['rap'],
    'paediatrician',
    from: 1100,
    to: 5500,
  ),
  Lesson(
    'cough-again',
    'A cough that keeps coming',
    'childhood',
    3,
    [
      (
        'Many colds in a row',
        'Each can bring 1 to 2 weeks of cough. A child who is well in between needs no tests.',
      ),
      (
        'Think of asthma',
        'Cough at night, with running, or with every cold, especially if allergies run in the family.',
      ),
      (
        'In babies',
        'Cough with feeds can be milk coming up, or a problem with swallowing or the heart.',
      ),
      (
        'Clear the air',
        'No smoking at home, and less dust, incense and mosquito coils.',
      ),
      (
        'Skip cough syrups',
        'They do not cure a cough, and can harm small children. After 1 year, a little honey may soothe.',
      ),
    ],
    'Go to hospital if a cough starts suddenly after choking, or with blue lips. See a doctor for cough beyond 2 weeks, blood, fever, weight loss, or contact with TB.',
    ['iap086'],
    'paediatrician',
    from: 60,
    to: 5500,
  ),
  Lesson(
    'yoga',
    'Yoga for children',
    'childhood',
    2,
    [
      (
        'When to begin',
        'From about 5 years, as a game with animal shapes. Breathing and quiet sitting can come in the teens.',
      ),
      (
        'What it can bring',
        'Balance, strength, attention and calm. It adds to outdoor play and does not replace it.',
      ),
      (
        'Be safe',
        'An empty stomach, a mat, open space, and a trained teacher. A parent should stay with children under 10.',
      ),
      ('No pushing', 'It should never hurt. Every child bends differently.'),
    ],
    'Ask your doctor first if your child has a heart, bone, joint or breathing problem. Stop for pain or dizziness.',
    ['iap104'],
    'paediatrician',
    from: 1825,
    to: 6500,
  ),
  Lesson(
    'child-rights',
    'Children’s rights and child labour',
    'childhood',
    2,
    [
      (
        'Every child has a right',
        'To food, health, school, play, a name, and safety from harm.',
      ),
      (
        'Under 14',
        'A child may not be hired for work, and that includes help in a home.',
      ),
      (
        'From 14 to 18',
        'No dangerous work. Hours must be limited, and school must go on.',
      ),
      (
        'If you know of a child at work',
        'Help the family reach school and government schemes. A meal, books or fees can keep a child studying.',
      ),
      (
        'Who to call',
        'Childline 1098, free, day and night. You need not give your name.',
      ),
    ],
    'Call 1098 or 112 at once if a child is being beaten, locked in, sold or married off.',
    ['iap098', 'childAct'],
    'counsellor',
    cond: Cond.known,
  ),
  Lesson(
    'long-illness',
    'When an illness is here to stay',
    'childhood',
    3,
    [
      (
        'Take it in slowly',
        'Shock, anger and guilt are normal. Ask your care team the same question as often as you need, and be careful with cures sold online.',
      ),
      (
        'Tell your child the truth',
        'In simple words that suit their age. Children imagine worse when no one speaks.',
      ),
      (
        'Keep life ordinary',
        'School, friends, rules and chores. Illness is one part of your child, not all of them.',
      ),
      (
        'Look after everyone',
        'Give brothers and sisters time of their own. Take turns, rest, and accept help.',
      ),
      (
        'Make a file',
        'Keep reports, medicines, allergies and emergency numbers together. Bridgr can hold copies.',
      ),
    ],
    'Get help if you or your child feel low, cannot sleep, or have thoughts of self-harm. Tele-MANAS is free on 14416.',
    ['iap100'],
    'counsellor',
    cond: Cond.known,
  ),
  Lesson(
    'heart-born',
    'Born with a heart problem',
    'childhood',
    3,
    [
      (
        'What it is',
        'A hole, a narrow valve or a vessel in the wrong place. About one baby in a hundred has one, and many are small.',
      ),
      (
        'Signs in a baby',
        'Tires or sweats while feeding, breathes fast even in sleep, gains little weight, or turns blue.',
      ),
      (
        'What is done',
        'Some holes close alone. Others need medicine, a small device through a vein, or surgery.',
      ),
      (
        'Every day',
        'Feed small amounts often. Keep teeth clean, vaccines on time, and let your child set the pace of play.',
      ),
      (
        'Ask about antibiotics',
        'Some children need a dose before dental work or an operation.',
      ),
    ],
    'Go to hospital at once for blue lips, fainting, or very fast breathing. During a blue spell, hold your child with knees to the chest on the way.',
    ['chd'],
    'paediatrician',
    cond: Cond.known,
  ),
  Lesson(
    'after-heart-op',
    'After a heart operation',
    'childhood',
    3,
    [
      (
        'Feeding',
        'Small feeds, often. Never add water to milk, as your child needs more energy, not less.',
      ),
      (
        'Wound',
        'Wash gently with soap and water and pat dry, as your team shows you. Look at it every day.',
      ),
      (
        'Lifting',
        'Scoop your child up from under the bottom and back. Do not pull by the arms until your surgeon agrees.',
      ),
      (
        'Vaccines',
        'Usually begin again 6 weeks after surgery. Ask your heart doctor.',
      ),
      (
        'Play and school',
        'Most children find their own limit and soon run about. Keep every check-up, even when all seems well.',
      ),
    ],
    'Call the heart team at once for fever, a red or leaking wound, fast breathing, poor feeding, swelling, or fainting.',
    ['iap057'],
    'paediatrician',
    cond: Cond.known,
  ),
  Lesson(
    'child-bp',
    'Blood pressure in children',
    'childhood',
    2,
    [
      (
        'Children can have it too',
        'It gives no signs, so it is found only by measuring.',
      ),
      (
        'When to check',
        'Once a year from 3 years. Earlier for babies born early, or with heart or kidney problems.',
      ),
      (
        'The cuff must fit',
        'An adult cuff gives a wrong reading. What is normal depends on age and height.',
      ),
      (
        'Why it happens',
        'In small children, often the kidneys. In older ones, extra weight, salt and little exercise.',
      ),
      (
        'What helps',
        'Less salt, papad, pickle and chips, more play and sleep, and medicine if the doctor says so.',
      ),
    ],
    'Go to hospital for a bad headache with vomiting, blurred sight, confusion or a fit.',
    ['iap056'],
    'paediatrician',
    cond: Cond.known,
  ),
  Lesson(
    'thyroid-child',
    'Low thyroid',
    'childhood',
    3,
    [
      (
        'Why it matters',
        'Thyroid hormone builds the brain in the first years. Found early, a baby grows up like any other.',
      ),
      (
        'Test every newborn',
        'A few drops from the heel after 48 hours, or from the cord. Ask if it was done.',
      ),
      (
        'Signs in a baby',
        'Jaundice beyond 2 weeks, constipation, a hoarse cry, sleepiness, or poor feeding.',
      ),
      (
        'Signs in an older child',
        'Slow growth, tiredness, feeling cold, dry skin, a swollen neck, or falling marks.',
      ),
      (
        'Giving the tablet',
        'Daily, on an empty stomach, half an hour before food. Keep iron and calcium for another time. All foods are fine, cabbage too.',
      ),
    ],
    'See a doctor before stopping or changing the tablet. If a newborn test is high, go the same day.',
    ['iap060'],
    'paediatrician',
    cond: Cond.known,
  ),
  Lesson(
    'diabetes-child',
    'Diabetes in a child',
    'childhood',
    4,
    [
      (
        'Know the signs',
        'Passing a lot of urine, great thirst, weight loss and tiredness. A child who was dry may wet the bed.',
      ),
      (
        'Insulin is life',
        'In type 1, the body stops making it. Sweets did not cause this. Give it every day, for life, even on a sick day. No herb or tablet can replace it.',
      ),
      (
        'Check the sugar',
        'Before meals, at bedtime, and more often when ill. Keep insulin cool, but never frozen.',
      ),
      (
        'When sugar is low',
        'Under 70, or shaky, sweaty and cross: give sugar, glucose or juice at once. Check again in 15 minutes.',
      ),
      (
        'School and sport',
        'Yes to both. Teach the teacher the signs of low sugar, and send glucose in the bag.',
      ),
    ],
    'Go to hospital at once for vomiting, tummy pain, deep fast breathing or sleepiness. If your child faints or has a fit, put nothing in the mouth and call 108.',
    ['iap061'],
    'paediatrician',
    cond: Cond.known,
  ),
  Lesson(
    'coeliac',
    'When wheat harms: coeliac disease',
    'childhood',
    3,
    [
      (
        'What it is',
        'Gluten, found in wheat and barley, damages the gut. It can begin at any age.',
      ),
      (
        'Signs',
        'Loose stools for weeks, a swollen tummy, poor growth, or low iron that does not improve.',
      ),
      (
        'Test before you stop wheat',
        'A blood test, then a small sample from the gut. Going off wheat first can hide the answer.',
      ),
      (
        'The treatment is food',
        'No wheat, suji, maida, dalia or barley, for life. Rice, maize, jowar, bajra, ragi, besan and all dals are safe.',
      ),
      (
        'Even crumbs count',
        'Keep a separate rolling board, sieve and tin. Read labels, and check hing, which is often mixed with flour. Send a tiffin, and tell the teacher.',
      ),
    ],
    'See a doctor if growth is slow, stools are loose again, or your child is tired and pale.',
    ['iap063'],
    'paediatrician',
    cond: Cond.known,
  ),
  Lesson(
    'liver-child',
    'Long-lasting liver disease',
    'childhood',
    3,
    [
      (
        'What it is',
        'Over time, scars take the place of healthy liver. Viruses, inherited conditions and blocked bile ducts are some causes.',
      ),
      (
        'Early signs',
        'Yellow eyes, dark urine, itching, tiredness, poor appetite.',
      ),
      (
        'In a newborn',
        'Pale or white stools with jaundice beyond 2 weeks need a doctor at once, as an operation works best early.',
      ),
      (
        'Every day',
        'Enough food and energy, vaccines including hepatitis A and B, and no medicine or herb without asking.',
      ),
      ('Later', 'Some children need a new liver. Many do well after it.'),
    ],
    'Go to hospital at once for vomiting blood, black stools, a swelling tummy, very little urine, confusion or unusual sleepiness.',
    ['iap066'],
    'paediatrician',
    cond: Cond.known,
  ),
  Lesson(
    'thalassaemia-child',
    'A child with thalassaemia',
    'childhood',
    3,
    [
      (
        'What it is',
        'Blood that cannot carry enough oxygen, passed on when both parents carry the gene.',
      ),
      (
        'Blood every 3 to 4 weeks',
        'Regular transfusions let a child grow, learn and play. Keep to the date.',
      ),
      (
        'Iron builds up',
        'After a year or two, medicine is needed to remove iron. It protects the heart and liver. Never give iron tonics.',
      ),
      (
        'A cure is possible',
        'A bone marrow transplant works best when young. Ask early, and test brothers and sisters.',
      ),
      (
        'Before the next baby',
        'Each pregnancy has a one in four chance. Talk to a doctor before you plan, or as early as you can.',
      ),
    ],
    'See a doctor the same day for fever, fast heartbeat, severe tiredness or a painful tummy. Go back at once if fever or a rash follows a transfusion.',
    ['thal'],
    'paediatrician',
    cond: Cond.known,
  ),
  Lesson(
    'haemophilia',
    'When bleeding does not stop: haemophilia',
    'childhood',
    3,
    [
      (
        'What it is',
        'One of the factors that make blood clot is missing. It is mostly seen in boys, and often no one else in the family has it.',
      ),
      (
        'Where it bleeds',
        'Joints and muscles most often. A child may just stop using an arm or leg.',
      ),
      (
        'Treat first, travel next',
        'Factor should be given as early as possible. Rest the joint, use ice, press and raise it.',
      ),
      (
        'Avoid',
        'Aspirin, ibuprofen and injections into muscle. Paracetamol is safe for pain.',
      ),
      (
        'Yes to vaccines and school',
        'A thin needle, then press for several minutes. Swimming is good, contact sport is not. Teachers and family should know what to do.',
      ),
    ],
    'Go to hospital at once for any knock to the head, bleeding in the mouth or neck, black stools, or a swollen painful joint.',
    ['iap068'],
    'paediatrician',
    cond: Cond.known,
  ),
  Lesson(
    'nephrotic',
    'Swelling from the kidneys: nephrotic syndrome',
    'childhood',
    3,
    [
      (
        'What it is',
        'Protein leaks into the urine, and water collects in the body. Puffy eyes in the morning are often the first sign.',
      ),
      (
        'The outlook is good',
        'Most children get better with steroid tablets, though it may come back many times before the teens.',
      ),
      (
        'Test urine at home',
        'Use a strip on the first urine of the morning and write it in a diary. Show it at each visit.',
      ),
      (
        'Never stop steroids suddenly',
        'Give them exactly as written, after food.',
      ),
      (
        'Food and vaccines',
        'Normal home food with no added salt while swollen. Ask which vaccines are due and which must wait.',
      ),
    ],
    'See a doctor the same day for fever, tummy pain, vomiting, very little urine, breathing trouble, a bad headache, or a swollen painful leg.',
    ['iap087'],
    'paediatrician',
    cond: Cond.known,
  ),
  Lesson(
    'kidney-born',
    'Kidneys that formed differently',
    'childhood',
    3,
    [
      (
        'Often seen on a scan',
        'A swollen kidney before birth settles on its own in about half of babies.',
      ),
      (
        'After birth',
        'A scan is done at about a week, and again at a month if it is still wide.',
      ),
      (
        'One kidney',
        'Many people live a full life with one. It needs a yearly check of blood pressure and urine.',
      ),
      (
        'In boys',
        'Watch the stream of urine. It should be strong, not a dribble.',
      ),
      (
        'Prevent infection',
        'Plenty of water, no holding, and no constipation. Give the daily antibiotic if it was advised.',
      ),
    ],
    'See a doctor the same day for fever with no clear cause, crying while passing urine, a weak stream, or no urine for 12 hours.',
    ['iap089'],
    'paediatrician',
    cond: Cond.known,
  ),
  Lesson(
    'kidney-long',
    'Long-lasting kidney disease',
    'childhood',
    3,
    [
      (
        'Quiet for years',
        'A child can feel well until most of the kidney work is lost. Tests find it early.',
      ),
      (
        'Who should be tested',
        'Children born with one or swollen kidneys, with repeated urine infections, poor growth, or high blood pressure.',
      ),
      (
        'Slow it down',
        'Good blood pressure control is the strongest help. Take the medicines every day.',
      ),
      (
        'Food and medicines',
        'A kidney dietitian will plan the food. Avoid ibuprofen and herbal medicines unless the kidney doctor agrees.',
      ),
      (
        'Later',
        'Dialysis and a transplant let children go back to school and play.',
      ),
    ],
    'Go to hospital at once for breathlessness, a fit, repeated vomiting, or very little urine.',
    ['iap090'],
    'paediatrician',
    cond: Cond.known,
  ),
  Lesson(
    'epilepsy',
    'Living with epilepsy',
    'childhood',
    4,
    [
      (
        'Medicine every day',
        'Epilepsy means two or more fits without fever. Medicine is usually needed for 2 to 3 years or more. Stopping suddenly can bring on a long fit.',
      ),
      (
        'A missed dose',
        'Give it when you remember. If the next one is close, skip the missed one. Never give double.',
      ),
      (
        'What brings on fits',
        'Missed medicine, little sleep, fever, long gaps without food, and in some children flashing lights.',
      ),
      (
        'Safe at home',
        'Bathroom door unlatched. Someone near for swimming, cooking and cycling. No riding a two-wheeler while fits go on.',
      ),
      ('School', 'Regular school and play. Teach the teacher what to do.'),
    ],
    'Go to hospital for a fit that lasts beyond 5 minutes, repeats, or happens in water, or if your child is not waking up.',
    ['iap077'],
    'paediatrician',
    cond: Cond.known,
  ),
  Lesson(
    'fit-now',
    'What to do during a fit',
    'childhood',
    2,
    [
      (
        'Stay and time it',
        'Look at the clock. Most fits stop within 3 minutes.',
      ),
      (
        'Make it safe',
        'Lay your child on a flat surface, turn them on the left side, loosen tight clothes, and move hard things away.',
      ),
      (
        'Put nothing in the mouth',
        'No spoon, water, onion or shoe. Do not hold your child down.',
      ),
      (
        'If a doctor gave you a nasal spray',
        'Use it as written if the fit passes 3 to 5 minutes. Keep it where everyone can find it.',
      ),
      (
        'After it stops',
        'Let your child sleep on the side. Check for fever and a missed dose. Take a video next time, if someone else is there.',
      ),
    ],
    'Call 108 if it lasts beyond 5 minutes, if another follows, if lips stay blue, or if it is the first fit ever.',
    ['iap078'],
    'paediatrician',
    from: 0,
    to: 6500,
  ),
  Lesson(
    'cerebral-palsy',
    'Cerebral palsy',
    'childhood',
    4,
    [
      (
        'What it is',
        'A difficulty with movement and posture, from something that affected the young brain. It does not get worse with age.',
      ),
      (
        'Early signs',
        'Stiff or floppy limbs, a head that still falls back at 4 months, or using only one hand before the first birthday.',
      ),
      (
        'Therapy at home',
        'Short sessions many times a day, inside play and dressing. Your physiotherapist will teach you.',
      ),
      (
        'Feeding',
        'Sit your child upright with the head slightly forward. Give soft food slowly, in small spoons.',
      ),
      (
        'Checks and tools',
        'Hearing, sight, fits, pain and hips need regular checks. Splints, chairs and talking boards bring freedom. Ask about a disability certificate.',
      ),
    ],
    'See a doctor for choking at meals, repeated chest infections, fits, new pain, or loss of a skill.',
    ['iap075'],
    'physio',
    cond: Cond.known,
  ),
  Lesson(
    'weak-limbs',
    'Caring for a child who cannot move well',
    'childhood',
    3,
    [
      (
        'Sudden weakness is an emergency',
        'An arm, a leg or one side of the face that stops working needs a hospital at once.',
      ),
      (
        'Change position',
        'Every 2 hours, day and night, if your child cannot turn. Look at the skin over the hips, heels and back.',
      ),
      (
        'Move the joints',
        'Gently, every day, the way your therapist showed you, so they do not become stiff.',
      ),
      (
        'Bladder, bowel, chest',
        'Keep to regular times, enough water and fibre, and sit your child up after food.',
      ),
      (
        'Let them do it',
        'Slow is fine. Doing things alone builds strength and pride.',
      ),
    ],
    'Go to hospital at once for new or rising weakness, breathing trouble, or no urine for 12 hours.',
    ['iap074'],
    'physio',
    cond: Cond.known,
  ),
  Lesson(
    'duchenne',
    'Muscles that weaken: Duchenne',
    'childhood',
    3,
    [
      (
        'First signs',
        'Frequent falls, trouble with stairs, large calves, and climbing up the legs with the hands to stand. Usually between 2 and 5 years, and mostly in boys.',
      ),
      (
        'Get the test',
        'A blood test called CPK, then a gene test. Mothers and sisters can be tested too.',
      ),
      (
        'What helps today',
        'Steroids slow the weakness. Stretching every day keeps the joints free.',
      ),
      (
        'Heart and lungs',
        'Need checks even when your child feels fine. Flu and pneumonia vaccines matter.',
      ),
      (
        'Beware of cures',
        'Stem cell treatment is not proven. New gene medicines are being studied, so ask a specialist centre.',
      ),
    ],
    'See a doctor for breathlessness, morning headaches, choking, a fall with pain, or a fast heartbeat.',
    ['iap076'],
    'physio',
    cond: Cond.known,
  ),
  Lesson(
    'cystic-fibrosis',
    'Cystic fibrosis',
    'childhood',
    3,
    [
      (
        'What it is',
        'A condition passed on by both parents that makes mucus thick, in the lungs and the gut.',
      ),
      (
        'Signs',
        'Skin that tastes salty, repeated chest infections, oily stools that smell, and poor weight gain.',
      ),
      ('The test', 'It measures salt in sweat. A gene test can follow.'),
      (
        'Every day',
        'Chest physiotherapy to bring up mucus, enzymes with every meal, vitamins, and high-energy food.',
      ),
      ('In hot weather', 'Extra salt and fluids, as your doctor advises.'),
    ],
    'See a doctor soon for more cough, a change in the phlegm, fever, or weight loss. Go at once for drowsiness in the heat, or repeated vomiting with a swollen tummy.',
    ['iap081'],
    'paediatrician',
    cond: Cond.known,
  ),
  Lesson(
    'home-oxygen',
    'Oxygen at home',
    'childhood',
    3,
    [
      (
        'Why',
        'Some babies born early and children with lung disease can be home sooner with oxygen.',
      ),
      (
        'The machine',
        'A concentrator makes oxygen from the air. Keep a full cylinder for power cuts.',
      ),
      (
        'Watch the number',
        'The oxygen reading should stay above 92, or the number your doctor gave you. Check the probe, then your child.',
      ),
      (
        'Fire is the danger',
        'No smoking, lamps, incense, gas stove or oil near oxygen.',
      ),
      (
        'Learn before you leave',
        'Everyone who looks after your child should practise the tubes, the machine and first aid.',
      ),
    ],
    'Go to hospital at once for blue lips, ribs pulling in, pauses in breathing, unusual sleepiness, or a reading that stays low.',
    ['iap085'],
    'nurse',
    cond: Cond.known,
  ),
  Lesson(
    'joints',
    'Joint pain and swelling',
    'childhood',
    3,
    [
      (
        'Growing pains',
        'Aches in both legs in the evening that ease with a rub, in a child who runs about by day. They are harmless.',
      ),
      (
        'What is not normal',
        'A swollen joint, stiffness or a limp in the morning, fever with rash, or pain in one place.',
      ),
      (
        'It can be arthritis',
        'Children get it too. Early treatment protects the joints, and many get completely better.',
      ),
      (
        'After a sore throat',
        'Joint pains with fever can be rheumatic fever, which can harm the heart. Finish the antibiotic you are given.',
      ),
      (
        'Living with it',
        'Eye checks, exercise, school, and the medicine even on good days. Ask before any live vaccine.',
      ),
    ],
    'See a doctor the same day for a hot, swollen joint with fever, or a child who will not put weight on a leg.',
    ['iap097'],
    'paediatrician',
    cond: Cond.known,
  ),
  Lesson(
    'down-syndrome',
    'A child with Down syndrome',
    'childhood',
    4,
    [
      (
        'What it is',
        'One extra chromosome, number 21. It happens by chance, and nothing you did caused it.',
      ),
      (
        'Your child will learn',
        'To walk, talk, read and make friends, in their own time. Many go to a regular school.',
      ),
      (
        'Checks to do',
        'Heart scan soon after birth. Hearing, eyes and thyroid in the first year, then regularly.',
      ),
      (
        'Start therapy early',
        'Movement, speech and daily skills. The first years count most.',
      ),
      (
        'Care of the neck',
        'Ask before gymnastics or rough sport, as the neck joints can be loose.',
      ),
    ],
    'See a doctor for fast breathing, poor feeding, snoring with pauses, or new weakness or neck pain.',
    ['iap096'],
    'development',
    cond: Cond.known,
  ),
  Lesson(
    'birth-differences',
    'Born with a difference',
    'childhood',
    3,
    [
      (
        'It is common',
        'Two or three babies in a hundred are born with one. In most, no cause is found, and no one is to blame.',
      ),
      (
        'Many can be repaired',
        'Cleft lip, club foot, heart holes and blocked bowels have good treatment, often free under the government’s RBSK scheme.',
      ),
      (
        'Club foot',
        'Soft plaster casts from the first weeks, not surgery first.',
      ),
      (
        'Cleft lip or palate',
        'Learn a feeding position before you go home. The lip is often repaired by 3 to 6 months, the palate by about a year.',
      ),
      (
        'Before the next pregnancy',
        'Folic acid from a month before, good sugar control, vaccines, and no alcohol or tobacco.',
      ),
    ],
    'Go to hospital at once if a newborn chokes on every feed, passes no stool in 24 hours, vomits green, or has an open wound on the back.',
    ['iap054'],
    'paediatrician',
    cond: Cond.known,
  ),
  Lesson(
    'gene-next',
    'Planning after a genetic condition',
    'childhood',
    3,
    [
      (
        'Know the name',
        'The exact diagnosis tells you the chance for the next baby. Keep every report, and ask for a gene test for your child first.',
      ),
      (
        'The chance differs',
        'For conditions like thalassaemia it is one in four each time. For others it can be one in a hundred.',
      ),
      (
        'See a gene doctor',
        'Before you are pregnant again. It helps the wider family too, more so if parents are related by blood.',
      ),
      (
        'Tests in pregnancy',
        'A tiny sample from the placenta at 11 to 13 weeks, or the water around the baby from 16 weeks.',
      ),
      (
        'You decide',
        'Tests give you information and time. No one should push you either way.',
      ),
    ],
    'If you are already pregnant, see a doctor this week, as some tests have a short window.',
    ['genetic'],
    'obgyn',
    cond: Cond.known,
  ),
  Lesson(
    'leukaemia',
    'Blood cancer in children',
    'childhood',
    4,
    [
      (
        'It can often be cured',
        'With full treatment, about nine in ten children with the most common kind get better.',
      ),
      (
        'It is no one’s fault',
        'Not food, not phones, not something you did. It does not spread to others.',
      ),
      (
        'What treatment is like',
        'Medicines by mouth, drip and into the back, over about 2 to 3 years. The first months are the hardest.',
      ),
      (
        'Do not stop early',
        'Feeling well is not the same as cured. Leaving midway is the most common reason it returns.',
      ),
      (
        'Help with money',
        'Ask the hospital social worker about Ayushman Bharat, state schemes and trusts.',
      ),
    ],
    'Fever during treatment is an emergency. Go to your cancer centre at once, day or night. Do not wait to see if it settles.',
    ['iap070'],
    'paediatrician',
    cond: Cond.known,
  ),
  Lesson(
    'cancer-care',
    'Caring for a child with cancer',
    'childhood',
    4,
    [
      (
        'Fever',
        '38°C or more is an emergency during treatment. Leave for the hospital straight away.',
      ),
      (
        'Clean hands',
        'Everyone, every time. Keep away from crowds and sick people when counts are low.',
      ),
      (
        'Food',
        'Fresh, home-cooked and well done. Small meals and dry snacks help with nausea. No raw salad or street food.',
      ),
      (
        'Mouth and hair',
        'A soft brush and salt-water rinses. Look for sores every day. Hair grows back.',
      ),
      (
        'Stay a parent',
        'Hugs, stories, lessons and rules still matter. Ask to meet other families.',
      ),
    ],
    'Go at once for fever, bleeding, breathing trouble, being very sleepy, or a red or painful line.',
    ['iap071'],
    'nurse',
    cond: Cond.known,
  ),
  Lesson(
    'marrow',
    'After a bone marrow transplant',
    'childhood',
    3,
    [
      (
        'What it is',
        'Healthy cells from a donor take over making blood. The hospital stay is about a month.',
      ),
      (
        'Coming home',
        'A clean, dust-free room, few visitors, and no one with a cough or loose stools.',
      ),
      (
        'Food and water',
        'Fresh and fully cooked, with boiled or filtered water. No cut fruit from outside.',
      ),
      (
        'Medicines',
        'On time, every day. They stop the new cells from attacking the body.',
      ),
      (
        'Vaccines start again',
        'Your team will give a new plan, usually from 6 to 12 months after.',
      ),
    ],
    'Call the team at once for a temperature above 99°F, rash, loose stools, yellow eyes, cough or bleeding.',
    ['iap072'],
    'nurse',
    cond: Cond.known,
  ),
  Lesson(
    'after-cancer',
    'After cancer treatment ends',
    'childhood',
    3,
    [
      (
        'Checks go on',
        'About every 3 months in the first year, every 6 months for two more, then once a year.',
      ),
      (
        'Back to school',
        'Yes, and to sport and friends. Tell the teacher what happened.',
      ),
      (
        'Vaccines',
        'Usually from 6 months after the last chemotherapy. Your two doctors will plan it together.',
      ),
      (
        'Worry is normal',
        'The chance of return is highest in the first 2 years, and becomes rare after that.',
      ),
      (
        'Keep the summary',
        'A page with the medicines and doses given. Your child will need it as an adult.',
      ),
    ],
    'See the cancer team soon for fever that stays, new lumps, bruises, bone pain, headaches with vomiting, or weight loss.',
    ['iap073'],
    'paediatrician',
    cond: Cond.known,
  ),
  Lesson(
    'comfort-care',
    'When cure is not possible',
    'childhood',
    3,
    [
      (
        'Comfort is treatment',
        'Pain, breathlessness and fear can be eased. Ask for a palliative care team, at any stage. Strong medicines are safe when a doctor plans them.',
      ),
      (
        'Be together',
        'Favourite people, music, prayer, stories and touch. Let your child play and choose.',
      ),
      (
        'Talk honestly',
        'Children often know. Answer what they ask, in simple words, and say it is not their fault.',
      ),
      (
        'Brothers and sisters',
        'Include them. They need truth, time and someone to talk to.',
      ),
      (
        'You need care too',
        'Let others cook, drive and sit with you. Grief has no timetable.',
      ),
    ],
    'Call your team for pain that is not eased, hard breathing or a fit. If you feel you cannot go on, call Tele-MANAS on 14416.',
    ['iap101'],
    'counsellor',
    cond: Cond.known,
  ),
  Lesson(
    'early-late-puberty',
    'Early or late changes in the body',
    'development',
    3,
    [
      (
        'What is usual',
        'Girls start between 8 and 13 years, with breast buds. Boys start between 9 and 14, with growth of the testes.',
      ),
      (
        'Periods',
        'Come about 2 to 3 years after breast buds. Height goes on for a while after the first one.',
      ),
      (
        'Too early',
        'Breast buds before 8, or changes in a boy before 9. A simple check and an X-ray of the hand show if treatment is needed.',
      ),
      (
        'Too late',
        'No changes by 13 in a girl or 14 in a boy. It often runs in the family.',
      ),
      (
        'Be kind about it',
        'Children who are ahead or behind feel it every day. Tell them what is happening, and do not compare.',
      ),
    ],
    'See a doctor soon if changes come before 8 in a girl or 9 in a boy, or move very fast, or come with headaches or poor sight.',
    ['iap059', 'iapPuberty'],
    'paediatrician',
    from: 2500,
    to: 5800,
  ),
];
