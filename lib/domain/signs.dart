/// Things a woman may notice in a day. The number is what is stored, so the
/// order never changes; new ones go at the end.
const signs = <(int, String)>[
  (0, 'Cramps'),
  (1, 'Heavy bleeding'),
  (2, 'Spotting'),
  (3, 'Headache'),
  (4, 'Backache'),
  (5, 'Tender breasts'),
  (6, 'Bloating'),
  (7, 'Acne'),
  (8, 'Low mood'),
  (9, 'Irritable'),
  (10, 'Tired'),
  (11, 'Poor sleep'),
  (12, 'White discharge'),
  (13, 'Pain during sex'),
  (14, 'Nausea'),
  (15, 'Vomiting'),
  (16, 'Heartburn'),
  (17, 'Constipation'),
  (18, 'Leg cramps'),
  (19, 'Swollen feet'),
  (20, 'Passing urine often'),
  (21, 'Breathless on stairs'),
  (22, 'Sore stitches'),
  (23, 'Sore nipples'),
  (24, 'Leaking urine'),
  (25, 'Hot flushes'),
  (26, 'Felt good'),
];

const cycleSigns = [26, 0, 1, 2, 5, 6, 3, 4, 10, 11, 8, 9, 7, 12, 13, 25];
const pregnancySigns = [26, 14, 15, 16, 10, 11, 4, 18, 19, 17, 20, 21, 8];
const birthSigns = [26, 10, 11, 22, 23, 4, 17, 24, 8, 9];

String signName(int i) => signs.firstWhere((x) => x.$1 == i).$2;

/// First foods from an Indian kitchen. The last group holds the foods that
/// most often cause an allergy, which are best tried early, one at a time.
const firstFoods = <(String, List<String>)>[
  (
    'Grains and dal',
    [
      'Rice',
      'Ragi',
      'Moong dal',
      'Suji',
      'Oats',
      'Khichdi',
      'Idli',
      'Poha',
      'Dalia',
      'Chana',
    ],
  ),
  (
    'Vegetables',
    [
      'Carrot',
      'Pumpkin',
      'Potato',
      'Sweet potato',
      'Spinach',
      'Bottle gourd',
      'Beetroot',
      'Peas',
      'Tomato',
    ],
  ),
  ('Fruit', ['Banana', 'Papaya', 'Mango', 'Apple, cooked', 'Chikoo', 'Orange']),
  (
    'One at a time',
    [
      'Egg, well cooked',
      'Curd',
      'Groundnut paste',
      'Wheat',
      'Fish',
      'Sesame',
      'Paneer',
      'Soya',
      'Chicken',
      'Almond',
    ],
  ),
];
