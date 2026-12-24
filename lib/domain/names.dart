/// Names with what they mean. `use` is g, b or e (either).
typedef BabyName = ({String name, String means, String use, String from});

const _raw = '''
Aadhya|the first; the beginning|g|Sanskrit
Aarav|peaceful, calm sound|b|Sanskrit
Aarohi|a rising tune|g|Sanskrit
Aditi|boundless; mother of the gods|g|Sanskrit
Aditya|the sun|b|Sanskrit
Advait|not two; the one truth|b|Sanskrit
Ahana|first light of the day|g|Sanskrit
Akash|the sky|b|Sanskrit
Amal|clean, pure; hope|e|Sanskrit and Arabic
Amara|one who does not die|g|Sanskrit
Amina|trustworthy|g|Arabic
Amit|without limit|b|Sanskrit
Ananya|like no other|g|Sanskrit
Anika|grace|g|Sanskrit
Aniket|one whose home is the world|b|Sanskrit
Anjali|an offering with joined hands|g|Sanskrit
Anirudh|cannot be held back|b|Sanskrit
Arjun|bright, shining|b|Sanskrit
Arnav|the ocean|b|Sanskrit
Aruna|dawn|e|Sanskrit
Asha|hope|g|Sanskrit
Avani|the earth|g|Sanskrit
Ayaan|a gift|b|Arabic
Ayesha|living, full of life|g|Arabic
Bhavana|feeling; imagination|g|Sanskrit
Bhuvan|the world|b|Sanskrit
Bilal|water, freshness|b|Arabic
Chaitra|first month of the year; spring|g|Sanskrit
Chandan|sandalwood|b|Sanskrit
Charvi|lovely|g|Sanskrit
Chetan|awareness, life|b|Sanskrit
Chinmay|full of knowledge|b|Sanskrit
Daniel|God is my judge|b|Hebrew
Deepa|a lamp|g|Sanskrit
Dev|divine|b|Sanskrit
Dhruv|the pole star; steady|b|Sanskrit
Disha|direction|g|Sanskrit
Diya|a small lamp|g|Sanskrit
Esha|desire, wish|g|Sanskrit
Eshan|the sun; one who wishes|b|Sanskrit
Elina|light|g|Greek
Farah|joy|g|Arabic
Farhan|glad, happy|b|Arabic
Fatima|name of the Prophet’s daughter|g|Arabic
Gagan|the sky|e|Sanskrit
Gauri|fair, bright; Parvati|g|Sanskrit
Gautam|name of the Buddha|b|Sanskrit
Girish|lord of the mountain|b|Sanskrit
Gurleen|absorbed in the Guru|g|Punjabi
Hana|happiness|g|Arabic
Hari|Vishnu|b|Sanskrit
Harini|a deer|g|Sanskrit
Harsha|joy|e|Sanskrit
Hasini|one who smiles|g|Sanskrit
Himani|of the snow|g|Sanskrit
Ibrahim|father of many|b|Arabic
Ila|the earth; speech|g|Sanskrit
Imran|prosperity|b|Arabic
Inaya|care, concern|g|Arabic
Indu|the moon|g|Sanskrit
Ira|the earth; Saraswati|g|Sanskrit
Ishaan|the sun; Shiva|b|Sanskrit
Isha|one who protects|g|Sanskrit
Jai|victory|b|Sanskrit
Janvi|the river Ganga|g|Sanskrit
Jasleen|absorbed in praise|e|Punjabi
Jaya|victory|g|Sanskrit
John|God is gracious|b|Hebrew
Joel|the Lord is God|b|Hebrew
Kabir|great|b|Arabic
Kala|art|g|Sanskrit
Karthik|bringer of courage; Murugan|b|Sanskrit
Kavin|beauty|b|Tamil
Kavya|a poem|g|Sanskrit
Keerthi|fame, good name|g|Sanskrit
Kiran|a ray of light|e|Sanskrit
Krishna|dark, all-attractive|b|Sanskrit
Laila|night|g|Arabic
Lakshmi|good fortune|g|Sanskrit
Lalit|graceful|b|Sanskrit
Lavanya|grace, beauty|g|Sanskrit
Leela|play|g|Sanskrit
Madhav|Krishna; of spring|b|Sanskrit
Madhuri|sweetness|g|Sanskrit
Malar|a flower|g|Tamil
Manav|a human being|b|Sanskrit
Maria|a form of Mary|g|Latin
Maya|wonder, illusion|g|Sanskrit
Meera|devotee of Krishna|g|Sanskrit
Mihir|the sun|b|Sanskrit
Mohan|charming; Krishna|b|Sanskrit
Mridula|gentle, soft|g|Sanskrit
Naina|eyes|g|Sanskrit
Nakul|one of the five Pandavas|b|Sanskrit
Nandini|one who gives joy|g|Sanskrit
Navya|new|g|Sanskrit
Neel|blue|b|Sanskrit
Nila|the moon|g|Tamil
Nikhil|whole, complete|b|Sanskrit
Nisha|night|g|Sanskrit
Nithya|always, eternal|g|Sanskrit
Noor|light|e|Arabic
Omar|long-lived|b|Arabic
Omkar|the sound of Om|b|Sanskrit
Pallavi|a new leaf|g|Sanskrit
Pari|a fairy|g|Persian
Parth|Arjuna|b|Sanskrit
Pooja|worship|g|Sanskrit
Pranav|the sacred syllable Om|b|Sanskrit
Prarthana|a prayer|g|Sanskrit
Prisha|loved; a gift of God|g|Sanskrit
Rahul|able; son of the Buddha|b|Sanskrit
Raghav|of the line of Raghu; Rama|b|Sanskrit
Rehan|sweet basil, fragrance|b|Arabic
Rhea|flowing|g|Greek
Rishi|a sage|b|Sanskrit
Riya|a singer; graceful|g|Sanskrit
Rohan|rising, climbing|b|Sanskrit
Roshni|light|g|Persian
Ruhi|of the soul|g|Arabic
Saanvi|Lakshmi|g|Sanskrit
Sahana|patience; a raga|g|Sanskrit
Samarth|capable|b|Sanskrit
Samira|a breeze; company at night|g|Sanskrit and Arabic
Sanjana|gentle; one who brings together|g|Sanskrit
Sara|a princess|g|Hebrew
Sarayu|a sacred river|g|Sanskrit
Shaan|pride, splendour|b|Hindi
Shreya|good fortune|g|Sanskrit
Siddharth|one who has reached the goal|b|Sanskrit
Simran|remembrance, meditation|e|Punjabi
Sneha|affection|g|Sanskrit
Sofia|wisdom|g|Greek
Spandana|a heartbeat; a response|g|Sanskrit
Surya|the sun|b|Sanskrit
Tanvi|slender, delicate|g|Sanskrit
Tanay|a child|b|Sanskrit
Tara|a star|g|Sanskrit
Tejas|brightness, fire|b|Sanskrit
Thomas|a twin|b|Aramaic
Trisha|thirst, wish|g|Sanskrit
Uday|to rise|b|Sanskrit
Uma|Parvati|g|Sanskrit
Usha|dawn|g|Sanskrit
Utkarsh|progress|b|Sanskrit
Varsha|rain|g|Sanskrit
Varun|the god of the waters|b|Sanskrit
Veda|knowledge|e|Sanskrit
Vihaan|dawn|b|Sanskrit
Vidya|learning|g|Sanskrit
Vikram|courage|b|Sanskrit
Vivek|good judgement|b|Sanskrit
Yash|fame, success|b|Sanskrit
Yamini|night|g|Sanskrit
Yusuf|God will add|b|Arabic
Zara|a blossom; bright|g|Arabic
Zoya|alive, loving|g|Greek
''';

final babyNames = <BabyName>[
  for (final l in _raw.trim().split('\n'))
    if (l.split('|') case [final n, final m, final u, final f])
      (name: n, means: m, use: u, from: f),
];
