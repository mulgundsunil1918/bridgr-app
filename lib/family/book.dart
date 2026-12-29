import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import 'keeps.dart';
import 'memory.dart';
import 'paper.dart';
import 'shared.dart';

/// Photos are decoded once, so the same picture is not unpacked for every
/// page that shows it.
final _photos = <String, Uint8List>{};
Uint8List photoOf(Keep x) {
  final all = x.image!;
  final key = '${x.id}.${all.length}.${all.hashCode}';
  if (_photos.length > 60) _photos.clear();
  return _photos[key] ??= base64Decode(all);
}

/// The pages a family can add around its memories.
enum BookPart {
  birth('The day you were born', 'Date, time and weight'),
  firsts('All your firsts', 'With a line to write in for the rest'),
  growth('How you grew', 'Weight and height by age'),
  family('The people who love you', 'A line for each to write'),
  prints('Hand and footprints', 'Two frames for ink or paint'),
  birthday('Every birthday', 'Favourite food, song and friend, each year'),
  notes('A page to write on', 'Ruled lines, for later');

  const BookPart(this.title, this.sub);
  final String title, sub;

  /// Before the birth only some pages make sense.
  bool suits(Member m) =>
      m.isChild || this == family || this == prints || this == notes;
}

/// How one memory book looks. Kept on this device, as a small piece of text.
class BookPlan {
  BookPlan({
    this.title = '',
    this.words = '',
    this.shade = 0,
    this.cover = 'drawing',
    this.photo = '',
    this.each = 3,
    this.newest = false,
    this.dates = true,
    this.drawings = true,
    this.numbers = true,
    Set<String>? parts,
    Set<String>? out,
  }) : parts = parts ?? {},
       out = out ?? {};

  String title, words;

  /// Which of [coversOf] the cover is.
  int shade;

  /// drawing, photo or plain
  String cover;

  /// The memory whose photo is on the cover.
  String photo;

  /// Memories to a page, 1 to 4.
  int each;
  bool newest, dates, drawings, numbers;

  /// Extra pages, by the name of [BookPart].
  final Set<String> parts;

  /// Memories left out of the book.
  final Set<String> out;

  static BookPlan of(String? text) {
    if (text == null) return BookPlan(parts: {'birth', 'firsts'});
    try {
      final j = jsonDecode(text) as Map<String, dynamic>;
      Set<String> set(String k) => {...?(j[k] as List?)?.cast<String>()};
      return BookPlan(
        title: j['title'] as String? ?? '',
        words: j['words'] as String? ?? '',
        shade: j['shade'] as int? ?? 0,
        cover: j['cover'] as String? ?? 'drawing',
        photo: j['photo'] as String? ?? '',
        each: (j['each'] as int? ?? 3).clamp(1, 4),
        newest: j['newest'] == true,
        dates: j['dates'] != false,
        drawings: j['drawings'] != false,
        numbers: j['numbers'] != false,
        parts: set('parts'),
        out: set('out'),
      );
    } on Object {
      return BookPlan(parts: {'birth', 'firsts'});
    }
  }

  String text() => jsonEncode({
    'title': title,
    'words': words,
    'shade': shade,
    'cover': cover,
    'photo': photo,
    'each': each,
    'newest': newest,
    'dates': dates,
    'drawings': drawings,
    'numbers': numbers,
    'parts': [...parts],
    'out': [...out],
  });
}

/// The plan this device keeps for somebody's book.
BookPlan planOf(Store s, Member m) => BookPlan.of(s.picks['book.${m.id}']);

/// A cover is a shade of the book's own colour, or navy, or white.
typedef Cover = ({String name, Color back, Color ink});
List<Cover> coversOf(ToneName tone) {
  final t = Palette.day.tone(tone), navy = Palette.day.tone(ToneName.plain);
  return [
    (name: 'Soft', back: t.tint, ink: t.deep),
    (name: 'Light', back: t.bold, ink: t.deep),
    (name: 'Deep', back: t.solid, ink: Colors.white),
    (name: 'Navy', back: navy.solid, ink: Colors.white),
    (name: 'White', back: Colors.white, ink: t.deep),
  ];
}

// The book is paper: always the day colours, even when the app is dark.
final _ink = Palette.day.ink,
    _soft = Palette.day.soft,
    _rule = Palette.day.line;
const _wide = 794.0, _tall = 1123.0;

/// The memories that go in, in order.
List<Keep> inBook(BookPlan b, List<Keep> all) {
  final list = [
    for (final x in all)
      if (!b.out.contains(x.id)) x,
  ]..sort((a, c) => a.at.compareTo(c.at));
  return b.newest ? list.reversed.toList() : list;
}

/// Every page of the book. The same pages are shown on screen and printed.
List<SheetOfPaper> bookPages(Store s, Member m, BookPlan b, List<Keep> all) {
  final tone = toneOf(m, s.now);
  final t = Palette.day.tone(tone);
  final cover = coversOf(tone)[b.shade.clamp(0, 4)];
  final list = inBook(b, all);
  final front = b.cover != 'photo'
      ? null
      : (all.where((x) => x.id == b.photo && x.image != null).firstOrNull ??
            list.where((x) => x.image != null).firstOrNull);
  final name = b.title.trim() == ''
      ? (m.isChild ? m.name : 'Dear baby')
      : b.title.trim();
  final sheets = <SheetOfPaper>[
    SheetOfPaper(
      [
        SizedBox(
          height: _tall,
          child: _Cover(m, name, cover, b.cover, front, list),
        ),
      ],
      color: cover.back,
      pad: 0,
    ),
  ];
  void page(List<Widget> children) {
    final n = sheets.length + 1;
    sheets.add(
      SheetOfPaper([
        SizedBox(
          height: _tall - 112,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
              if (b.numbers || b.drawings)
                SizedBox(
                  height: 32,
                  child: Row(
                    children: [
                      if (b.numbers)
                        Text('$n', style: T.body.copyWith(color: _soft)),
                      const Spacer(),
                      if (b.drawings)
                        Doodle(
                          m.isChild ? Dood.feet : Dood.heart,
                          size: 30,
                          color: t.mark,
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ]),
    );
  }

  bool has(BookPart x) => b.parts.contains(x.name) && x.suits(m);

  if (b.words.trim() != '') {
    page([
      const Spacer(),
      Text(
        b.words.trim(),
        textAlign: TextAlign.center,
        maxLines: 14,
        overflow: TextOverflow.ellipsis,
        style: T.title.copyWith(fontSize: 32, height: 1.4, color: _ink),
      ),
      const Spacer(),
    ]);
  }
  if (has(BookPart.birth)) page(_birth(s, m, t));

  // Letters get a page of their own; the rest share.
  final waiting = <Keep>[];
  void flush() {
    if (waiting.isEmpty) return;
    page(_memories(m, [...waiting], b, tone));
    waiting.clear();
  }

  for (final x in list) {
    if (x.kind == KeepKind.letter && x.text.length > 90) {
      flush();
      page(_letter(m, x, b, tone));
      continue;
    }
    waiting.add(x);
    if (waiting.length == b.each) flush();
  }
  flush();

  if (has(BookPart.firsts)) page(_firsts(m, all, t));
  if (has(BookPart.growth)) page(_growth(s, m, t));
  if (has(BookPart.family)) page(_family(s, m, t));
  if (has(BookPart.prints)) page(_prints(m, t));
  if (has(BookPart.birthday)) page(_birthdays(t));
  if (has(BookPart.notes)) {
    page([_heading('For later', t), ..._lines(20)]);
  }
  return sheets;
}

Widget _heading(String text, Tone t) => Padding(
  padding: const EdgeInsets.only(bottom: 24),
  child: Text(text, style: T.display.copyWith(fontSize: 40, color: t.deep)),
);

List<Widget> _lines(int n) => [
  for (var i = 0; i < n; i++)
    Container(
      height: 44,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: _rule)),
      ),
    ),
];

class _Cover extends StatelessWidget {
  const _Cover(this.m, this.name, this.c, this.kind, this.photo, this.list);
  final Member m;
  final String name, kind;
  final Cover c;
  final Keep? photo;
  final List<Keep> list;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(72),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (photo != null)
          Container(
            width: 520,
            height: 520,
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Image.memory(
              photoOf(photo!),
              fit: BoxFit.cover,
              gaplessPlayback: true,
            ),
          )
        else if (kind == 'drawing')
          Doodle(m.isChild ? Dood.feet : Dood.heart, size: 340, color: c.ink),
        SizedBox(height: kind == 'plain' ? 0 : 56),
        Text(
          name,
          textAlign: TextAlign.center,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: T.display.copyWith(fontSize: 64, color: c.ink),
        ),
        const SizedBox(height: 16),
        Text(
          'Memory book',
          style: T.title.copyWith(fontSize: 28, color: c.ink),
        ),
        if (list.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(_span(list), style: T.body.copyWith(fontSize: 20, color: c.ink)),
        ],
      ],
    ),
  );

  static String _span(List<Keep> l) {
    final a = l.map((x) => x.at).reduce((a, b) => a.isBefore(b) ? a : b);
    final b = l.map((x) => x.at).reduce((a, b) => a.isAfter(b) ? a : b);
    return a == b ? When.full(a) : '${When.full(a)} to ${When.full(b)}';
  }
}

/// The photo of a memory for paper, or a drawing, or nothing.
Widget? _picture(Keep x, BookPlan b, ToneName tone, double drawing) =>
    x.image != null || b.drawings
    ? ClipRRect(
        borderRadius: BorderRadius.circular(R.md),
        child: MemoryFace(x, tone: tone, size: drawing),
      )
    : null;

Widget _said(Member m, Keep x, BookPlan b, double size, {int lines = 6}) =>
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          x.text,
          maxLines: lines,
          overflow: TextOverflow.ellipsis,
          style: T.title.copyWith(fontSize: size, height: 1.25, color: _ink),
        ),
        if (b.dates) ...[
          const SizedBox(height: 8),
          Text(
            m.isChild && m.dob != null
                ? '${When.full(x.at)}\n${whenOf(m, x)}'
                : When.full(x.at),
            style: T.body.copyWith(fontSize: 17, color: _soft),
          ),
        ],
      ],
    );

List<Widget> _memories(Member m, List<Keep> l, BookPlan b, ToneName tone) {
  switch (b.each) {
    case 1:
      final x = l.first, pic = _picture(x, b, tone, 240);
      return [
        if (pic == null) const Spacer(),
        if (pic != null) SizedBox(height: 660, child: pic),
        const SizedBox(height: 32),
        _said(m, x, b, 34),
        if (pic == null) const Spacer(),
      ];
    case 4:
      return [
        for (var i = 0; i < l.length; i += 2)
          SizedBox(
            height: 476,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var k = i; k < i + 2; k++) ...[
                  if (k > i) const SizedBox(width: 32),
                  Expanded(
                    child: k >= l.length
                        ? const SizedBox()
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (_picture(l[k], b, tone, 120) case final pic?)
                                SizedBox(height: 300, child: pic),
                              const SizedBox(height: 16),
                              _said(m, l[k], b, 21, lines: 3),
                            ],
                          ),
                  ),
                ],
              ],
            ),
          ),
      ];
    default:
      final tall = b.each == 2 ? 464.0 : 312.0;
      return [
        for (final x in l)
          Container(
            height: tall,
            padding: const EdgeInsets.only(bottom: 24),
            child: Row(
              children: [
                if (_picture(x, b, tone, 130) case final pic?) ...[
                  SizedBox(
                    width: b.each == 2 ? 360 : 288,
                    height: tall,
                    child: pic,
                  ),
                  const SizedBox(width: 32),
                ],
                Expanded(child: _said(m, x, b, 25)),
              ],
            ),
          ),
      ];
  }
}

List<Widget> _letter(Member m, Keep x, BookPlan b, ToneName tone) => [
  _heading('A letter to you', Palette.day.tone(tone)),
  if (b.dates)
    Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        When.full(x.at),
        style: T.body.copyWith(fontSize: 18, color: _soft),
      ),
    ),
  if (x.image != null) ...[
    SizedBox(height: 380, child: _picture(x, b, tone, 120)),
    const SizedBox(height: 24),
  ],
  Expanded(
    child: Text(
      x.text,
      overflow: TextOverflow.fade,
      style: T.title.copyWith(
        fontSize: x.text.length > 700 ? 18 : 24,
        height: 1.5,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: _ink,
      ),
    ),
  ),
];

Widget _fact(String a, String b, Tone t) => Container(
  padding: const EdgeInsets.symmetric(vertical: 16),
  decoration: BoxDecoration(
    border: Border(bottom: BorderSide(color: _rule)),
  ),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 260,
        child: Text(a, style: T.body.copyWith(fontSize: 20, color: _soft)),
      ),
      Expanded(
        child: Text(
          b,
          style: T.title.copyWith(fontSize: 24, height: 1.25, color: _ink),
        ),
      ),
    ],
  ),
);

/// Weights and heights, oldest first, one of each kind for a day.
List<({DateTime at, double? kg, double? cm})> _sizes(Store s, Member m) {
  final by = <DateTime, ({double? kg, double? cm})>{};
  for (final x in s.measures) {
    if (x.memberId != m.id || (x.kind != 'weight' && x.kind != 'length')) {
      continue;
    }
    final d = day(x.at), was = by[d];
    by[d] = x.kind == 'weight'
        ? (kg: x.value, cm: was?.cm)
        : (kg: was?.kg, cm: x.value);
  }
  return [
    for (final d in by.keys.toList()..sort())
      (at: d, kg: by[d]!.kg, cm: by[d]!.cm),
  ];
}

String _num(double? x, String unit) => x == null
    ? ''
    : '${x.toStringAsFixed(x == x.roundToDouble() ? 0 : 1)} $unit';

List<Widget> _birth(Store s, Member m, Tone t) {
  final at = m.bornAt;
  final first = m.dob == null
      ? null
      : _sizes(s, m)
            .where((x) => x.kg != null && daysBetween(m.dob!, x.at) < 4)
            .firstOrNull;
  return [
    _heading('The day you were born', t),
    _fact('Your name', m.name, t),
    _fact('Date', m.dob == null ? '' : When.full(m.dob!), t),
    _fact(
      'Time',
      at == null ? '' : When.time(DateTime(2000, 1, 1, at ~/ 60, at % 60)),
      t,
    ),
    _fact(
      'Weight',
      first?.kg == null ? '' : '${first!.kg!.toStringAsFixed(2)} kg',
      t,
    ),
    _fact('Place', '', t),
    _fact('Who held you first', '', t),
    _fact('Why we chose your name', '', t),
    ..._lines(5),
  ];
}

List<Widget> _firsts(Member m, List<Keep> all, Tone t) {
  final ideas = m.isChild ? firstsList : letterIdeas;
  return [
    _heading('All your firsts', t),
    for (final f in ideas)
      _First(f, all.where((x) => x.text.startsWith(f)).lastOrNull, m),
  ];
}

class _First extends StatelessWidget {
  const _First(this.f, this.x, this.m);
  final String f;
  final Keep? x;
  final Member m;
  @override
  Widget build(BuildContext context) => Container(
    height: 62,
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: _rule)),
    ),
    child: Row(
      children: [
        SizedBox(
          width: 300,
          child: Text(f, style: T.title.copyWith(fontSize: 22, color: _ink)),
        ),
        Expanded(
          child: Text(
            x == null
                ? ''
                : '${When.full(x!.at)}, ${whenOf(m, x!).toLowerCase()}',
            maxLines: 2,
            style: T.body.copyWith(fontSize: 18, color: _soft),
          ),
        ),
      ],
    ),
  );
}

List<Widget> _growth(Store s, Member m, Tone t) {
  final all = _sizes(s, m);
  // At most fourteen lines: the first, the last, and an even spread between.
  final step = all.length <= 14 ? 1.0 : (all.length - 1) / 13;
  final rows = [
    for (var i = 0; i < (all.length <= 14 ? all.length : 14); i++)
      all[(i * step).round()],
  ];
  Widget line(String a, String b, String c, {bool top = false}) => Container(
    height: 52,
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: _rule)),
    ),
    child: Row(
      children: [
        for (final (i, x) in [a, b, c].indexed)
          Expanded(
            flex: i == 0 ? 2 : 1,
            child: Text(
              x,
              style: T.body.copyWith(
                fontSize: 19,
                color: top ? _soft : _ink,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
      ],
    ),
  );
  return [
    _heading('How you grew', t),
    line('Age', 'Weight', 'Height', top: true),
    for (final x in rows)
      line(
        m.dob == null
            ? When.full(x.at)
            : (daysBetween(m.dob!, x.at) == 0
                  ? 'At birth'
                  : ageInWords(m.dob!, x.at)),
        _num(x.kg, 'kg'),
        _num(x.cm, 'cm'),
      ),
    // Room to write in the years to come.
    for (var i = rows.length; i < 14; i++) line('', '', ''),
  ];
}

List<Widget> _family(Store s, Member m, Tone t) {
  final names = [
    for (final x in s.family.members)
      if (x.id != m.id) x.name,
  ].take(4).toList();
  return [
    _heading('The people who love you', t),
    for (final n in [...names, for (var i = names.length; i < 5; i++) ''])
      SizedBox(
        height: 176,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 32,
              child: Text(
                n == '' ? 'From' : 'From $n',
                style: T.title.copyWith(fontSize: 22, color: _ink),
              ),
            ),
            ..._lines(3),
          ],
        ),
      ),
  ];
}

List<Widget> _prints(Member m, Tone t) => [
  _heading(m.isChild ? 'Your hand and foot' : 'Your first prints', t),
  for (final x in ['Hand', 'Foot'])
    Expanded(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Container(
          alignment: Alignment.bottomLeft,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            border: Border.all(color: t.mark, width: 2),
            borderRadius: BorderRadius.circular(R.md),
          ),
          child: Text(
            '$x, on the date',
            style: T.body.copyWith(fontSize: 18, color: _soft),
          ),
        ),
      ),
    ),
];

List<Widget> _birthdays(Tone t) => [
  _heading('Every birthday', t),
  for (final n in [1, 2, 3, 4, 5])
    Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              '$n',
              style: T.display.copyWith(fontSize: 56, color: t.deep),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                for (final x in [
                  'Favourite food',
                  'Favourite song',
                  'Best friend',
                ])
                  Container(
                    height: 48,
                    alignment: Alignment.bottomLeft,
                    padding: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: _rule)),
                    ),
                    child: Text(
                      x,
                      style: T.body.copyWith(fontSize: 17, color: _soft),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
];

/// One thing that would make the book better, and the button that does it.
typedef BookIdea = ({IconData icon, String title, String sub, String act});

class MemoryBookPage extends StatefulWidget {
  const MemoryBookPage(this.id, {super.key});
  final String id;
  @override
  State<MemoryBookPage> createState() => _BookPageState();
}

enum _Part { cover, pages, memories }

class _BookPageState extends State<MemoryBookPage> {
  _Part part = _Part.cover;
  late final String key = 'book.${widget.id}';
  late final BookPlan b = BookPlan.of(context.act.picks[key]);
  late final title = TextEditingController(text: b.title);
  late final words = TextEditingController(text: b.words);
  bool busy = false;

  @override
  void dispose() {
    title.dispose();
    words.dispose();
    super.dispose();
  }

  void set(VoidCallback f) {
    setState(f);
    context.act.pickFor(key, b.text());
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, m = s.family.member(widget.id);
    if (m == null) return const Missing(home: '/f/today');
    final tone = toneOf(m, s.now);
    final all = memoriesOf(s, m), covers = coversOf(tone);
    final sheets = bookPages(s, m, b, all);
    final photos = all.where((x) => x.image != null).toList();
    final kind = m.isChild ? KeepKind.moment : KeepKind.letter;

    Widget toggle(String title, String? sub, bool on, ValueChanged<bool> to) =>
        SwitchListTile(
          contentPadding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
          value: on,
          onChanged: to,
          title: Text(title, style: T.strong.copyWith(color: c.ink)),
          subtitle: sub == null
              ? null
              : Text(sub, style: T.small.copyWith(color: c.soft)),
        );
    Widget chips(List<(String, bool, VoidCallback)> l) => Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [for (final (a, on, tap) in l) Pick(a, on, tap)],
    );

    // ── What would make it better ─────────────────────────────────────────
    final bare = all
        .where((x) => x.image == null && x.kind == KeepKind.moment)
        .toList();
    final missing = [
      for (final f in m.isChild ? firstsList : letterIdeas)
        if (!all.any((x) => x.text.startsWith(f))) f,
    ];
    final ideas = <(BookIdea, VoidCallback)>[
      if (photos.isEmpty)
        (
          (
            icon: Ph.camera,
            title: 'Add your first photo',
            sub: 'A book with photos is the one people keep',
            act: 'Add',
          ),
          () => addMoment(context, m, kind: kind),
        )
      else if (b.cover != 'photo')
        (
          (
            icon: Ph.camera,
            title: 'Put a photo on the cover',
            sub: 'You have ${count(photos.length, 'photo')} to choose from',
            act: 'Do it',
          ),
          () => set(() {
            b.cover = 'photo';
            b.photo = photos.first.id;
          }),
        ),
      if (b.words.trim() == '')
        (
          (
            icon: Ph.note,
            title: 'Write a few words for the first page',
            sub: m.isChild
                ? 'To ${m.name}, with love from us'
                : 'To you, with love',
            act: 'Use this',
          ),
          () => set(
            () => words.text = b.words = m.isChild
                ? 'To ${m.name}, with love from us'
                : 'To you, with love',
          ),
        ),
      if (bare.isNotEmpty && photos.isNotEmpty)
        (
          (
            icon: Ph.camera,
            title: 'Add a photo to “${bare.first.text}”',
            sub: bare.length == 1
                ? 'The only memory without one'
                : '${count(bare.length, 'memory', 'memories')} have none yet',
            act: 'Add',
          ),
          () => editMemory(context, m, bare.first),
        ),
      if (missing.isNotEmpty)
        (
          (
            icon: Ph.star,
            title: 'Add “${missing.first}”',
            sub: 'If it has happened, before you forget the day',
            act: 'Add',
          ),
          () => addMoment(context, m, text: missing.first, kind: kind),
        ),
      if (m.isChild && !all.any((x) => x.kind == KeepKind.letter))
        (
          (
            icon: Ph.heart,
            title: 'Write ${m.name} a letter',
            sub: 'What you want them to know one day. It gets its own page',
            act: 'Write',
          ),
          () => addMoment(context, m, kind: KeepKind.letter),
        ),
      if (!b.parts.contains('prints'))
        (
          (
            icon: Ph.baby,
            title: 'Leave room for a hand and a footprint',
            sub: 'Press them on after you print',
            act: 'Add page',
          ),
          () => set(() => b.parts.add('prints')),
        ),
      if (!b.parts.contains('family'))
        (
          (
            icon: Ph.usersThree,
            title: 'Ask the family to write a line',
            sub: 'A page with a space for each person',
            act: 'Add page',
          ),
          () => set(() => b.parts.add('family')),
        ),
    ];

    Future<void> make({bool print = false}) async {
      if (busy) return;
      setState(() => busy = true);
      try {
        // Photos have to be ready before a page is turned into a picture.
        for (final x in all) {
          if (x.image != null && context.mounted) {
            await precacheImage(MemoryImage(photoOf(x)), context);
          }
        }
        if (!context.mounted) return;
        await saveSheets(
          context,
          '${m.name}, memory book',
          sheets,
          print: print,
        );
      } finally {
        if (mounted) setState(() => busy = false);
      }
    }

    final options = <Widget>[
      Pad(
        bottom: 12,
        child: chips([
          for (final (x, name) in [
            (_Part.cover, 'Cover'),
            (_Part.pages, 'Pages'),
            if (all.isNotEmpty) (_Part.memories, 'Memories'),
          ])
            (name, part == x, () => setState(() => part = x)),
        ]),
      ),
      if (part == _Part.cover)
        Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Labelled(
                'Name on the cover',
                Input(
                  title,
                  label: 'Name on the cover',
                  hint: m.isChild ? m.name : 'Dear baby',
                  max: 40,
                  onChanged: (v) => set(() => b.title = v),
                ),
              ),
              Labelled(
                'Picture',
                chips([
                  for (final (k, label) in [
                    ('drawing', 'A drawing'),
                    if (photos.isNotEmpty) ('photo', 'A photo'),
                    ('plain', 'Words only'),
                  ])
                    (
                      label,
                      b.cover == k,
                      () => set(() {
                        b.cover = k;
                        if (k == 'photo' && b.photo == '') {
                          b.photo = photos.first.id;
                        }
                      }),
                    ),
                ]),
              ),
              if (b.cover == 'photo' && photos.length > 1)
                Labelled(
                  'Which photo',
                  SizedBox(
                    height: 72,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: photos.length,
                      separatorBuilder: (_, _) => gap(8),
                      itemBuilder: (_, i) {
                        final x = photos[i], on = b.photo == x.id;
                        return Semantics(
                          button: true,
                          selected: on,
                          label: x.text,
                          excludeSemantics: true,
                          child: InkWell(
                            onTap: () => set(() => b.photo = x.id),
                            child: Container(
                              width: 72,
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(R.md),
                                border: Border.all(
                                  color: on ? c.tone(tone).solid : c.line,
                                  width: on ? 3 : 1,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(R.md),
                                child: MemoryFace(x, tone: tone),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              Labelled(
                'Colour',
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (i, x) in covers.indexed)
                      Semantics(
                        button: true,
                        selected: b.shade == i,
                        label: x.name,
                        excludeSemantics: true,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(R.md),
                          onTap: () => set(() => b.shade = i),
                          child: SizedBox(
                            width: 56,
                            child: Column(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: x.back,
                                    borderRadius: BorderRadius.circular(R.md),
                                    border: Border.all(
                                      color: b.shade == i ? c.ink : c.line,
                                      width: b.shade == i ? 3 : 1,
                                    ),
                                  ),
                                  child: b.shade == i
                                      ? Icon(Ph.check, size: 20, color: x.ink)
                                      : null,
                                ),
                                gap(4),
                                Text(
                                  x.name,
                                  style: T.small.copyWith(color: c.ink),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Labelled(
                'Words on the first page',
                Input(
                  words,
                  label: 'Words on the first page',
                  hint: 'Leave it empty for no such page',
                  lines: 2,
                  max: 300,
                  onChanged: (v) => set(() => b.words = v),
                ),
              ),
            ],
          ),
        ),
      if (part == _Part.pages) ...[
        Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Labelled(
                'Memories on a page',
                chips([
                  for (final n in [1, 2, 3, 4])
                    ('$n', b.each == n, () => set(() => b.each = n)),
                ]),
              ),
              Labelled(
                'Order',
                chips([
                  (
                    'Oldest first',
                    !b.newest,
                    () => set(() => b.newest = false),
                  ),
                  ('Newest first', b.newest, () => set(() => b.newest = true)),
                ]),
              ),
            ],
          ),
        ),
        gap(12),
        More(
          'Extra pages',
          '${BookPart.values.where((x) => x.suits(m) && b.parts.contains(x.name)).length} chosen',
          icon: Ph.plus,
          tone: tone,
          child: Column(
            children: [
              for (final x in BookPart.values)
                if (x.suits(m))
                  toggle(
                    x.title,
                    x.sub,
                    b.parts.contains(x.name),
                    (v) => set(
                      () => v ? b.parts.add(x.name) : b.parts.remove(x.name),
                    ),
                  ),
            ],
          ),
        ),
        More(
          'Small details',
          'Dates, drawings and page numbers',
          icon: Ph.gear,
          tone: tone,
          child: Column(
            children: [
              toggle(
                'Show dates and ages',
                null,
                b.dates,
                (v) => set(() => b.dates = v),
              ),
              toggle(
                'Show small drawings',
                'Also where a memory has no photo',
                b.drawings,
                (v) => set(() => b.drawings = v),
              ),
              toggle(
                'Show page numbers',
                null,
                b.numbers,
                (v) => set(() => b.numbers = v),
              ),
            ],
          ),
        ),
      ],
      if (part == _Part.memories)
        Rows([
          for (final x in all)
            SwitchListTile(
              contentPadding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
              value: !b.out.contains(x.id),
              onChanged: (v) =>
                  set(() => v ? b.out.remove(x.id) : b.out.add(x.id)),
              secondary: ClipRRect(
                borderRadius: BorderRadius.circular(R.md),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: MemoryFace(x, tone: tone, size: 30),
                ),
              ),
              title: Text(
                x.text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: T.strong.copyWith(color: c.ink),
              ),
              subtitle: Text(
                When.full(x.at),
                style: T.small.copyWith(color: c.soft),
              ),
            ),
        ], indent: 80),
      if (ideas.isNotEmpty) ...[
        const _Head('Ideas for your book'),
        Rows([
          for (final (x, tap) in ideas.take(2))
            Item(
              lead: Glyph(x.icon, tone: tone),
              title: x.title,
              sub: x.sub,
              trail: Text(
                x.act,
                style: T.strong.copyWith(color: c.tone(tone).deep),
              ),
              onTap: tap,
            ),
        ], indent: 78),
      ],
      gap(12),
    ];

    return Screen(
      home: '/f/memories/${m.id}',
      width: deskWidth,
      tone: tone,
      art: Doodle(m.isChild ? Dood.feet : Dood.heart, size: 72, turn: .08),
      title: m.isChild ? '${m.name}’s book' : 'Your baby’s book',
      lead: '${count(sheets.length, 'page')}, ready to print on A4 paper.',
      bottom: Row(
        children: [
          Expanded(
            flex: 3,
            child: Btn(
              busy ? 'Making your book' : 'Save as PDF',
              busy ? null : make,
              icon: Ph.filePdf,
            ),
          ),
          gap(8),
          Expanded(
            flex: 2,
            child: Btn(
              'Print',
              busy ? null : () => make(print: true),
              second: true,
              icon: Ph.printer,
            ),
          ),
        ],
      ),
      children: [
        Cols(flex: 5, [
          Side(
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _Preview(sheets),
            ),
          ),
          ...options,
        ]),
      ],
    );
  }
}

class _Head extends StatelessWidget {
  const _Head(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Pad(
    top: 16,
    bottom: 8,
    child: Semantics(
      header: true,
      child: Text(text, style: T.head.copyWith(color: context.c.ink)),
    ),
  );
}

/// One real page of the book, made small.
class MiniPage extends StatelessWidget {
  const MiniPage(this.sheet, this.label, {super.key});
  final SheetOfPaper sheet;
  final String label;
  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: _wide / _tall,
    child: Semantics(
      image: true,
      label: label,
      excludeSemantics: true,
      child: Container(
        foregroundDecoration: BoxDecoration(
          border: Border.all(color: context.c.line),
          borderRadius: BorderRadius.circular(R.sm),
        ),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(R.sm)),
        child: FittedBox(
          alignment: Alignment.topCenter,
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          child: SizedBox(width: _wide, height: _tall, child: sheet),
        ),
      ),
    ),
  );
}

/// The real pages, to look through before printing: side by side on a phone,
/// one large page at a time on a desktop.
class _Preview extends StatefulWidget {
  const _Preview(this.sheets);
  final List<SheetOfPaper> sheets;
  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  int at = 0;
  @override
  Widget build(BuildContext context) {
    final c = context.c, all = widget.sheets, n = all.length;
    String name(int i) => 'Page ${i + 1} of $n';
    if (context.isWide) {
      final i = at.clamp(0, n - 1);
      return Tile(
        pad: 16,
        child: Column(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: MiniPage(all[i], name(i)),
            ),
            gap(8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconAct(
                  Ph.caretLeft,
                  'Page before',
                  i == 0 ? null : () => setState(() => at = i - 1),
                ),
                SizedBox(
                  width: 120,
                  child: Text(
                    i == 0 ? 'Cover' : name(i),
                    textAlign: TextAlign.center,
                    style: T.body.copyWith(color: c.ink),
                  ),
                ),
                IconAct(
                  Ph.caretRight,
                  'Next page',
                  i == n - 1 ? null : () => setState(() => at = i + 1),
                ),
              ],
            ),
          ],
        ),
      );
    }
    return SizedBox(
      height: 300,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: gutter),
        itemCount: n,
        separatorBuilder: (_, _) => gap(12),
        itemBuilder: (_, i) => Column(
          children: [
            Expanded(child: MiniPage(all[i], name(i))),
            gap(8),
            Text(
              i == 0 ? 'Cover' : '${i + 1}',
              style: T.small.copyWith(color: c.soft),
            ),
          ],
        ),
      ),
    );
  }
}
