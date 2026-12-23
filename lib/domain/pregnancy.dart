import 'models.dart';

/// Dating follows the 280-day rule from the last period.
abstract final class Pregnancy {
  static DateTime eddFromLmp(DateTime lmp) => addDays(lmp, 280);

  /// Completed days of pregnancy on [at].
  static int daysAt(DateTime edd, DateTime at) => 280 - daysBetween(at, edd);
  static int weeksAt(DateTime edd, DateTime at) => daysAt(edd, at) ~/ 7;
  static DateTime dateOf(DateTime edd, int week, [int d = 0]) =>
      addDays(edd, week * 7 + d - 280);
  static int trimester(int week) => week < 14 ? 1 : (week < 28 ? 2 : 3);
}

class WeekNote {
  const WeekNote(this.from, this.like, this.baby, this.you);
  final int from;
  final String like, baby, you;
}

/// Approximate length (cm) and weight (g) by completed week. Crown to rump
/// until week 19, crown to heel from week 20. Every baby differs.
const fetalSize = <int, (double, int)>{
  8: (1.6, 1), 9: (2.3, 2), 10: (3.1, 4), 11: (4.1, 7), 12: (5.4, 14), //
  13: (7.4, 23), 14: (8.7, 43), 15: (10.1, 70), 16: (11.6, 100), //
  17: (13, 140), 18: (14.2, 190), 19: (15.3, 240), 20: (25.6, 300), //
  21: (26.7, 360), 22: (27.8, 430), 23: (28.9, 501), 24: (30, 600), //
  25: (34.6, 660), 26: (35.6, 760), 27: (36.6, 875), 28: (37.6, 1005), //
  29: (38.6, 1153), 30: (39.9, 1319), 31: (41.1, 1502), 32: (42.4, 1702), //
  33: (43.7, 1918), 34: (45, 2146), 35: (46.2, 2383), 36: (47.4, 2622), //
  37: (48.6, 2859), 38: (49.8, 3083), 39: (50.7, 3288), 40: (51.2, 3462), //
};

const weekNotes = <WeekNote>[
  WeekNote(
    4,
    'a mustard seed',
    'The pregnancy has just settled into the womb. The placenta is beginning to form.',
    'A missed period may be the only sign. Tiredness and sore breasts are common.',
  ),
  WeekNote(
    6,
    'a pea',
    'The heart has started to beat, and the brain and spine are forming.',
    'Nausea often starts now. Small, frequent meals can help. Folic acid matters most in these weeks.',
  ),
  WeekNote(
    8,
    'a rajma bean',
    'Arms, legs, fingers and toes are taking shape.',
    'This is a good time for your first visit and first blood tests.',
  ),
  WeekNote(
    10,
    'a grape',
    'The main organs are in place and will now grow and mature.',
    'You may feel very tired. That usually eases after week 12.',
  ),
  WeekNote(
    12,
    'a lime',
    'Your baby can move, though you will not feel it yet.',
    'The first detailed scan happens between 11 and 14 weeks.',
  ),
  WeekNote(
    14,
    'a lemon',
    'Your baby can make faces and may suck a thumb.',
    'Energy often returns. Ask your doctor about daily iron, folic acid and calcium.',
  ),
  WeekNote(
    16,
    'an avocado',
    'Bones are hardening and hearing is developing.',
    'You may feel the first flutters between now and week 20.',
  ),
  WeekNote(
    18,
    'a bell pepper',
    'Your baby is stretching, rolling and swallowing.',
    'The detailed scan of your baby’s organs is due between 18 and 20 weeks.',
  ),
  WeekNote(
    20,
    'a banana',
    'Halfway. Eyebrows and hair are growing.',
    'Your bump is showing. Sleep on your side if that feels better.',
  ),
  WeekNote(
    22,
    'a papaya',
    'Your baby can hear your voice and other sounds.',
    'Talk, sing or read aloud. Backache is common; good support and gentle movement help.',
  ),
  WeekNote(
    24,
    'an ear of corn',
    'The lungs are developing. Your baby has regular times of sleeping and moving.',
    'You are getting to know your baby’s own pattern of movement. The sugar test is due between 24 and 28 weeks.',
  ),
  WeekNote(
    26,
    'a bottle gourd',
    'Eyes begin to open. Your baby responds to light and sound.',
    'Swollen feet at the end of the day are common. Sudden swelling of the face or hands is not: call your doctor.',
  ),
  WeekNote(
    28,
    'a brinjal the length of your forearm',
    'Your baby is putting on fat and practising breathing movements.',
    'The last stretch starts here. Visits become more frequent.',
  ),
  WeekNote(
    30,
    'a cabbage',
    'The brain is growing fast. Movements feel stronger.',
    'Heartburn and breathlessness are common. Eat small meals and rest when you can.',
  ),
  WeekNote(
    32,
    'a coconut',
    'Most babies start turning head down around now.',
    'A good time to plan the birth: where, how you will get there, and who comes with you.',
  ),
  WeekNote(
    34,
    'a muskmelon',
    'The lungs are nearly ready.',
    'Pack your hospital bag, and keep your records and blood group handy.',
  ),
  WeekNote(
    36,
    'a papaya, a large one',
    'Your baby is gaining weight quickly and settling lower.',
    'Learn the signs of labour. Keep one phone charged and transport arranged.',
  ),
  WeekNote(
    38,
    'a pumpkin',
    'Your baby is ready to be born any time now.',
    'Movements should not slow down near the end. If they do, go in the same day.',
  ),
  WeekNote(
    40,
    'a small jackfruit',
    'This is the week of your due date. Only a few babies arrive on the exact day.',
    'Stay in touch with your doctor and ask what happens if you go past your date.',
  ),
];

WeekNote noteFor(int week) =>
    weekNotes.lastWhere((n) => n.from <= week, orElse: () => weekNotes.first);
