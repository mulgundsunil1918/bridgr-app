import 'towns.dart';

/// States and union territories, each with its main cities and towns. The
/// list is a shortcut, not a limit: any other place can be typed.
const _india = <String, String>{
  'Andaman and Nicobar Islands': 'Port Blair, Diglipur, Mayabunder, Rangat',
  'Andhra Pradesh':
      'Visakhapatnam, Vijayawada, Guntur, Tirupati, Nellore, Kurnool, Rajahmundry, Kakinada, Kadapa, Anantapur, Eluru, Ongole, Vizianagaram, Srikakulam, Machilipatnam, Chittoor, Nandyal, Tenali, Proddatur, Adoni, Hindupur, Bhimavaram, Amaravati, Madanapalle, Narasaraopet, Tadepalligudem, Gudivada, Amalapuram, Bapatla, Anakapalli, Puttaparthi, Rayachoti, Paderu, Parvathipuram',
  'Arunachal Pradesh':
      'Itanagar, Naharlagun, Pasighat, Tawang, Ziro, Bomdila, Tezu, Aalo, Roing, Namsai, Khonsa, Changlang, Daporijo, Seppa',
  'Assam':
      'Guwahati, Silchar, Dibrugarh, Jorhat, Nagaon, Tinsukia, Tezpur, Bongaigaon, Dhubri, Diphu, Sivasagar, Goalpara, Barpeta, Karimganj, Golaghat, North Lakhimpur, Kokrajhar, Nalbari, Mangaldoi, Haflong, Hailakandi, Morigaon, Dhemaji, Biswanath Chariali',
  'Bihar':
      'Patna, Gaya, Bhagalpur, Muzaffarpur, Purnia, Darbhanga, Bihar Sharif, Arrah, Begusarai, Katihar, Munger, Chhapra, Saharsa, Sasaram, Hajipur, Dehri, Siwan, Motihari, Bettiah, Nawada, Buxar, Kishanganj, Sitamarhi, Jamalpur, Jehanabad, Aurangabad, Samastipur, Madhubani, Gopalganj, Supaul, Madhepura, Araria, Jamui, Khagaria, Lakhisarai, Sheikhpura, Sheohar, Bhabua, Arwal, Banka',
  'Chandigarh': 'Chandigarh, Manimajra',
  'Chhattisgarh':
      'Raipur, Bhilai, Bilaspur, Korba, Durg, Rajnandgaon, Raigarh, Jagdalpur, Ambikapur, Dhamtari, Mahasamund, Kanker, Kawardha, Janjgir, Champa, Balod, Bemetara, Baloda Bazar, Mungeli, Dantewada, Kondagaon, Jashpur Nagar, Baikunthpur, Manendragarh, Surajpur, Balrampur, Gariaband, Narayanpur, Bijapur, Sukma, Nava Raipur',
  'Dadra and Nagar Haveli and Daman and Diu': 'Daman, Diu, Silvassa',
  'Delhi':
      'New Delhi, Central Delhi, North Delhi, South Delhi, East Delhi, West Delhi, North East Delhi, North West Delhi, South East Delhi, South West Delhi, Shahdara, Dwarka, Rohini',
  'Goa':
      'Panaji, Margao, Vasco da Gama, Mapusa, Ponda, Bicholim, Curchorem, Canacona, Pernem, Valpoi, Quepem, Sanguem',
  'Gujarat':
      'Ahmedabad, Surat, Vadodara, Rajkot, Bhavnagar, Jamnagar, Junagadh, Gandhinagar, Gandhidham, Anand, Navsari, Morbi, Nadiad, Surendranagar, Bharuch, Mehsana, Bhuj, Porbandar, Palanpur, Valsad, Vapi, Godhra, Patan, Veraval, Ankleshwar, Botad, Amreli, Dahod, Himatnagar, Modasa, Kalol, Jetpur, Gondal, Vyara, Rajpipla, Chhota Udaipur, Lunawada, Khambhalia, Ahwa, Deesa',
  'Haryana':
      'Gurugram, Faridabad, Panipat, Ambala, Yamunanagar, Rohtak, Hisar, Karnal, Sonipat, Panchkula, Bhiwani, Sirsa, Bahadurgarh, Jind, Thanesar, Kaithal, Rewari, Palwal, Jhajjar, Narnaul, Fatehabad, Nuh, Charkhi Dadri, Hansi, Manesar',
  'Himachal Pradesh':
      'Shimla, Dharamshala, Solan, Mandi, Palampur, Baddi, Nahan, Paonta Sahib, Sundarnagar, Chamba, Una, Kullu, Manali, Hamirpur, Bilaspur, Kangra, Reckong Peo, Keylong',
  'Jammu and Kashmir':
      'Srinagar, Jammu, Anantnag, Baramulla, Sopore, Udhampur, Kathua, Rajouri, Poonch, Pulwama, Kupwara, Budgam, Ganderbal, Bandipora, Shopian, Kulgam, Doda, Kishtwar, Ramban, Reasi, Samba',
  'Jharkhand':
      'Ranchi, Jamshedpur, Dhanbad, Bokaro, Deoghar, Hazaribagh, Giridih, Ramgarh, Phusro, Medininagar, Dumka, Chaibasa, Godda, Sahibganj, Pakur, Lohardaga, Gumla, Simdega, Khunti, Chatra, Koderma, Jamtara, Latehar, Garhwa, Seraikela',
  'Karnataka':
      'Bengaluru, Mysuru, Mangaluru, Hubballi–Dharwad, Belagavi, Kalaburagi, Davanagere, Ballari, Vijayapura, Shivamogga, Tumakuru, Raichur, Bidar, Hosapete, Gadag, Hassan, Udupi, Chitradurga, Kolar, Mandya, Chikkamagaluru, Bagalkot, Haveri, Karwar, Sirsi, Ranebennur, Gangavathi, Koppal, Yadgir, Ramanagara, Chamarajanagar, Madikeri, Chikkaballapur, Doddaballapur, Devanahalli, Bhadravati, Manipal, Kundapura, Puttur, Gokak, Nippani, Jamkhandi, Bhatkal, Kumta, Dandeli, Sagara, Arsikere, Tiptur, Hosakote, Channapatna',
  'Kerala':
      'Thiruvananthapuram, Kochi, Kozhikode, Thrissur, Kollam, Kannur, Alappuzha, Palakkad, Malappuram, Kottayam, Kasaragod, Pathanamthitta, Manjeri, Thalassery, Ponnani, Tirur, Kayamkulam, Perinthalmanna, Kalpetta, Painavu, Thodupuzha, Muvattupuzha, Thiruvalla, Changanassery, Guruvayur, Kanhangad, Sulthan Bathery, Aluva, Vatakara, Ottapalam',
  'Ladakh': 'Leh, Kargil',
  'Lakshadweep': 'Kavaratti, Agatti, Amini, Andrott, Minicoy',
  'Madhya Pradesh':
      'Indore, Bhopal, Jabalpur, Gwalior, Ujjain, Sagar, Dewas, Satna, Ratlam, Rewa, Katni, Singrauli, Burhanpur, Khandwa, Bhind, Chhindwara, Guna, Shivpuri, Vidisha, Chhatarpur, Damoh, Mandsaur, Khargone, Neemuch, Pithampur, Narmadapuram, Itarsi, Sehore, Betul, Seoni, Datia, Morena, Dhar, Shahdol, Balaghat, Mandla, Narsinghpur, Barwani, Jhabua, Alirajpur, Harda, Raisen, Rajgarh, Shajapur, Agar Malwa, Sheopur, Ashoknagar, Tikamgarh, Niwari, Panna, Sidhi, Umaria, Anuppur, Dindori, Maihar, Mauganj',
  'Maharashtra':
      'Mumbai, Pune, Nagpur, Nashik, Thane, Navi Mumbai, Pimpri-Chinchwad, Kalyan-Dombivli, Vasai-Virar, Chhatrapati Sambhajinagar, Solapur, Kolhapur, Amravati, Nanded, Sangli, Miraj, Malegaon, Jalgaon, Akola, Latur, Dhule, Ahilyanagar, Chandrapur, Parbhani, Ichalkaranji, Jalna, Bhiwandi, Panvel, Mira-Bhayandar, Ulhasnagar, Satara, Beed, Yavatmal, Wardha, Gondia, Bhandara, Dharashiv, Nandurbar, Buldhana, Washim, Hingoli, Ratnagiri, Sindhudurg, Sawantwadi, Alibag, Palghar, Gadchiroli, Baramati, Karad, Pandharpur, Shirdi',
  'Manipur':
      'Imphal, Thoubal, Kakching, Churachandpur, Bishnupur, Ukhrul, Senapati, Tamenglong, Chandel, Jiribam, Kangpokpi, Moreh',
  'Meghalaya':
      'Shillong, Tura, Jowai, Nongstoin, Nongpoh, Williamnagar, Baghmara, Resubelpara, Mawkyrwat, Khliehriat, Cherrapunji',
  'Mizoram':
      'Aizawl, Lunglei, Champhai, Serchhip, Kolasib, Saiha, Lawngtlai, Mamit, Saitual, Khawzawl, Hnahthial',
  'Nagaland':
      'Kohima, Dimapur, Mokokchung, Tuensang, Wokha, Zunheboto, Mon, Phek, Kiphire, Longleng, Peren, Chümoukedima',
  'Odisha':
      'Bhubaneswar, Cuttack, Rourkela, Berhampur, Sambalpur, Puri, Balasore, Bhadrak, Baripada, Jharsuguda, Jeypore, Angul, Bargarh, Rayagada, Koraput, Dhenkanal, Kendrapara, Jagatsinghpur, Jajpur, Paradip, Kendujhar, Balangir, Bhawanipatna, Phulbani, Nabarangpur, Malkangiri, Nuapada, Nayagarh, Khordha, Sundargarh, Sonepur, Boudh, Deogarh, Paralakhemundi, Chhatrapur',
  'Puducherry': 'Puducherry, Karaikal, Mahe, Yanam, Ozhukarai, Villianur',
  'Punjab':
      'Ludhiana, Amritsar, Jalandhar, Patiala, Bathinda, Mohali, Hoshiarpur, Batala, Pathankot, Moga, Abohar, Malerkotla, Khanna, Phagwara, Muktsar, Barnala, Firozpur, Kapurthala, Faridkot, Sangrur, Fazilka, Gurdaspur, Mansa, Rupnagar, Tarn Taran, Nawanshahr, Fatehgarh Sahib, Zirakpur, Rajpura',
  'Rajasthan':
      'Jaipur, Jodhpur, Kota, Bikaner, Ajmer, Udaipur, Bhilwara, Alwar, Bharatpur, Sikar, Pali, Sri Ganganagar, Kishangarh, Beawar, Hanumangarh, Dholpur, Gangapur City, Sawai Madhopur, Churu, Jhunjhunu, Barmer, Nagaur, Tonk, Bundi, Chittorgarh, Banswara, Dungarpur, Baran, Jhalawar, Rajsamand, Sirohi, Mount Abu, Jaisalmer, Jalore, Karauli, Dausa, Pratapgarh, Balotra, Phalodi',
  'Sikkim':
      'Gangtok, Namchi, Gyalshing, Mangan, Rangpo, Jorethang, Pakyong, Soreng',
  'Tamil Nadu':
      'Chennai, Coimbatore, Madurai, Tiruchirappalli, Salem, Tirunelveli, Tiruppur, Vellore, Erode, Thoothukudi, Dindigul, Thanjavur, Hosur, Nagercoil, Kanchipuram, Karur, Kumbakonam, Cuddalore, Tiruvannamalai, Pollachi, Rajapalayam, Sivakasi, Pudukkottai, Neyveli, Nagapattinam, Viluppuram, Namakkal, Theni, Ramanathapuram, Sivaganga, Virudhunagar, Dharmapuri, Krishnagiri, Udhagamandalam, Ariyalur, Perambalur, Tiruvarur, Mayiladuthurai, Kallakurichi, Tenkasi, Ranipet, Tirupathur, Chengalpattu, Tiruvallur, Tambaram, Avadi, Karaikudi',
  'Telangana':
      'Hyderabad, Warangal, Nizamabad, Karimnagar, Khammam, Ramagundam, Mahabubnagar, Nalgonda, Adilabad, Suryapet, Siddipet, Miryalaguda, Jagtial, Mancherial, Secunderabad, Sangareddy, Kothagudem, Kamareddy, Nirmal, Medak, Vikarabad, Wanaparthy, Nagarkurnool, Gadwal, Bhongir, Jangaon, Mahabubabad, Bhupalpally, Mulugu, Peddapalli, Sircilla, Asifabad, Narayanpet, Hanamkonda',
  'Tripura':
      'Agartala, Udaipur, Dharmanagar, Kailasahar, Ambassa, Belonia, Khowai, Bishramganj, Teliamura, Sabroom',
  'Uttar Pradesh':
      'Lucknow, Kanpur, Ghaziabad, Agra, Varanasi, Meerut, Prayagraj, Bareilly, Aligarh, Moradabad, Saharanpur, Gorakhpur, Noida, Greater Noida, Firozabad, Jhansi, Muzaffarnagar, Mathura, Vrindavan, Ayodhya, Budaun, Rampur, Shahjahanpur, Farrukhabad, Hapur, Etawah, Mirzapur, Bulandshahr, Sambhal, Amroha, Hardoi, Fatehpur, Raebareli, Orai, Sitapur, Bahraich, Unnao, Jaunpur, Lakhimpur, Hathras, Banda, Pilibhit, Barabanki, Mainpuri, Lalitpur, Etah, Deoria, Ghazipur, Sultanpur, Azamgarh, Bijnor, Basti, Ballia, Mau, Gonda, Balrampur, Shravasti, Siddharthnagar, Maharajganj, Kushinagar, Sant Kabir Nagar, Ambedkar Nagar, Amethi, Pratapgarh, Kaushambi, Chitrakoot, Hamirpur, Mahoba, Kannauj, Auraiya, Akbarpur, Kasganj, Shamli, Baghpat, Chandauli, Bhadohi, Sonbhadra',
  'Uttarakhand':
      'Dehradun, Haridwar, Roorkee, Haldwani, Rudrapur, Kashipur, Rishikesh, Nainital, Pithoragarh, Almora, Kotdwar, Ramnagar, Pauri, Srinagar, New Tehri, Uttarkashi, Chamoli, Gopeshwar, Bageshwar, Champawat, Rudraprayag, Mussoorie, Khatima',
  'West Bengal':
      'Kolkata, Howrah, Durgapur, Asansol, Siliguri, Bardhaman, Malda, Baharampur, Kharagpur, Haldia, Krishnanagar, Medinipur, Jalpaiguri, Raiganj, Balurghat, Bankura, Purulia, Cooch Behar, Darjeeling, Kalimpong, Alipurduar, Barasat, Barrackpore, Bidhannagar, Kalyani, Chinsurah, Serampore, Tamluk, Contai, Basirhat, Bangaon, Diamond Harbour, Suri, Bolpur, Rampurhat, Jhargram, Ranaghat, Habra',
};

/// Every town with a big city near it, as 'state|town'.
final Map<String, Place> _near = {
  for (final e in nearCities.entries)
    for (final group in e.value.split('; '))
      if (group.split(': ') case [final head, final towns])
        for (final t in towns.split(', '))
          '${e.key}|$t': switch (RegExp(r'^(.*) \((.*)\)$').firstMatch(head)) {
            final m? => (city: m[1]!, state: m[2]!),
            _ => (city: head, state: e.key),
          },
};

/// Main cities first, then every other town by name.
final Map<String, List<String>> places = {
  for (final e in _india.entries)
    e.key: List.unmodifiable({
      ...e.value.split(', '),
      ...[
        for (final k in _near.keys)
          if (k.startsWith('${e.key}|')) k.substring(e.key.length + 1),
      ]..sort(),
    }),
};

/// The big cities of a state, the biggest first.
List<String> bigCities(String state) {
  final hubs = {
    for (final p in _near.values)
      if (p.state == state) p.city,
  };
  final main = _india[state]?.split(', ') ?? const <String>[];
  final out = [
    for (final x in main)
      if (hubs.contains(x)) x,
  ];
  return out.isEmpty ? main.take(3).toList() : out;
}

final _nearWord = RegExp(r'(?:^|, )near (.+)$', caseSensitive: false);

/// The big city nearest to a town. Someone whose town is not listed has it
/// written with the town, as 'Kuppam, near Tirupati' or 'Near Tirupati'.
/// Null for a big city, and for a place nothing is known about.
Place? nearestCity(String city, String state) {
  final said = _nearWord.firstMatch(city)?[1];
  if (said != null) return (city: said, state: state);
  return _near['$state|$city'];
}

/// True when one of two places is the big city nearest to the other.
bool closeBy(String city, String state, String city2, String state2) {
  bool at(Place? p, String c, String s) =>
      p != null && sameCity(p.city, p.state, c, s);
  final a = nearestCity(city, state), b = nearestCity(city2, state2);
  return at(a, city2, state2) || at(b, city, state);
}

final List<String> states = List.unmodifiable(places.keys);

/// Names people still use, and the name shown in the list.
const _also = <String, String>{
  'bangalore': 'Bengaluru',
  'mysore': 'Mysuru',
  'mangalore': 'Mangaluru',
  'hubli': 'Hubballi–Dharwad',
  'hubballi': 'Hubballi–Dharwad',
  'dharwad': 'Hubballi–Dharwad',
  'belgaum': 'Belagavi',
  'gulbarga': 'Kalaburagi',
  'bellary': 'Ballari',
  'bijapur karnataka': 'Vijayapura',
  'shimoga': 'Shivamogga',
  'tumkur': 'Tumakuru',
  'hospet': 'Hosapete',
  'chikmagalur': 'Chikkamagaluru',
  'coorg': 'Madikeri',
  'bombay': 'Mumbai',
  'poona': 'Pune',
  'aurangabad maharashtra': 'Chhatrapati Sambhajinagar',
  'ahmednagar': 'Ahilyanagar',
  'osmanabad': 'Dharashiv',
  'madras': 'Chennai',
  'trichy': 'Tiruchirappalli',
  'tuticorin': 'Thoothukudi',
  'ooty': 'Udhagamandalam',
  'tanjore': 'Thanjavur',
  'calcutta': 'Kolkata',
  'burdwan': 'Bardhaman',
  'berhampore': 'Baharampur',
  'midnapore': 'Medinipur',
  'salt lake': 'Bidhannagar',
  'trivandrum': 'Thiruvananthapuram',
  'cochin': 'Kochi',
  'ernakulam': 'Kochi',
  'calicut': 'Kozhikode',
  'trichur': 'Thrissur',
  'quilon': 'Kollam',
  'alleppey': 'Alappuzha',
  'palghat': 'Palakkad',
  'cannanore': 'Kannur',
  'wayanad': 'Kalpetta',
  'gurgaon': 'Gurugram',
  'kurukshetra': 'Thanesar',
  'baroda': 'Vadodara',
  'allahabad': 'Prayagraj',
  'banaras': 'Varanasi',
  'benares': 'Varanasi',
  'faizabad': 'Ayodhya',
  'vizag': 'Visakhapatnam',
  'rajamahendravaram': 'Rajahmundry',
  'pondicherry': 'Puducherry',
  'gauhati': 'Guwahati',
  'hoshangabad': 'Narmadapuram',
  'daltonganj': 'Medininagar',
  'sahibzada ajit singh nagar': 'Mohali',
  'ropar': 'Rupnagar',
  'keonjhar': 'Kendujhar',
  'brahmapur': 'Berhampur',
  'simla': 'Shimla',
};

final _said = <String, String>{};
String _plain(String s) => _said[s] ??= _bare(s);
String _bare(String s) =>
    s.toLowerCase().replaceAll(RegExp(r'[\s.\-–]+'), ' ').trim();

typedef Place = ({String city, String state});

/// Places whose name, or old name, contains [text]. Best matches first.
List<Place> findPlaces(String text, {String? state}) {
  final q = _bare(text);
  final old = {
    for (final e in _also.entries)
      if (q.length > 1 && e.key.startsWith(q)) e.value,
  };
  final hits = <(int, Place)>[];
  for (final e in places.entries) {
    if (state != null && state != '' && e.key != state) continue;
    for (final x in e.value) {
      final n = _plain(x);
      final rank = q.isEmpty || n.startsWith(q)
          ? 0
          : (old.contains(x) ? 1 : (n.contains(q) ? 2 : 3));
      if (rank < 3) hits.add((rank, (city: x, state: e.key)));
    }
  }
  return [
    for (final want in [0, 1, 2])
      for (final (rank, p) in hits)
        if (rank == want) p,
  ];
}

/// The state of a listed city, or empty when none or more than one has it.
String stateOf(String city) {
  final at = [
    for (final e in places.entries)
      if (e.value.contains(city)) e.key,
  ];
  return at.length == 1 ? at.single : '';
}

/// What someone typed, as the list spells it, or tidied when it is not listed.
/// Two people typing the same town in different ways should still match.
String tidyPlace(String typed, String state) {
  final q = _bare(typed);
  for (final x in places[state] ?? const <String>[]) {
    if (_plain(x) == q || _also[q] == x) return x;
  }
  if (_nearWord.hasMatch(typed)) return typed.trim();
  return typed
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
      .join(' ');
}

/// True when two addresses are in the same city. A missing state, from before
/// states were asked for, does not count against it.
bool sameCity(String city, String state, String city2, String state2) =>
    city == city2 && (state == '' || state2 == '' || state == state2);

/// The languages to start a new provider with, which they can change.
List<String> languagesOf(String state) => [
  'English',
  switch (state) {
    'Karnataka' => 'Kannada',
    'Maharashtra' => 'Marathi',
    'Tamil Nadu' || 'Puducherry' => 'Tamil',
    'Andhra Pradesh' || 'Telangana' => 'Telugu',
    'Kerala' || 'Lakshadweep' => 'Malayalam',
    'Gujarat' || 'Dadra and Nagar Haveli and Daman and Diu' => 'Gujarati',
    'West Bengal' || 'Tripura' => 'Bengali',
    'Odisha' => 'Odia',
    'Punjab' => 'Punjabi',
    'Assam' => 'Assamese',
    'Goa' => 'Konkani',
    'Manipur' => 'Manipuri',
    'Mizoram' => 'Mizo',
    'Meghalaya' => 'Khasi',
    _ => 'Hindi',
  },
];
