/// One rule for every search box: each word must be somewhere in the text, and
/// the words people really type mean the same as the ones on the page.
const _same = <String, List<String>>{
  'bukhar': ['fever'],
  'jwara': ['fever'],
  'temperature': ['fever'],
  'khansi': ['cough'],
  'kemmu': ['cough'],
  'cold': ['cough', 'cold'],
  'dast': ['stool'],
  'motion': ['stool'],
  'motions': ['stool'],
  'diarrhoea': ['stool'],
  'diarrhea': ['stool'],
  'potty': ['stool', 'nappies'],
  'poop': ['stool'],
  'ulti': ['vomit'],
  'vomiting': ['vomit'],
  'doodh': ['milk'],
  'haalu': ['milk'],
  'diaper': ['nappies', 'nappy'],
  'diapers': ['nappies', 'nappy'],
  'teeka': ['vaccine'],
  'lasike': ['vaccine'],
  'injection': ['vaccine'],
  'vaccination': ['vaccine'],
  'sonography': ['scan'],
  'ultrasound': ['scan'],
  'usg': ['scan'],
  'bp': ['pressure'],
  'diabetes': ['sugar'],
  'infertile': ['infertility', 'fertility'],
  'banjhpan': ['infertility', 'fertility'],
  'bandhyatva': ['infertility', 'fertility'],
  'conceive': ['infertility', 'fertility', 'getting ready'],
  'ivf': ['ivf'],
  'sperm': ['semen', 'sperm'],
  'hsg': ['tubes'],
  'amh': ['amh'],
  'gynac': ['women', 'pregnancy doctor'],
  'gynaecologist': ['women', 'pregnancy doctor'],
  'gynecologist': ['women', 'pregnancy doctor'],
  'pediatrician': ['child doctor'],
  'paediatrician': ['child doctor'],
  'babysitter': ['nanny'],
  'ayah': ['nanny'],
  'seizure': ['fit'],
  'convulsion': ['fit'],
  'c-section': ['caesarean'],
  'csection': ['caesarean'],
  'cesarean': ['caesarean'],
  'contraception': ['protection'],
  'condom': ['protection'],
  'kabz': ['constipation'],
  'hard': ['constipation', 'hard'],
  'khujli': ['itch'],
  'rash': ['rash', 'skin'],
  'height': ['height', 'growth'],
  'pmos': ['pcos'],
  'mtp': ['ending a pregnancy'],
  'abuse': ['hurts', 'touch'],
  'violence': ['hurts'],
  'saanp': ['snake'],
  'haavu': ['snake'],
  'peeliya': ['yellow', 'jaundice'],
  'kamale': ['yellow', 'jaundice'],
  'delivery': ['birth', 'labour'],
  'loose': ['stool', 'loose'],
  'pneumonia': ['breath'],
  'cpr': ['not breathing'],
  'iud': ['copper'],
  'tubectomy': ['family is complete'],
  'eczema': ['itchy'],
  'daad': ['ring'],
  'job': ['work'],
  'office': ['work'],
  'depression': ['mood', 'low'],
  'sad': ['mood', 'low'],
};

/// What matters least in “my baby has a fever”.
const _quiet = {
  'a',
  'an',
  'the',
  'my',
  'is',
  'has',
  'have',
  'of',
  'in',
  'to',
  'for',
  'and', //
  'baby', 'babys', 'child', 'kid', 'son', 'daughter', 'wife', 'me', 'hai', //
  'i', 'am', 'on', 'with', 'how', 'what', 'when', 'do', 'does', 'can', 'it', //
};

List<String> _words(String q) {
  final all = q
      .toLowerCase()
      .split(RegExp(r'[\s,.?!]+'))
      .where((w) => w != '')
      .toList();
  final main = all.where((w) => !_quiet.contains(w)).toList();
  return main.isEmpty ? all : main;
}

bool _in(String text, String word) {
  // Short words match only the start of a word: “fit” is not in “benefit”.
  return RegExp('(^|[^a-z])${RegExp.escape(word)}').hasMatch(text);
}

/// 0 when it does not fit, more when the title fits.
int fits(String query, String title, [String rest = '']) {
  final words = _words(query);
  if (words.isEmpty) return 0;
  final t = title.toLowerCase(), all = '$t ${rest.toLowerCase()}';
  var score = 1;
  for (final w in words) {
    final any = [w, ...?_same[w]];
    if (any.any((x) => _in(t, x))) {
      score += 2;
    } else if (!any.any((x) => _in(all, x))) {
      return 0;
    }
  }
  return score;
}

/// The best first; equals keep their order.
List<T> found<T>(
  String query,
  Iterable<T> list,
  String Function(T) title, [
  String Function(T)? rest,
]) {
  final hits =
      [
          for (final (n, x) in list.indexed)
            (fits(query, title(x), rest?.call(x) ?? ''), n, x),
        ].where((h) => h.$1 > 0).toList()
        ..sort((a, b) => a.$1 != b.$1 ? b.$1 - a.$1 : a.$2 - b.$2);
  return [for (final h in hits) h.$3];
}

/// Words that should show the emergency page before anything else.
bool urgent(String query) {
  final q = query.toLowerCase();
  return const [
    'bleed', 'not breathing', 'breathless', 'cannot breathe', 'blue', 'fits', //
    'seizure', 'convulsion', 'unconscious', 'faint', 'chok', 'poison', //
    'swallow', 'burn', 'snake', 'drown', 'emergency', 'ambulance', //
    'not moving', 'moving less', 'suicide', 'kill', 'die', 'waters broke', //
    'chest pain', 'accident',
  ].any((w) => _in(q, w));
}
