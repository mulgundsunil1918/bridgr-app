import 'lessons.dart';
import 'myths.dart';

/// Meals from 6 months to 2 years. Ages, amounts, textures, food groups and
/// what to leave out follow the two Indian Academy of Pediatrics guides named
/// in [feedingRefs]. The guides name the foods; the recipes are ordinary home
/// cooking written to fit them.
const feedingRefs = <String, Ref>{
  'iapCf': Ref(
    'Indian Academy of Pediatrics',
    'Feeding a baby beyond 6 months, for parents',
    '2021',
    'https://iapindia.org/pdf/Ch-040-IAP-Parental-Guideline-Complementary-Feeding.pdf',
  ),
};

/// A child is in the last stage they have reached.
class FeedStage {
  const FeedStage(
    this.from,
    this.label,
    this.texture,
    this.look,
    this.meals,
    this.amount,
    this.level,
    this.snacks,
    this.slots,
  );

  /// Months.
  final int from;
  final String label, texture, look, meals, amount, snacks;

  /// How full to draw the 250 mL bowl.
  final double level;
  final List<String> slots;
}

const feedStages = [
  FeedStage(
    6,
    '6 to 8 months',
    'Mashed or thick porridge',
    'Smooth at first, then small soft lumps',
    '2 or 3 meals',
    'Start with 2 or 3 tablespoons',
    .17,
    'Breast milk whenever your baby wants it',
    ['Morning', 'Midday', 'Evening, if hungry'],
  ),
  FeedStage(
    9,
    '9 to 11 months',
    'Mashed, finely chopped, and pieces to pick up',
    'Soft lumps, and bits a small hand can hold',
    '3 or 4 meals',
    'Half a bowl (125 mL)',
    .5,
    '1 or 2 snacks, and breast milk',
    ['Breakfast', 'Lunch', 'Snack', 'Dinner'],
  ),
  FeedStage(
    12,
    '1 to 2 years',
    'Family food, chopped or mashed if needed',
    'What everyone eats, cut small',
    '3 or 4 meals',
    'Three quarters to one full bowl (250 mL)',
    .85,
    '1 or 2 snacks, and breast milk',
    ['Breakfast', 'Morning snack', 'Lunch', 'Evening snack', 'Dinner'],
  ),
];

FeedStage feedStageAt(num months) =>
    feedStages.lastWhere((x) => months >= x.from, orElse: () => feedStages[0]);

/// The seven groups. Four or more in a day is the aim.
enum FoodGroup {
  grain('Grains and roots', 'Rice, wheat, ragi, jowar, potato'),
  pulse('Dal and nuts', 'Any dal, chana, ground nuts and seeds'),
  orange('Orange and green', 'Carrot, pumpkin, mango, papaya, spinach'),
  other('Other fruit and vegetables', 'Banana, apple, peas, gourds'),
  milk('Milk foods', 'Curd, paneer, milk in cooking'),
  egg('Egg', 'Cooked until firm'),
  meat('Fish and meat', 'Soft, no bones');

  const FoodGroup(this.label, this.like);
  final String label, like;
}

enum DishKind {
  puree('Purées and mashes'),
  porridge('Porridges'),
  meal('Soft meals'),
  finger('Food to hold'),
  family('Family food');

  const DishKind(this.label);
  final String label;
}

/// 0 no egg or meat, 1 with egg, 2 with egg, fish and meat.
const diets = ['Vegetarian', 'With egg', 'With egg, fish and meat'];

class Dish {
  const Dish(
    this.id,
    this.name,
    this.kind,
    this.from,
    this.groups,
    this.foods,
    this.makes,
    this.minutes,
    this.needs,
    this.steps,
    this.right, {
    this.later = '',
    this.care = '',
    this.diet = 0,
  });
  final String id, name;
  final DishKind kind;

  /// Months.
  final int from;
  final List<FoodGroup> groups;

  /// The names these foods have in the list of first foods.
  final List<String> foods;
  final String makes;
  final int minutes;
  final List<(String, String)> needs;
  final List<String> steps;

  /// How it should look when it is ready.
  final String right;

  /// How to change it as the child grows, and what to be careful of.
  final String later, care;
  final int diet;
}

const _g = FoodGroup.grain,
    _p = FoodGroup.pulse,
    _o = FoodGroup.orange,
    _f = FoodGroup.other,
    _m = FoodGroup.milk,
    _e = FoodGroup.egg,
    _n = FoodGroup.meat;

const _ghee = ('Ghee or oil', '1 teaspoon');

const dishes = <Dish>[
  // Purées and mashes
  Dish(
    'banana',
    'Banana mash',
    DishKind.puree,
    6,
    [_f],
    ['Banana'],
    '3 tablespoons',
    3,
    [('Ripe banana', 'half')],
    [
      'Wash your hands and the banana before you peel it.',
      'Mash with a clean fork until no lumps are left.',
      'If it is too stiff, loosen it with a little breast milk.',
      'Give it at once. It turns brown if kept.',
    ],
    'Smooth and sticky. It holds on the spoon.',
    later: 'From 8 months, give long soft pieces to hold.',
  ),
  Dish(
    'papaya',
    'Papaya mash',
    DishKind.puree,
    6,
    [_o],
    ['Papaya'],
    '3 tablespoons',
    5,
    [('Ripe papaya', '1 slice')],
    [
      'Wash the fruit, peel it and scrape out every seed.',
      'Mash with a fork, or press it through a strainer.',
      'Give it fresh.',
    ],
    'Soft and thick, not runny.',
    later:
        'Ripe mango and chikoo are made the same way. Take out the stone and the seeds.',
  ),
  Dish(
    'apple',
    'Cooked apple purée',
    DishKind.puree,
    6,
    [_f],
    ['Apple, cooked'],
    '4 tablespoons',
    15,
    [('Apple', '1'), ('Water', '3 tablespoons')],
    [
      'Wash, peel and core the apple. Cut it into small cubes.',
      'Steam it, or simmer in the water with a lid on, for 10 minutes until a spoon cuts through it.',
      'Mash it, or grind it with the water left in the pan.',
      'Cool until it is just warm on the inside of your wrist.',
    ],
    'Smooth and thick. It slides off the spoon slowly.',
    later: 'Pear is made the same way.',
    care:
        'Raw apple is hard and can choke. Cook it or grate it finely in the early years.',
  ),
  Dish(
    'pumpkin',
    'Pumpkin purée',
    DishKind.puree,
    6,
    [_o],
    ['Pumpkin'],
    '4 tablespoons',
    20,
    [('Yellow pumpkin', '3 or 4 cubes'), _ghee],
    [
      'Wash the pumpkin. Cut off the skin and take out the seeds.',
      'Steam for 12 to 15 minutes, or give it 2 whistles in a cooker, until it falls apart.',
      'Mash or sieve it. Use a spoon of the cooking water if it is dry.',
      'Stir in the ghee and cool.',
    ],
    'Bright, smooth and thick.',
    later: 'Mix it into khichdi or ragi porridge.',
  ),
  Dish(
    'carrot',
    'Carrot purée',
    DishKind.puree,
    6,
    [_o],
    ['Carrot'],
    '4 tablespoons',
    20,
    [('Carrot', '1'), _ghee],
    [
      'Wash and peel the carrot. Slice it thinly.',
      'Steam for 15 minutes, or 3 whistles in a cooker, until very soft.',
      'Grind or sieve it with 1 or 2 spoons of the cooking water.',
      'Stir in the ghee and cool.',
    ],
    'No bits you can feel between two fingers.',
    later: 'Beetroot and bottle gourd are made the same way.',
    care:
        'Never give raw carrot sticks or slices. They can block the windpipe.',
  ),
  Dish(
    'sweetpotato',
    'Sweet potato mash',
    DishKind.puree,
    6,
    [_g, _o],
    ['Sweet potato'],
    '4 tablespoons',
    20,
    [('Sweet potato, the orange kind if you can', 'half'), _ghee],
    [
      'Scrub it well. Boil or pressure cook it in its skin until soft.',
      'Peel it and pull out any strings.',
      'Mash with the ghee and a spoon of warm water or breast milk.',
    ],
    'Creamy, with no strings.',
    later: 'From 8 months, cut it into soft fingers to hold.',
  ),
  Dish(
    'potatopeas',
    'Potato and pea mash',
    DishKind.puree,
    6,
    [_g, _f],
    ['Potato', 'Peas'],
    '5 tablespoons',
    20,
    [('Potato', '1 small'), ('Peas, fresh', '1 tablespoon'), _ghee],
    [
      'Wash and peel the potato. Boil it with the peas until both are very soft.',
      'Press the peas through a strainer to leave the skins behind.',
      'Mash everything together with the ghee and a little cooking water.',
    ],
    'Thick and even, with no pea skins.',
    care: 'Flatten or mash peas until your child can chew well.',
  ),
  // Porridges
  Dish(
    'rice',
    'Smooth rice porridge',
    DishKind.porridge,
    6,
    [_g],
    ['Rice'],
    '4 tablespoons',
    25,
    [('Rice', '2 tablespoons'), ('Water', '1 cup'), _ghee],
    [
      'Wash the rice in clean water two or three times.',
      'Cook it with the water until the grains break when pressed.',
      'Mash or grind it. Do not throw the water away, and do not give the water alone.',
      'Stir in the ghee.',
    ],
    'Thick and smooth. Tilt the spoon and it stays.',
    later: 'After a few days, cook it with moong dal.',
  ),
  Dish(
    'dalrice',
    'Rice and moong dal mash',
    DishKind.porridge,
    6,
    [_g, _p],
    ['Rice', 'Moong dal'],
    '6 tablespoons',
    25,
    [
      ('Rice', '2 tablespoons'),
      ('Moong dal, washed', '1 tablespoon'),
      ('Water', '1 cup'),
      _ghee,
    ],
    [
      'Wash the rice and dal together. Two parts grain to one part dal is the rule to remember.',
      'Pressure cook with the water for 4 whistles, until very soft.',
      'Mash with the back of a spoon while it is hot. Sieve it for the first few meals.',
      'Stir in the ghee and cool until warm.',
    ],
    'Like soft butter. It should not run.',
    later: 'Leave small lumps after a few weeks. Use any other dal in turn.',
  ),
  Dish(
    'ragi',
    'Ragi porridge',
    DishKind.porridge,
    6,
    [_g],
    ['Ragi'],
    '5 tablespoons',
    10,
    [('Ragi flour', '1 tablespoon, heaped'), ('Water', '1 cup'), _ghee],
    [
      'Mix the flour with a little cold water until no lumps are left.',
      'Boil the rest of the water. Pour in the paste, stirring all the time.',
      'Cook on a low flame for 6 to 8 minutes, until it is dark and shiny.',
      'Take it off the flame. Stir in the ghee and cool.',
    ],
    'Thick enough to coat the spoon. It thickens more as it cools.',
    later: 'Add mashed banana, or cook it with milk.',
    care: 'Raw flour upsets the stomach. Cook until the raw smell is gone.',
  ),
  Dish(
    'suji',
    'Suji porridge',
    DishKind.porridge,
    6,
    [_g],
    ['Suji', 'Wheat'],
    '5 tablespoons',
    12,
    [('Suji', '1 tablespoon, heaped'), ('Water', '1 cup'), _ghee],
    [
      'Warm the ghee. Roast the suji on a low flame until it smells nutty. Do not let it brown.',
      'Pour in hot water slowly, stirring so that no lumps form.',
      'Cook for 5 minutes until the grains swell and soften.',
    ],
    'Thick and soft, with no hard grains.',
    later: 'Cook it with milk, and add mashed fruit.',
    care:
        'Suji is wheat. The first time, give a little and watch for a rash or vomiting.',
  ),
  Dish(
    'homemix',
    'Home cereal mix',
    DishKind.porridge,
    6,
    [_g, _p],
    ['Rice', 'Moong dal'],
    'Dry mix for about 12 meals',
    40,
    [
      ('Rice, or wheat, or ragi', '1 cup'),
      ('Moong dal or roasted chana dal', 'half a cup'),
    ],
    [
      'Wash the grain and dal separately. Dry them fully on a clean cloth.',
      'Roast each one on a low flame until it smells good. Cool them.',
      'Grind to a fine powder and sieve. Keep it in a clean, dry, airtight jar.',
      'For a meal, mix 2 tablespoons with cold water, then cook in 1 cup of water for 8 to 10 minutes, stirring.',
      'Finish with a teaspoon of ghee.',
    ],
    'A smooth, thick porridge that stays on the spoon.',
    later: 'Stir in a spoon of any vegetable purée.',
    care:
        'Make a small amount at a time. Throw it away if it smells old or has insects.',
  ),
  Dish(
    'dalia',
    'Dalia with vegetables',
    DishKind.porridge,
    8,
    [_g, _p, _o],
    ['Dalia', 'Moong dal', 'Carrot', 'Wheat'],
    '1 small bowl',
    25,
    [
      ('Dalia (broken wheat)', '2 tablespoons'),
      ('Moong dal', '1 tablespoon'),
      ('Carrot or pumpkin, grated', '1 tablespoon'),
      ('Water', '1 and a half cups'),
      _ghee,
    ],
    [
      'Roast the dalia lightly in the ghee.',
      'Wash the dal. Add the dal, vegetable and water.',
      'Pressure cook for 4 whistles until soft.',
      'Mash it a little, leaving soft lumps.',
    ],
    'Soft lumps that break when pressed with the tongue.',
  ),
  // Soft meals
  Dish(
    'khichdi',
    'Vegetable khichdi',
    DishKind.meal,
    7,
    [_g, _p, _o],
    ['Rice', 'Moong dal', 'Khichdi', 'Carrot'],
    '1 bowl',
    25,
    [
      ('Rice', '2 tablespoons'),
      ('Moong or masoor dal', '1 tablespoon'),
      ('Carrot, pumpkin or spinach, chopped fine', '2 tablespoons'),
      ('Water', '1 and a half cups'),
      _ghee,
    ],
    [
      'Wash the rice and dal. Wash and chop the vegetables.',
      'Put everything but the ghee in a cooker with the water. A pinch of turmeric or jeera is fine.',
      'Cook for 4 or 5 whistles, until it is very soft.',
      'Mash it to suit the age. Top with the ghee.',
    ],
    'Thick and moist. Not watery, not dry.',
    later:
        'At one year, take out your child’s share before you add salt and chilli to the family’s.',
  ),
  Dish(
    'curdrice',
    'Curd rice',
    DishKind.meal,
    7,
    [_g, _m],
    ['Rice', 'Curd'],
    '1 small bowl',
    5,
    [('Soft cooked rice', '4 tablespoons'), ('Fresh curd', '3 tablespoons')],
    [
      'Mash warm, soft rice well.',
      'Let it cool, then mix in fresh curd that is not sour.',
      'Give it straight away. Do not leave it out.',
    ],
    'Creamy, and it holds on the spoon.',
    later: 'Add grated cooked carrot or mashed banana.',
    care:
        'Curd is a milk food. The first time, give a little and watch for a reaction.',
  ),
  Dish(
    'spinachdal',
    'Spinach dal with rice',
    DishKind.meal,
    7,
    [_g, _p, _o],
    ['Rice', 'Moong dal', 'Spinach'],
    '1 bowl',
    25,
    [
      ('Spinach leaves', 'a small handful'),
      ('Toor or moong dal', '2 tablespoons'),
      ('Soft cooked rice', '4 tablespoons'),
      _ghee,
    ],
    [
      'Wash the leaves in three changes of water. Take off thick stems and chop fine.',
      'Cook the washed dal until soft. Add the spinach and cook 5 minutes more.',
      'Mash it, mix with the rice and add the ghee.',
      'A few drops of lemon at the end help the body take in the iron.',
    ],
    'Green, thick and well mixed, with no long strings of leaf.',
    care: 'Give it the same day. Do not keep cooked spinach overnight.',
  ),
  Dish(
    'chana',
    'Soft chana mash',
    DishKind.meal,
    9,
    [_p, _g, _f],
    ['Potato', 'Chana'],
    '1 small bowl',
    40,
    [
      ('Kabuli or brown chana, soaked overnight', '2 tablespoons'),
      ('Potato', '1 small'),
      ('Tomato', '1 small'),
      _ghee,
    ],
    [
      'Throw away the soaking water. Pressure cook the chana until it squashes easily.',
      'Rub off the skins.',
      'Cook the chopped tomato in the ghee until soft. Add the boiled potato and the chana.',
      'Mash well. Loosen with a little warm water.',
    ],
    'Soft all through, with no whole chana left.',
    later: 'Rajma and dried peas are made the same way.',
    care: 'Whole chana can choke. Mash every one.',
  ),
  Dish(
    'eggmash',
    'Egg and potato mash',
    DishKind.meal,
    6,
    [_e, _g],
    ['Egg, well cooked', 'Potato'],
    '5 tablespoons',
    20,
    [('Egg', '1'), ('Potato', '1 small'), _ghee],
    [
      'Boil the egg for 10 to 12 minutes, until white and yolk are both firm.',
      'Boil the potato until soft.',
      'Mash both together with the ghee and a little warm water.',
    ],
    'Soft and moist, with no big pieces of egg white.',
    care:
        'The first time, give a teaspoon in the morning and watch for two hours. Never give raw or runny egg.',
    diet: 1,
  ),
  Dish(
    'fishrice',
    'Fish and rice mash',
    DishKind.meal,
    7,
    [_n, _g],
    ['Fish', 'Rice'],
    '1 small bowl',
    20,
    [
      ('Fresh fish with few bones', '1 small piece'),
      ('Soft cooked rice', '4 tablespoons'),
      _ghee,
    ],
    [
      'Wash the fish. Steam or simmer it for 10 minutes, until it flakes.',
      'Take it apart with clean fingers and pull out every bone. Then check again.',
      'Mash it with the rice, the ghee and a little of the cooking water.',
    ],
    'Flaky and moist.',
    care:
        'Feel for bones twice. The first time, give a little and watch for a reaction.',
    diet: 2,
  ),
  Dish(
    'chicken',
    'Chicken and vegetable mash',
    DishKind.meal,
    7,
    [_n, _g, _o],
    ['Chicken', 'Carrot', 'Potato'],
    '1 bowl',
    35,
    [
      ('Chicken without bone', '2 small pieces'),
      ('Carrot', 'half'),
      ('Potato', '1 small'),
      _ghee,
    ],
    [
      'Wash your hands, the knife and the board before and after touching raw chicken.',
      'Cut everything small. Pressure cook with a cup of water for 5 whistles, until no pink is left.',
      'Grind or shred the chicken very fine. Mash the vegetables.',
      'Mix with the cooking water and the ghee.',
    ],
    'Smooth or finely shredded, never in chunks.',
    diet: 2,
  ),
  Dish(
    'idli',
    'Idli soaked in dal',
    DishKind.meal,
    8,
    [_g, _p, _o],
    ['Idli', 'Moong dal', 'Carrot'],
    '1 idli',
    10,
    [
      ('Fresh soft idli', '1'),
      ('Thick dal with vegetables', 'half a cup'),
      _ghee,
    ],
    [
      'Break the warm idli into small pieces.',
      'Pour the hot dal over it. Leave for 5 minutes to soak.',
      'Mash for a younger baby. Leave soft bits after 9 months.',
      'Add the ghee.',
    ],
    'Spongy and wet through.',
    later: 'A one-year-old can hold a piece and dip it.',
  ),
  Dish(
    'chapati',
    'Chapati softened in dal',
    DishKind.meal,
    9,
    [_g, _p, _f],
    ['Wheat', 'Moong dal', 'Bottle gourd'],
    '1 small bowl',
    10,
    [
      ('Fresh soft chapati', 'half to one'),
      ('Thick dal cooked with bottle gourd', 'half a cup'),
      _ghee,
    ],
    [
      'Tear the chapati into very small pieces. Take off any hard edges.',
      'Soak them in the hot dal for 10 minutes.',
      'Mash with your fingers or a spoon. Add the ghee.',
    ],
    'No dry pieces. It breaks up without chewing.',
  ),
  // Food to hold
  Dish(
    'vegsticks',
    'Steamed vegetable fingers',
    DishKind.finger,
    8,
    [_o, _f],
    ['Carrot', 'Bottle gourd'],
    '6 to 8 fingers',
    20,
    [
      ('Carrot, pumpkin, bottle gourd or beans', '1 cup'),
      ('Ghee', 'a few drops'),
    ],
    [
      'Wash and peel. Cut into sticks as long as your finger.',
      'Steam for 15 to 20 minutes.',
      'Test one: it must squash flat between your thumb and finger.',
      'Cool, and put two or three at a time on your baby’s plate.',
    ],
    'Holds its shape, but squashes easily.',
    care:
        'Sit with your baby the whole time. If it does not squash, steam it longer.',
  ),
  Dish(
    'fruitfingers',
    'Soft fruit fingers',
    DishKind.finger,
    8,
    [_o, _f],
    ['Mango', 'Banana', 'Chikoo'],
    '1 small plate',
    5,
    [('Ripe mango, banana, chikoo or papaya', 'a few slices')],
    [
      'Wash the fruit before you cut it.',
      'Take off the skin, seeds and stone.',
      'Cut long pieces that stick out of a small fist.',
    ],
    'Ripe enough to squash with your tongue.',
    care:
        'Cut grapes in quarters, longways, and take out the seeds. Never give a whole grape.',
  ),
  Dish(
    'ragidosa',
    'Ragi dosa strips',
    DishKind.finger,
    8,
    [_g, _p],
    ['Ragi', 'Idli'],
    '2 small dosas',
    15,
    [
      ('Ragi flour', '2 tablespoons'),
      ('Idli or dosa batter', '3 tablespoons'),
      ('Oil or ghee', '1 teaspoon'),
    ],
    [
      'Mix the flour into the batter with a little water. Rest it for 10 minutes.',
      'Pour a small thick dosa on a warm pan. Cover it and cook on a low flame.',
      'Turn it once. Keep it soft, not crisp.',
      'Cool, and cut into strips.',
    ],
    'Soft enough to tear with two fingers.',
    later: 'Add grated carrot or chopped spinach to the batter.',
  ),
  Dish(
    'paneer',
    'Soft paneer fingers',
    DishKind.finger,
    9,
    [_m],
    ['Paneer'],
    '4 fingers',
    5,
    [('Fresh paneer', '1 small slice'), ('Ghee', 'a few drops')],
    [
      'Soak the paneer in hot water for 5 minutes so that it softens.',
      'Cut it into thin fingers, or crumble it.',
      'Warm in the ghee if you like. Do not fry it hard.',
    ],
    'Soft and moist, not rubbery.',
    care: 'Use paneer that is fresh and has been kept cold.',
  ),
  Dish(
    'eggpieces',
    'Boiled egg pieces',
    DishKind.finger,
    9,
    [_e],
    ['Egg, well cooked'],
    '1 egg',
    15,
    [('Egg', '1')],
    [
      'Boil for 10 to 12 minutes until firm all through.',
      'Cool it, and peel it with clean hands.',
      'Cut it into small pieces, or quarters to hold.',
    ],
    'Firm white and firm yolk.',
    care: 'Dry yolk can stick in the mouth. Offer sips of water with it.',
    diet: 1,
  ),
  Dish(
    'nutcurd',
    'Banana curd with groundnut powder',
    DishKind.finger,
    9,
    [_m, _p, _f],
    ['Curd', 'Groundnut paste', 'Banana'],
    '1 small bowl',
    10,
    [
      ('Fresh curd', 'half a cup'),
      ('Banana', 'half'),
      ('Groundnuts, roasted and skinned', '1 tablespoon'),
    ],
    [
      'Grind the groundnuts to a fine powder. Sieve out any bits.',
      'Mash the banana.',
      'Mix both into the curd.',
    ],
    'Creamy, with no gritty pieces.',
    later: 'Ground almond, cashew or sesame can take the place of groundnut.',
    care:
        'Whole or broken nuts can choke a child under 5. Powder or paste only. Try groundnut alone first, a little at a time.',
  ),
  // Family food
  Dish(
    'upma',
    'Vegetable upma',
    DishKind.family,
    12,
    [_g, _o, _f],
    ['Suji', 'Carrot', 'Peas', 'Wheat'],
    '1 bowl',
    20,
    [
      ('Suji', '3 tablespoons'),
      ('Carrot, peas and beans, chopped fine', '3 tablespoons'),
      ('Water', '1 cup'),
      _ghee,
    ],
    [
      'Roast the suji on a low flame and set it aside.',
      'Cook the vegetables in the ghee with a little water until soft.',
      'Add the water and bring it to a boil. Pour in the suji slowly, stirring.',
      'Cover and cook for 4 minutes. Press the peas flat.',
    ],
    'Soft and moist enough to scoop.',
  ),
  Dish(
    'poha',
    'Soft poha with peas',
    DishKind.family,
    12,
    [_g, _f, _p],
    ['Poha', 'Peas', 'Groundnut paste'],
    '1 bowl',
    15,
    [
      ('Thick poha', 'half a cup'),
      ('Peas and potato, cooked soft', '3 tablespoons'),
      ('Groundnut powder', '1 teaspoon'),
      _ghee,
    ],
    [
      'Rinse the poha in a strainer. Leave it for 5 minutes to soften.',
      'Warm the ghee with a pinch of turmeric. Add the vegetables.',
      'Add the poha. Sprinkle water, cover, and steam for 3 minutes.',
      'Stir in the groundnut powder and a few drops of lemon.',
    ],
    'Soft flakes, not dry ones.',
    care: 'Leave whole groundnuts out of your child’s share.',
  ),
  Dish(
    'paratha',
    'Soft vegetable paratha',
    DishKind.family,
    12,
    [_g, _o, _m],
    ['Wheat', 'Spinach', 'Curd'],
    '2 small parathas',
    20,
    [
      ('Wheat flour', 'half a cup'),
      ('Spinach or methi, chopped fine, or grated carrot', '3 tablespoons'),
      ('Curd', '2 tablespoons, and some to dip'),
      _ghee,
    ],
    [
      'Mix the flour, vegetable and curd into a soft dough. Rest it for 10 minutes.',
      'Roll it small and a little thick.',
      'Cook on a medium flame with the ghee. Keep it soft.',
      'Cut into strips. Give it with curd.',
    ],
    'Folds without cracking.',
  ),
  Dish(
    'bhurji',
    'Soft egg bhurji with chapati',
    DishKind.family,
    12,
    [_e, _g, _f],
    ['Egg, well cooked', 'Wheat', 'Tomato'],
    '1 bowl',
    10,
    [
      ('Egg', '1'),
      ('Tomato and onion, chopped fine', '2 tablespoons'),
      ('Soft chapati', '1'),
      _ghee,
    ],
    [
      'Cook the onion and tomato in the ghee until soft.',
      'Add the beaten egg. Stir until no wet egg is left.',
      'Give with small pieces of soft chapati.',
    ],
    'Cooked through, but not dry.',
    diet: 1,
  ),
  Dish(
    'kheer',
    'Date and rice kheer',
    DishKind.family,
    12,
    [_g, _m, _p],
    ['Rice', 'Almond'],
    '1 bowl',
    40,
    [
      ('Rice', '2 tablespoons'),
      ('Milk', '1 and a half cups'),
      ('Dates without stones, soaked', '3'),
      ('Almond or cashew powder', '1 teaspoon'),
    ],
    [
      'Wash and soak the rice for 20 minutes. Crush it a little.',
      'Simmer it in the milk, stirring, until thick and soft.',
      'Grind the soaked dates to a paste. Stir them in off the flame.',
      'Add the nut powder and cool.',
    ],
    'Thick and creamy. The dates make it sweet, so it needs no sugar.',
    care: 'Take the stone out of every date.',
  ),
];

Dish? dish(String id) => dishes.where((d) => d.id == id).firstOrNull;

/// One new food at a time, in this order. Each names the food as it is called
/// in the list of first foods, and the dish that brings it in.
const firstSteps = <(String, String)>[
  ('Rice', 'rice'),
  ('Banana', 'banana'),
  ('Moong dal', 'dalrice'),
  ('Carrot', 'carrot'),
  ('Ragi', 'ragi'),
  ('Curd', 'curdrice'),
  ('Pumpkin', 'pumpkin'),
  ('Egg, well cooked', 'eggmash'),
];

/// What each slot may hold, by stage. The day of the week picks one.
const _pools = <int, List<List<String>>>{
  6: [
    ['ragi', 'suji', 'homemix', 'rice', 'eggmash'],
    [
      'khichdi',
      'dalrice',
      'spinachdal',
      'chicken',
      'dalrice',
      'khichdi',
      'fishrice',
    ],
    [
      'papaya',
      'curdrice',
      'pumpkin',
      'banana',
      'sweetpotato',
      'apple',
      'carrot',
    ],
  ],
  9: [
    ['idli', 'dalia', 'ragidosa', 'homemix', 'suji', 'eggpieces', 'idli'],
    [
      'khichdi',
      'spinachdal',
      'fishrice',
      'chapati',
      'chicken',
      'khichdi',
      'spinachdal',
    ],
    ['nutcurd', 'fruitfingers', 'paneer', 'fruitfingers', 'nutcurd'],
    ['curdrice', 'chana', 'eggmash', 'dalia', 'potatopeas', 'chapati'],
  ],
  12: [
    ['upma', 'bhurji', 'idli', 'paratha', 'poha', 'ragidosa', 'dalia'],
    ['fruitfingers', 'nutcurd', 'banana', 'paneer'],
    [
      'khichdi',
      'chicken',
      'chapati',
      'spinachdal',
      'fishrice',
      'curdrice',
      'chana',
    ],
    ['nutcurd', 'eggpieces', 'fruitfingers', 'kheer', 'vegsticks'],
    [
      'spinachdal',
      'paratha',
      'chana',
      'khichdi',
      'chapati',
      'eggmash',
      'dalia',
    ],
  ],
};

/// Whether a dish suits the family and the child. [avoid] holds foods the
/// child has reacted to.
bool suits(Dish d, {required int diet, Set<String> avoid = const {}}) =>
    d.diet <= diet && !d.foods.any(avoid.contains);

/// The dishes for one day, a slot at a time. No dish comes twice in a day, and
/// the last open slot is chosen to bring the day up to four food groups.
List<Dish> menuFor(
  FeedStage stage,
  int weekday, {
  int diet = 0,
  Set<String> avoid = const {},
}) {
  final out = <Dish>[];
  final pools = _pools[stage.from]!;
  for (final (i, ids) in pools.indexed) {
    bool ok(Dish d) =>
        suits(d, diet: diet, avoid: avoid) &&
        d.from < stage.from + 3 &&
        !out.contains(d);
    var list = [for (final id in ids.toSet()) dish(id)!].where(ok).toList();
    if (list.isEmpty) list = dishes.where(ok).toList();
    if (list.isEmpty) continue;
    var pick = list[(weekday - 1 + i) % list.length];
    if (i == pools.length - 1) {
      int groups(Dish d) => groupsIn([...out, d]).length;
      if (groups(pick) < 4) {
        pick = [
          ...list,
          ...dishes.where(ok),
        ].firstWhere((d) => groups(d) >= 4, orElse: () => pick);
      }
    }
    out.add(pick);
  }
  return out;
}

Set<FoodGroup> groupsIn(Iterable<Dish> list) => {
  for (final d in list) ...d.groups,
};

/// Leave out, and until when.
const notYet = <(String, String)>[
  (
    'Honey, ghutti and gripe water',
    'Not before 1 year. Honey can carry a germ that paralyses babies.',
  ),
  (
    'Salt and sugar',
    'None before 1 year, and as little as you can before 2. Food tastes new to your baby without them.',
  ),
  (
    'Whole nuts, grapes, raw carrot, popcorn',
    'They can block the windpipe. Grind, cook or cut them small.',
  ),
  (
    'Juice, cold drinks, tea and coffee',
    'Not before 2 years. Give the whole fruit, and plain water with meals.',
  ),
  (
    'Animal milk as a drink',
    'Not before 1 year. Using a little in cooking is fine from 6 months.',
  ),
  (
    'Biscuits, chips, noodles, packet cereal, sweets',
    'They fill the stomach and leave little room for real food.',
  ),
  (
    'Watery dal, rice water, thin soups',
    'They fill a small stomach with water. Make it thick.',
  ),
  (
    'Feeding bottles',
    'Hard to clean, and a common cause of loose motions. Use a cup or a spoon.',
  ),
];

/// Signs that a baby of about six months is ready.
const readySigns = [
  'Holds the head up steadily, and sits with a little help',
  'Brings hands and toys to the mouth',
  'Watches you eat and leans towards the food',
  'No longer pushes food straight back out with the tongue',
];

const feedingLessons = <Lesson>[
  Lesson(
    'feed-ready',
    'Is my baby ready for food?',
    'childhood',
    2,
    [
      (
        'After 6 full months',
        'That is 180 days. Until then breast milk is enough, even in hot weather. After that it no longer gives all the energy and iron a baby needs.',
      ),
      (
        'What you will see',
        'A steady head, hands and toys going to the mouth, and food no longer pushed out by the tongue.',
      ),
      (
        'Do not wait much longer',
        'Around this age babies learn to chew and to like new tastes. Starting late can make eating harder later.',
      ),
      (
        'Breast milk goes on',
        'For 2 years or more. Food is added to it. It does not take its place.',
      ),
    ],
    'Ask your doctor first if your baby was born early, does not hold the head up by 6 months, or coughs and chokes on milk.',
    ['iapCf', 'iapFeed'],
    'nutrition',
    from: 120,
    to: 240,
  ),
  Lesson(
    'puree',
    'How to make a purée',
    'childhood',
    3,
    [
      (
        'Wash, peel and cook until very soft',
        'Wash your hands and tools with soap, then the food. Take out seeds and cut it small. Steaming or a pressure cooker keeps more goodness than boiling in a lot of water.',
      ),
      (
        'Mash, then sieve or grind',
        'A fork or a steel sieve is enough. Add the cooking water a spoon at a time. Ripe banana and papaya need no cooking.',
      ),
      (
        'Check the spoon',
        'Tilt it. The purée should stay, or drop slowly. If it runs off, it is too thin.',
      ),
      (
        'Add a little ghee or oil, and cool',
        'Test it on the inside of your wrist. No salt, sugar or honey. Use it within 2 hours if you have no fridge, and throw away what is left in your baby’s bowl.',
      ),
      (
        'Make it lumpier each week',
        'Smooth food is only for the first few weeks. By 9 to 10 months your baby should be used to lumps.',
      ),
    ],
    'Go now for swelling of the face, trouble breathing or repeated vomiting after a new food. See a doctor if your baby gags or chokes at most meals.',
    ['iapCf', 'iapFeed'],
    'nutrition',
    from: 150,
    to: 330,
  ),
  Lesson(
    'feed-thick',
    'Is it thick enough?',
    'childhood',
    1,
    [
      (
        'A baby’s stomach is small',
        'Dal water, rice water and thin soup fill it without feeding it.',
      ),
      (
        'The spoon test',
        'Tilt the spoon. Good food stays on or falls slowly. If it pours, cook it longer or mash in more rice, dal or potato.',
      ),
      (
        'Thick can still be smooth',
        'From 6 to 9 months, make it thick and well mashed. After that, leave soft lumps.',
      ),
    ],
    'See a doctor if your baby gags or chokes on most feeds, or is not gaining weight.',
    ['iapCf', 'iapFeed'],
    'nutrition',
    from: 170,
    to: 420,
  ),
  Lesson(
    'feed-rich',
    'More goodness in every spoon',
    'childhood',
    2,
    [
      (
        'Two parts grain, one part dal',
        'Rice, wheat or ragi with any dal. Together they give a full protein, as good as costly powders.',
      ),
      (
        'A teaspoon of ghee, oil or butter',
        'It adds energy without adding bulk. Go easy if your child is already heavy for their height.',
      ),
      (
        'Ground nuts and seeds',
        'A spoon of fine groundnut, almond or sesame powder, once your baby has tried it alone.',
      ),
      (
        'Something green, yellow, orange or red',
        'Spinach, pumpkin, carrot, papaya or mango in every main meal.',
      ),
      (
        'What about sugar and jaggery?',
        'IAP allows a little for energy. WHO advises none in the first 2 years, so our recipes use ghee, fruit and dates instead.',
      ),
    ],
    'Have your baby weighed and measured at each vaccine visit. A flat or falling line on the growth chart needs a doctor.',
    ['iapCf', 'iapFeed', 'whoFood'],
    'nutrition',
    from: 180,
    to: 730,
  ),
  Lesson(
    'feed-malt',
    'Sprouted flour, step by step',
    'childhood',
    2,
    [
      (
        'Why sprout?',
        'Porridge from sprouted grain stays soft with less water, so your baby gets more food in each spoon.',
      ),
      (
        'Soak and sprout',
        'Wash ragi, wheat or moong. Soak it overnight, drain, and tie it in a clean damp cloth for 1 or 2 days until small shoots appear. Throw it away if it is slimy, sour or mouldy.',
      ),
      (
        'Dry, roast and grind',
        'Dry it fully in the sun under a thin cloth. Roast it lightly, rub off the shoots, grind it fine and sieve.',
      ),
      (
        'Use',
        'Cook 1 or 2 tablespoons like ragi porridge, or stir a teaspoon into any thick porridge while it cooks.',
      ),
    ],
    'See a doctor for loose motions or vomiting after a new food, or if your baby is not gaining weight.',
    ['iapCf', 'iapFeed'],
    'nutrition',
    from: 170,
    to: 730,
  ),
  Lesson(
    'feed-clean',
    'Clean hands, safe food',
    'childhood',
    2,
    [
      (
        'Soap, every time',
        'Wash your hands before cooking, before feeding and after the toilet. Wash your baby’s hands too.',
      ),
      (
        'Cook fresh and cover it',
        'Without a fridge, give food within 2 hours. From the fridge, heat it until it steams, then cool it.',
      ),
      (
        'Bowl, spoon and cup',
        'Keep a clean set for your child. Bottles are hard to clean and often cause loose motions.',
      ),
      (
        'Water',
        'Boil it or filter it. Keep it covered, and use a clean ladle. Offer sips with meals.',
      ),
    ],
    'See a doctor for loose motions with blood, vomiting everything, or a sleepy child who passes little urine. Start ORS on the way.',
    ['iapCf', 'iapFeed'],
    'nutrition',
    from: 170,
    to: 1100,
  ),
  Lesson(
    'feed-groups',
    'Seven food groups, four a day',
    'childhood',
    2,
    [
      (
        'The seven',
        'Grains and roots. Dal and nuts. Orange and green fruit and vegetables. Other fruit and vegetables. Milk foods. Egg. Fish and meat.',
      ),
      (
        'Aim for four or more each day',
        'Khichdi with carrot already has three. Add curd or a banana and you have four.',
      ),
      (
        'Vegetarian is fine',
        'Mix grains with dal, and add curd, nuts, greens and fruit. Egg and fish are good if your family eats them, but not a must.',
      ),
      (
        'Local and in season',
        'Banana, papaya, guava and greens do as much as costly imported fruit.',
      ),
    ],
    'Ask a doctor about a child who eats only one or two foods for weeks, or who looks pale.',
    ['iapCf'],
    'nutrition',
    from: 180,
    to: 1100,
  ),
  Lesson(
    'feed-own',
    'Letting your baby feed themselves',
    'childhood',
    2,
    [
      (
        'Food to hold from about 8 months',
        'Soft pieces as long as your finger. Test that each one squashes between your thumb and finger.',
      ),
      (
        'A plate of their own',
        'Sit your child with the family. Expect a mess. It is how they learn.',
      ),
      (
        'Look, talk and wait',
        'Go at your child’s pace. When they turn away or close the mouth, stop. No force, no threats, no screens.',
      ),
      (
        'No the first time is normal',
        'New foods often need to be offered many times. Try again another day, in another way.',
      ),
      (
        'Always within reach',
        'Your child should sit upright and never eat alone, lying down or running about.',
      ),
    ],
    'Call for help if your child cannot cry, cough or breathe. Learn the first aid for choking before you start.',
    ['iapCf', 'iapFeed'],
    'nutrition',
    from: 220,
    to: 1100,
  ),
  Lesson(
    'feed-ill',
    'Eating when unwell',
    'childhood',
    1,
    [
      (
        'Keep feeding',
        'Breastfeed more often. Offer small amounts of soft food your child already likes, many times a day.',
      ),
      (
        'More to drink',
        'With fever or loose motions a child loses water. Breast milk first, then ORS and water.',
      ),
      (
        'One extra meal after',
        'For a week or two after the illness, feed more often than usual so that the lost weight comes back.',
      ),
    ],
    'Go now if your child cannot drink or breastfeed, vomits everything, or is hard to wake.',
    ['iapCf', 'iapFeed'],
    'paediatrician',
    from: 180,
    to: 1800,
  ),
  Lesson(
    'feed-bought',
    'Packets, juices and health drinks',
    'childhood',
    2,
    [
      (
        'Home food is enough',
        'It is fresher, cheaper and lets your baby learn the family’s tastes. No packet is a magic food, whatever the advert says.',
      ),
      (
        'Whole fruit, not juice',
        'Juice has the sugar without the fibre. Leave it out before 2 years.',
      ),
      (
        'Only now and then',
        'Biscuits, bread, cake, cheese and packet cereal should never be the main food.',
      ),
      (
        'Not at all before 2',
        'Tinned food, soft drinks, and food fried again in old oil.',
      ),
    ],
    'Ask your doctor before you buy any powder or drink that promises weight, height or brain power.',
    ['iapCf', 'iapFeed'],
    'nutrition',
    from: 170,
    to: 1800,
  ),
];

const feedingMyths = <Myth>[
  Myth(
    'm-feed-hot',
    'childhood',
    'Papaya, egg, mango and jaggery are “hot” foods, bad for a baby.',
    false,
    'Medicine knows no hot or cold foods. These foods bring things a child needs. Give them cooked or ripe, in small amounts.',
    ['iapCf'],
    lesson: 'feed-groups',
    from: 180,
    to: 1800,
  ),
  Myth(
    'm-feed-cold',
    'childhood',
    'Curd and banana give a baby a cold.',
    false,
    'Colds come from viruses. Fresh curd and banana are among the easiest good foods for a baby.',
    ['iapCf'],
    lesson: 'feed-groups',
    from: 180,
    to: 1800,
  ),
  Myth(
    'm-feed-ghee',
    'childhood',
    'Ghee is heavy for a baby and brings on a cough.',
    false,
    'A teaspoon in each meal adds energy that a small stomach needs. It does not cause a cough.',
    ['iapCf'],
    lesson: 'feed-rich',
    from: 180,
    to: 1100,
  ),
  Myth(
    'm-feed-wheat',
    'childhood',
    'Wheat, dalia and suji are too heavy before one year.',
    false,
    'They can start from 6 months, cooked soft and mashed.',
    ['iapCf'],
    lesson: 'feed-rich',
    from: 180,
    to: 540,
  ),
  Myth(
    'm-feed-juice',
    'childhood',
    'Fruit juice is better for a child than the fruit.',
    false,
    'The whole fruit has the fibre, and fills a child without so much sugar. Leave juice out before 2 years.',
    ['iapCf'],
    lesson: 'feed-bought',
    from: 180,
    to: 1800,
  ),
  Myth(
    'm-feed-biscuit',
    'childhood',
    'Biscuits and instant noodles help a thin child gain weight.',
    false,
    'They fill the stomach with refined flour, salt and sugar. Khichdi with ghee, banana, curd and nut powder do far more.',
    ['iapCf'],
    lesson: 'feed-bought',
    from: 180,
    to: 3600,
  ),
  Myth(
    'm-feed-veg',
    'childhood',
    'A child cannot grow well without egg or meat.',
    false,
    'They are good foods, but not a must. Grains with dal, curd, nuts, greens and fruit can meet a child’s needs.',
    ['iapCf'],
    lesson: 'feed-groups',
    from: 180,
    to: 3600,
  ),
];
