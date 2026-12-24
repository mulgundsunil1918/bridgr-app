/// A real photograph, with the credit its licence asks for. The credit is
/// always shown under the picture and again on the credits page.
class Photo {
  const Photo({
    required this.title,
    required this.by,
    required this.licence,
    required this.link,
    required this.page,
    required this.alt,
  });
  final String title, by, licence, link, page, alt;
}

/// Keyed by lesson. The file is `assets/photos/key.jpg`.
const photos = <String, Photo>{
  'after-protection': Photo(
    title: 'Multiload CU-250',
    by: 'Aung',
    licence: 'Public domain',
    link: '',
    page: 'https://commons.wikimedia.org/wiki/File:Multiload_CU-250.jpg',
    alt: 'A copper device used after childbirth to prevent pregnancy',
  ),
  'after-vaccine': Photo(
    title: 'Immunization in Cameroon (34692993536)',
    by: 'CDC Global',
    licence: 'CC BY 2.0',
    link: 'https://creativecommons.org/licenses/by/2.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Immunization_in_Cameroon_(34692993536).jpg',
    alt: 'A child being given polio drops',
  ),
  'caesarean': Photo(
    title: 'Cesarean team',
    by: 'Bobjgalindo',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page: 'https://commons.wikimedia.org/wiki/File:Cesarean_team.JPG',
    alt: 'An operating team in blue gowns during a caesarean',
  ),
  'checks': Photo(
    title: 'Doctor takes blood pressure',
    by: 'Bill Branson',
    licence: 'Public domain',
    link: '',
    page:
        'https://commons.wikimedia.org/wiki/File:Doctor_takes_blood_pressure.jpg',
    alt: 'A doctor getting ready to check a woman’s blood pressure',
  ),
  'cord': Photo(
    title: 'Cordon ombilical sectionné 5 jours',
    by: 'Nicolas Richoffer',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Cordon_ombilical_sectionn%C3%A9_5_jours.jpg',
    alt: 'A dry cord stump five days after birth',
  ),
  'cough': Photo(
    title: 'Child washing hands closeup',
    by: 'Shixart1985',
    licence: 'CC BY 2.0',
    link: 'https://creativecommons.org/licenses/by/2.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Child_washing_hands_closeup.jpg',
    alt: 'A child washing hands with soap under a tap',
  ),
  'crying': Photo(
    title: 'First crying',
    by: 'Tata kurliana',
    licence: 'CC BY-SA 3.0',
    link: 'https://creativecommons.org/licenses/by-sa/3.0',
    page: 'https://commons.wikimedia.org/wiki/File:First_crying.jpg',
    alt: 'A newborn crying on a soft sheet',
  ),
  'early-baby': Photo(
    title: 'Kangaroo Care Laquintinie Hospital Cameroon',
    by: 'Happi Raphael',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Kangaroo_Care_Laquintinie_Hospital_Cameroon.jpg',
    alt: 'A mother holding her small baby skin to skin in hospital',
  ),
  'eating': Photo(
    title: 'Dal Roti salad',
    by: 'Chetan',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page: 'https://commons.wikimedia.org/wiki/File:Dal_Roti_salad.JPG',
    alt: 'A plate with dal, roti, rice, vegetables and salad',
  ),
  'enough-milk': Photo(
    title: 'Breastfeeding a baby',
    by: 'Anton Nosik',
    licence: 'CC BY 3.0',
    link: 'https://creativecommons.org/licenses/by/3.0',
    page: 'https://commons.wikimedia.org/wiki/File:Breastfeeding_a_baby.JPG',
    alt: 'A baby feeding at the breast, cheeks round',
  ),
  'exercise': Photo(
    title: 'A fit pregnant woman (34192445141)',
    by: 'freestocks.org',
    licence: 'CC0',
    link: 'https://creativecommons.org/publicdomain/zero/1.0/deed.en',
    page:
        'https://commons.wikimedia.org/wiki/File:A_fit_pregnant_woman_(34192445141).jpg',
    alt: 'A pregnant woman balancing in a yoga pose',
  ),
  'fever': Photo(
    title: 'Digital thermometer displaying 40.2 °C',
    by: 'Jacek Halicki',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Digital_thermometer_displaying_40.2_%C2%B0C.jpg',
    alt: 'A digital thermometer reading 40.2 degrees',
  ),
  'first-feed': Photo(
    title: 'The importance of breastfeeding from birth (8816843284)',
    by: 'DFID - UK Department for International Development',
    licence: 'CC BY 2.0',
    link: 'https://creativecommons.org/licenses/by/2.0',
    page:
        'https://commons.wikimedia.org/wiki/File:The_importance_of_breastfeeding_from_birth_(8816843284).jpg',
    alt:
        'A mother breastfeeding her newborn on a hospital bed in Madhya Pradesh',
  ),
  'first-period': Photo(
    title:
        'World Menstrual Hygiene Day celebration by Satirtha- The Helping Hand a non profit organization in India',
    by: 'Satirtha- The Helping Hand',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page:
        'https://commons.wikimedia.org/wiki/File:World_Menstrual_Hygiene_Day_celebration_by_Satirtha-_The_Helping_Hand_a_non_profit_organization_in_India.jpg',
    alt: 'Schoolgirls in India at a Menstrual Hygiene Day event',
  ),
  'first-tests': Photo(
    title: 'New Born Hearing Test 160823-F-VS498-002',
    by: 'U.S. Air Force photo by Airman 1st Class Travis Beihl',
    licence: 'Public domain',
    link: '',
    page:
        'https://commons.wikimedia.org/wiki/File:New_Born_Hearing_Test_160823-F-VS498-002.jpg',
    alt: 'A sleeping newborn having a hearing test',
  ),
  'fussy': Photo(
    title: 'Baby feeding - spoon and bowl',
    by: 'MAKY.OREL',
    licence: 'CC0',
    link: 'https://creativecommons.org/publicdomain/zero/1.0/deed.en',
    page:
        'https://commons.wikimedia.org/wiki/File:Baby_feeding_-_spoon_and_bowl.jpg',
    alt: 'A baby’s bowl and soft spoon',
  ),
  'home-safe': Photo(
    title: 'Crawling ... (8218298892)',
    by: 'Subharnab Majumdar',
    licence: 'CC BY 2.0',
    link: 'https://creativecommons.org/licenses/by/2.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Crawling_..._(8218298892).jpg',
    alt: 'A baby crawling on the floor at home',
  ),
  'how-much': Photo(
    title: 'Baby eating curd rice',
    by: 'S.Elaiyaraja',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page: 'https://commons.wikimedia.org/wiki/File:Baby_eating_curd_rice.jpg',
    alt: 'A small child eating curd rice with a spoon',
  ),
  'hpv': Photo(
    title: 'HPV Vaccine Gardasil 9 box',
    by: 'Aveaoz',
    licence: 'CC0',
    link: 'https://creativecommons.org/publicdomain/zero/1.0/deed.en',
    page:
        'https://commons.wikimedia.org/wiki/File:HPV_Vaccine_Gardasil_9_box.jpg',
    alt: 'A box of HPV vaccine',
  ),
  'iron': Photo(
    title: 'Ferromia',
    by: 'Hanabishi',
    licence: 'CC0',
    link: 'https://creativecommons.org/publicdomain/zero/1.0/deed.en',
    page: 'https://commons.wikimedia.org/wiki/File:Ferromia.jpg',
    alt: 'Two strips of iron tablets',
  ),
  'iron-child': Photo(
    title: 'Raagulu',
    by: 'Bhaskaranaidu',
    licence: 'CC BY-SA 3.0',
    link: 'https://creativecommons.org/licenses/by-sa/3.0',
    page: 'https://commons.wikimedia.org/wiki/File:Raagulu.JPG',
    alt: 'Ragi grains, a food rich in iron and calcium',
  ),
  'jaundice': Photo(
    title: 'Jaundice phototherapy',
    by: 'Martybugs',
    licence: 'CC BY 3.0',
    link: 'https://creativecommons.org/licenses/by/3.0',
    page: 'https://commons.wikimedia.org/wiki/File:Jaundice_phototherapy.jpg',
    alt: 'A newborn under blue light treatment, eyes covered',
  ),
  'labour': Photo(
    title: 'Doppler fetal monitor (Sonicaid)',
    by: 'Whispyhistory',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Doppler_fetal_monitor_(Sonicaid).jpg',
    alt: 'The hand-held machine used to listen to a baby’s heartbeat',
  ),
  'latch': Photo(
    title: 'Asymmetric breastfeeding latch',
    by: 'Dr. Jack Newman, International Breastfeeding Centre',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Asymmetric_breastfeeding_latch.jpg',
    alt: 'A baby latched deeply, chin pressed into the breast',
  ),
  'loose-stools': Photo(
    title: 'ORT saches',
    by: 'James Heilman, MD',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page: 'https://commons.wikimedia.org/wiki/File:ORT_saches.JPG',
    alt: 'Two packets of oral rehydration salts',
  ),
  'low-blood': Photo(
    title: 'Dal Palak',
    by: 'Vis M',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page: 'https://commons.wikimedia.org/wiki/File:Dal_Palak.jpg',
    alt: 'A pot of dal cooked with spinach',
  ),
  'massage': Photo(
    title: 'Babymassage',
    by: 'Andreas Bohnenstengel',
    licence: 'CC BY-SA 3.0 de',
    link: 'https://creativecommons.org/licenses/by-sa/3.0/de/deed.en',
    page: 'https://commons.wikimedia.org/wiki/File:Babymassage.jpg',
    alt: 'A baby being massaged on a mat',
  ),
  'menopause': Photo(
    title:
        'Elderly Women on Mall - Manali - Himachal Pradesh - India (25991503753)',
    by: 'Adam Jones',
    licence: 'CC BY-SA 2.0',
    link: 'https://creativecommons.org/licenses/by-sa/2.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Elderly_Women_on_Mall_-_Manali_-_Himachal_Pradesh_-_India_(25991503753).jpg',
    alt: 'Two older women talking on a street in Manali',
  ),
  'mood': Photo(
    title: '2018-06-07 Newborn baby feet & mother',
    by: 'sergio santos',
    licence: 'CC BY 2.0',
    link: 'https://creativecommons.org/licenses/by/2.0',
    page:
        'https://commons.wikimedia.org/wiki/File:2018-06-07_Newborn_baby_feet_%26_mother.jpg',
    alt: 'A mother holding her newborn’s feet',
  ),
  'mother-vaccines': Photo(
    title:
        'Community health worker gives a vaccination in Odisha state, India (8380317750)',
    by: 'DFID - UK Department for International Development',
    licence: 'CC BY-SA 2.0',
    link: 'https://creativecommons.org/licenses/by-sa/2.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Community_health_worker_gives_a_vaccination_in_Odisha_state,_India_(8380317750).jpg',
    alt: 'A health worker in Odisha preparing a vaccine',
  ),
  'movements': Photo(
    title: 'Mom (Unsplash)',
    by: 'Suhyeon Choi choisyeon',
    licence: 'CC0',
    link: 'https://creativecommons.org/publicdomain/zero/1.0/deed.en',
    page: 'https://commons.wikimedia.org/wiki/File:Mom_(Unsplash).jpg',
    alt: 'Two hands making a heart on a pregnant belly',
  ),
  'nappies': Photo(
    title: 'Cloth Diapers on Changing Table Shelf',
    by: 'ParentingPatch',
    licence: 'CC BY-SA 3.0',
    link: 'https://creativecommons.org/licenses/by-sa/3.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Cloth_Diapers_on_Changing_Table_Shelf.JPG',
    alt: 'Folded cloth nappies on a shelf',
  ),
  'nausea': Photo(
    title: 'Fluffy Idlies',
    by: 'Kaushigha',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page: 'https://commons.wikimedia.org/wiki/File:Fluffy_Idlies.jpg',
    alt: 'A steel pot full of plain idlis',
  ),
  'normal-period': Photo(
    title: 'Menstrual awareness Odisha',
    by: 'AnushreeDash',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Menstrual_awareness_Odisha.jpg',
    alt: 'Women in Odisha holding signs about period health',
  ),
  'pads': Photo(
    title: 'Sanitary napkin',
    by: 'meghan',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page: 'https://commons.wikimedia.org/wiki/File:Sanitary_napkin.JPG',
    alt: 'Washable cloth pads in three sizes',
  ),
  'planning': Photo(
    title: 'Urine Pregnancy Test -Positive',
    by: 'Ajay Kumar Chaurasiya',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Urine_Pregnancy_Test_-Positive.jpg',
    alt: 'A pregnancy test showing two lines',
  ),
  'play-baby': Photo(
    title: 'Tummy time',
    by: 'george ruiz',
    licence: 'CC BY 2.0',
    link: 'https://creativecommons.org/licenses/by/2.0',
    page: 'https://commons.wikimedia.org/wiki/File:Tummy_time.jpg',
    alt: 'A baby lying on the tummy with the head turned',
  ),
  'potty': Photo(
    title: 'Child’s potty with lid',
    by: 'Headlock0225',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Child%27s_potty_with_lid.jpg',
    alt: 'A pink potty with a lid',
  ),
  'pressure': Photo(
    title: 'Checking blood pressure at home',
    by: 'Beendy234',
    licence: 'CC0',
    link: 'https://creativecommons.org/publicdomain/zero/1.0/deed.en',
    page:
        'https://commons.wikimedia.org/wiki/File:Checking_blood_pressure_at_home.jpg',
    alt: 'A person checking their blood pressure at home',
  ),
  'protection': Photo(
    title: 'IUD',
    by: 'Sarah Mirk',
    licence: 'CC BY 2.0',
    link: 'https://creativecommons.org/licenses/by/2.0',
    page: 'https://commons.wikimedia.org/wiki/File:IUD.jpg',
    alt: 'A copper-T lying on an open palm',
  ),
  'recovery': Photo(
    title: 'Teaching the importance of breastfeeding in India (8806268443)',
    by: 'DFID - UK Department for International Development',
    licence: 'CC BY 2.0',
    link: 'https://creativecommons.org/licenses/by/2.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Teaching_the_importance_of_breastfeeding_in_India_(8806268443).jpg',
    alt: 'A mother in a hospital bed in India talking with health workers',
  ),
  'scans': Photo(
    title:
        'Obstetric ultrasound scan monitor showing 20-week human fetus profile in Navi Mumbai 2015',
    by: 'Goleisureintl',
    licence: 'CC BY 4.0',
    link: 'https://creativecommons.org/licenses/by/4.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Obstetric_ultrasound_scan_monitor_showing_20-week_human_fetus_profile_in_Navi_Mumbai_2015.jpg',
    alt: 'An ultrasound screen showing a baby in the womb at 20 weeks',
  ),
  'solids': Photo(
    title: 'AnnaPrashan (Anna Prashan) - Hindu First Rice Eating Ceremony',
    by: 'Nauzer',
    licence: 'Public domain',
    link: '',
    page:
        'https://commons.wikimedia.org/wiki/File:AnnaPrashan_(Anna_Prashan)_-_Hindu_First_Rice_Eating_Ceremony.JPG',
    alt: 'A family feeding a baby the first rice',
  ),
  'sugar': Photo(
    title:
        'Glucose tolerance test - Can’t they just give me a donut or chocolate bar?',
    by: 'jencu',
    licence: 'CC BY 2.0',
    link: 'https://creativecommons.org/licenses/by/2.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Glucose_tolerance_test_-_Can%27t_they_just_give_me_a_donut_or_chocolate_bar%3F.jpg',
    alt: 'A bottle of the glucose drink used for the sugar test',
  ),
  'talking': Photo(
    title: 'Mother reads an open picture book with two children at home',
    by: 'Shixart1985',
    licence: 'CC BY 2.0',
    link: 'https://creativecommons.org/licenses/by/2.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Mother_reads_an_open_picture_book_with_two_children_at_home.jpg',
    alt: 'A mother reading a picture book with two children',
  ),
  'teen': Photo(
    title: 'Colours of Rural life (School Life in Tamilnadu) (47393681652)',
    by: 'Nithi Anand',
    licence: 'CC BY 2.0',
    link: 'https://creativecommons.org/licenses/by/2.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Colours_of_Rural_life_(School_Life_in_Tamilnadu)_(47393681652).jpg',
    alt: 'Three schoolgirls walking home together in Tamil Nadu',
  ),
  'teeth': Photo(
    title: 'DeciduousUpperTeeth',
    by: 'www.ortodoncia.ws',
    licence: 'CC BY-SA 3.0',
    link: 'https://creativecommons.org/licenses/by-sa/3.0',
    page: 'https://commons.wikimedia.org/wiki/File:DeciduousUpperTeeth.jpg',
    alt: 'The upper milk teeth of a child',
  ),
  'visits': Photo(
    title:
        'Devi Gurung recives a check-up at the Batulechaur Health Post’s temporary location, Pokhara, Nepal (10691854073)',
    by: 'Department of Foreign Affairs and Trade',
    licence: 'CC BY 2.0',
    link: 'https://creativecommons.org/licenses/by/2.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Devi_Gurung_recives_a_check-up_at_the_Batulechaur_Health_Post%27s_temporary_location,_Pokhara,_Nepal_(10691854073).jpg',
    alt: 'A woman having her blood pressure checked at a health post in Nepal',
  ),
  'vitamin-d': Photo(
    title: 'Drop counter and vial',
    by: 'Cjp24',
    licence: 'CC BY-SA 3.0',
    link: 'https://creativecommons.org/licenses/by-sa/3.0',
    page: 'https://commons.wikimedia.org/wiki/File:Drop_counter_and_vial.JPG',
    alt: 'A glass dropper beside a small bottle',
  ),
  'warmth': Photo(
    title: 'MotherKMC',
    by: 'Sathishsugavanam27',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page: 'https://commons.wikimedia.org/wiki/File:MotherKMC.jpg',
    alt: 'A tiny baby held skin to skin on a mother’s chest',
  ),
  'warning': Photo(
    title: 'The 108 Ambulance',
    by: 'UY Scuti',
    licence: 'CC BY-SA 3.0',
    link: 'https://creativecommons.org/licenses/by-sa/3.0',
    page: 'https://commons.wikimedia.org/wiki/File:The_108_Ambulance.jpg',
    alt: 'A 108 ambulance on a road in Tamil Nadu',
  ),
  'hearing': Photo(
    title: 'Newborn hearing screening, Oude Pekela (2019) 02',
    by: 'Donald Trung Quoc Don (Chữ Hán: 徵國單) - Wikimedia Commons - ©',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Newborn_hearing_screening,_Oude_Pekela_(2019)_02.jpg',
    alt: 'A newborn asleep in a carry seat beside a small hearing test device',
  ),
  'junk-food': Photo(
    title: 'Gudalur fruit stand, India',
    by: 'Prof. Mohamed Shareef from Mysore',
    licence: 'CC BY-SA 2.0',
    link: 'https://creativecommons.org/licenses/by-sa/2.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Gudalur_fruit_stand,_India.jpg',
    alt: 'A stall piled with fresh vegetables in an Indian market',
  ),
  'travel-child': Photo(
    title: 'Modern child car seat closeup',
    by: 'Shixart1985',
    licence: 'CC BY 2.0',
    link: 'https://creativecommons.org/licenses/by/2.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Modern_child_car_seat_closeup.jpg',
    alt: 'A child car seat fixed on the back seat',
  ),
  'pollution': Photo(
    title:
        'Sri Lanka Buddhist Pilgrim Rest House hardly visible due to Smog at New Delhi on 31st Dec 2017 DSCN8824 1',
    by: 'Sumita Roy Dutta',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Sri_Lanka_Buddhist_Pilgrim_Rest_House_hardly_visible_due_to_Smog_at_New_Delhi_on_31st_Dec_2017_DSCN8824_1.jpg',
    alt: 'Cars and trees in thick smog on a Delhi road',
  ),
  'no-tobacco': Photo(
    title: 'No smoking sign at the Shanti Stupa (Friar’s Balsam Flickr)',
    by: 'Christopher John SSF from Stroud, NSW, Australia',
    licence: 'CC BY 2.0',
    link: 'https://creativecommons.org/licenses/by/2.0',
    page:
        'https://commons.wikimedia.org/wiki/File:No_smoking_sign_at_the_Shanti_Stupa_(Friar%27s_Balsam_Flickr).jpg',
    alt: 'A no smoking sign in three languages',
  ),
  'cramps': Photo(
    title: 'Hot Water Bag',
    by: 'Gaurav Dhwaj Khadka',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page: 'https://commons.wikimedia.org/wiki/File:Hot_Water_Bag.jpg',
    alt: 'A blue hot water bottle',
  ),
  'uti': Photo(
    title: 'Woman drinks water from a glass in a modern kitchen',
    by: 'Shixart1985',
    licence: 'CC BY 2.0',
    link: 'https://creativecommons.org/licenses/by/2.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Woman_drinks_water_from_a_glass_in_a_modern_kitchen.jpg',
    alt: 'A woman drinking water in a kitchen',
  ),
  'emergency-pill': Photo(
    title: 'Emergency contraceptive (cropped)',
    by: 'Anka Grzywacz',
    licence: 'CC BY 2.5 pl',
    link: 'https://creativecommons.org/licenses/by/2.5/pl/deed.en',
    page:
        'https://commons.wikimedia.org/wiki/File:Emergency_contraceptive_(cropped).jpg',
    alt: 'A strip of two emergency contraceptive tablets',
  ),
  'newborn-normal': Photo(
    title: 'Yawning Infant, August 2018',
    by: 'Martin Falbisoner',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Yawning_Infant,_August_2018.jpg',
    alt: 'A newborn yawning',
  ),
  'navel-hernia': Photo(
    title: 'Umbilical Hernia',
    by: 'Jpogi (talk)',
    licence: 'Public domain',
    link: '',
    page: 'https://commons.wikimedia.org/wiki/File:Umbilical_Hernia.JPG',
    alt: 'A small bulge at a newborn’s navel',
  ),
  'back-to-work': Photo(
    title: 'Avent isis breast pump',
    by: 'Beukbeuk',
    licence: 'Public domain',
    link: '',
    page: 'https://commons.wikimedia.org/wiki/File:Avent_isis_breast_pump.jpg',
    alt: 'A hand breast pump',
  ),
  'hand-foot-mouth': Photo(
    title: 'Hand foot and mouth disease on child feet',
    by: 'Ngufra',
    licence: 'CC BY-SA 3.0',
    link: 'https://creativecommons.org/licenses/by-sa/3.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Hand_foot_and_mouth_disease_on_child_feet.jpg',
    alt: 'Red spots on the soles of a child’s feet',
  ),
  'chickenpox': Photo(
    title: 'Varicela Aranzales',
    by: 'Camiloaranzales',
    licence: 'Public domain',
    link: '',
    page: 'https://commons.wikimedia.org/wiki/File:Varicela_Aranzales.jpg',
    alt: 'Chickenpox spots on a child’s chest and tummy',
  ),
  'lice': Photo(
    title: 'Nissenkamm-01',
    by: 'Priwo',
    licence: 'Public domain',
    link: '',
    page: 'https://commons.wikimedia.org/wiki/File:Nissenkamm-01.jpg',
    alt: 'A fine-toothed comb',
  ),
  'autism': Photo(
    title: 'Autism',
    by: 'No machine-readable author provided. Kevinfruet assumed (bas',
    licence: 'CC BY-SA 3.0',
    link: 'https://creativecommons.org/licenses/by-sa/3.0',
    page: 'https://commons.wikimedia.org/wiki/File:Autism.jpg',
    alt: 'Coloured stacking toys on a wooden floor',
  ),
  'teen-food': Photo(
    title: 'Darjeeling, India, Indian Thali meal',
    by: 'Vyacheslav Argenberg',
    licence: 'CC BY 4.0',
    link: 'https://creativecommons.org/licenses/by/4.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Darjeeling,_India,_Indian_Thali_meal.jpg',
    alt: 'A thali with roti, rice, curd, dal and vegetables',
  ),
  'head-bump': Photo(
    title: 'A child on a bicycle walk',
    by: 'Tarasna0922',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page:
        'https://commons.wikimedia.org/wiki/File:A_child_on_a_bicycle_walk.jpg',
    alt: 'A child in a helmet riding a small bicycle',
  ),
  'infections-preg': Photo(
    title: 'Washing hands with soap (1)',
    by: 'Beat Ruest',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Washing_hands_with_soap_(1).jpg',
    alt: 'Hands being washed with soap under a tap',
  ),
  'worms': Photo(
    title: 'Washing hand with soap in prevention of covid-19',
    by: 'Davyimage',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Washing_hand_with_soap_in_prevention_of_covid-19.jpg',
    alt: 'Hands with a bangle being washed with soap',
  ),
  'constipation-child': Photo(
    title: 'Mysore Special Fruit Salad With Ice Cream',
    by: 'Manjeshwari poet mysore',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page:
        'https://commons.wikimedia.org/wiki/File:Mysore_Special_Fruit_Salad_With_Ice_Cream.jpg',
    alt: 'A bowl of cut fruit',
  ),
  'tooth-care': Photo(
    title: 'All the toothpaste you actually need (412580888)',
    by: 'Kenneth Lu from San Francisco, CA',
    licence: 'CC BY 2.0',
    link: 'https://creativecommons.org/licenses/by/2.0',
    page:
        'https://commons.wikimedia.org/wiki/File:All_the_toothpaste_you_actually_need_(412580888).jpg',
    alt: 'A toothbrush with a little toothpaste',
  ),
  'mosquito': Photo(
    title: 'A father displaying how he hung up his mosquito net. (15548373065)',
    by: 'USAID Indonesia',
    licence: 'Public domain',
    link: '',
    page:
        'https://commons.wikimedia.org/wiki/File:A_father_displaying_how_he_hung_up_his_mosquito_net._(15548373065).jpg',
    alt: 'A man sitting in front of a blue mosquito net',
  ),
  'burns': Photo(
    title: '2010-01-03 Wasserhahn',
    by: 'Geoprofi Lars',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page: 'https://commons.wikimedia.org/wiki/File:2010-01-03_Wasserhahn.jpg',
    alt: 'A tap over a wash basin',
  ),
  'dog-bite': Photo(
    title: 'A resting dog (2015)',
    by: 'Desaisanjay49',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page: 'https://commons.wikimedia.org/wiki/File:A_resting_dog_(2015).jpg',
    alt: 'A dog resting on a pavement',
  ),
  'asthma': Photo(
    title: 'Aerochamber inhaler',
    by: 'Rasbak',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page: 'https://commons.wikimedia.org/wiki/File:Aerochamber_inhaler.jpg',
    alt: 'An inhaler fitted to a spacer',
  ),
  'water-safety': Photo(
    title: '2011 Tulane University - Swimming lesson at Reily Center pool',
    by: 'Tulane Public Relations',
    licence: 'CC BY 2.0',
    link: 'https://creativecommons.org/licenses/by/2.0',
    page:
        'https://commons.wikimedia.org/wiki/File:2011_Tulane_University_-_Swimming_lesson_at_Reily_Center_pool.jpg',
    alt: 'A child in a float beside an adult in a pool',
  ),
  'eyesight': Photo(
    title: '8.10.74. Opticiens (1974) - 53Fi5277',
    by: 'André Cros',
    licence: 'CC BY-SA 4.0',
    link: 'https://creativecommons.org/licenses/by-sa/4.0',
    page:
        'https://commons.wikimedia.org/wiki/File:8.10.74._Opticiens_(1974)_-_53Fi5277.jpg',
    alt: 'An eye test chart',
  ),
  'ear-pain': Photo(
    title: 'Otoscope 001',
    by: 'Grook Da Oger',
    licence: 'CC BY-SA 3.0',
    link: 'https://creativecommons.org/licenses/by-sa/3.0',
    page: 'https://commons.wikimedia.org/wiki/File:Otoscope_001.jpg',
    alt: 'The small light a doctor uses to look inside an ear',
  ),
  'child-sleep': Photo(
    title: 'A child sleeping',
    by: 'Alessandro Zangrilli',
    licence: 'Public domain',
    link: '',
    page: 'https://commons.wikimedia.org/wiki/File:A_child_sleeping.jpg',
    alt: 'A young child asleep',
  ),
};
