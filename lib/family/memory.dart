import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/models.dart';
import '../domain/pregnancy.dart';
import '../domain/store.dart';
import 'book.dart';
import 'keeps.dart';
import 'shared.dart';

/// Everything in one book: moments of a child, and the letters written before
/// the birth. Newest first.
List<Keep> memoriesOf(Store s, Member m) {
  final out = [
    ...keepsOf(s, KeepKind.moment, m.id),
    ...keepsOf(s, KeepKind.letter, m.id),
  ];
  if (m.isChild && m.dob != null) {
    for (final x in s.keeps) {
      if (x.kind != KeepKind.letter ||
          x.familyId != s.familyId ||
          x.memberId == m.id) {
        continue;
      }
      final before = daysBetween(x.at, m.dob!);
      if (before >= 0 && before < 310) out.add(x);
    }
  }
  return out..sort((a, b) => b.at.compareTo(a.at));
}

/// "At 14 months", "Week 24", or the plain date.
String whenOf(Member m, Keep x) {
  if (m.isChild && m.dob != null) {
    return x.at.isBefore(m.dob!)
        ? 'Before the birth'
        : (daysBetween(m.dob!, x.at) == 0
              ? 'The day of birth'
              : 'At ${ageInWords(m.dob!, x.at)}');
  }
  if (m.edd != null) {
    final w = Pregnancy.weeksAt(m.edd!, x.at);
    if (w > 0 && w < 43) return 'Week $w';
  }
  return When.date(x.at);
}

const _drawn = [Dood.feet, Dood.star, Dood.balloon, Dood.kite, Dood.heart];

/// The photo of a memory, or a drawing when there is none.
class MemoryFace extends StatelessWidget {
  const MemoryFace(
    this.x, {
    super.key,
    this.tone = ToneName.child,
    this.size = 56,
  });
  final Keep x;
  final ToneName tone;
  final double size;
  @override
  Widget build(BuildContext context) {
    final t = context.c.tone(tone);
    return x.image != null
        ? Image.memory(
            photoOf(x),
            fit: BoxFit.cover,
            gaplessPlayback: true,
            semanticLabel: 'Photo: ${x.text}',
          )
        : ColoredBox(
            color: t.bold,
            child: Center(
              child: Doodle(
                _drawn[x.text.length % _drawn.length],
                size: size,
                color: t.deep,
              ),
            ),
          );
  }
}

/// The book on the overview: the newest page large, a few more beside it, and
/// one button to add today.
class MemoryCard extends StatelessWidget {
  const MemoryCard(this.m, {super.key});
  final Member m;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final tone = toneOf(m, s.now);
    final list = memoriesOf(s, m);
    final photos = list.where((x) => x.image != null).length;
    void open() => context.push('/f/memories/${m.id}');
    Widget frame(Widget w) =>
        ClipRRect(borderRadius: BorderRadius.circular(R.md), child: w);
    final head = Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  tr('Memory book'),
                  style: T.title.copyWith(color: c.ink),
                ),
              ),
              Text(
                list.isEmpty
                    ? (m.isChild
                          ? 'First smile, first word, first step'
                          : 'Your bump, a scan picture, a letter')
                    : [
                        count(list.length, 'memory', 'memories'),
                        if (photos > 0) count(photos, 'photo'),
                      ].join(', '),
                style: T.small.copyWith(color: c.soft),
              ),
            ],
          ),
        ),
        gap(12),
        Doodle(
          m.isChild ? Dood.feet : Dood.heart,
          size: 44,
          turn: .1,
          color: c.tone(tone).mark,
        ),
      ],
    );
    final look = list.isEmpty
        ? const SizedBox.shrink()
        : SizedBox(
            height: 132,
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: frame(
                    Stack(
                      fit: StackFit.expand,
                      children: [
                        // A drawing stays clear of the words under it.
                        if (list.first.image == null)
                          ColoredBox(
                            color: c.tone(tone).bold,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 52),
                              child: MemoryFace(
                                list.first,
                                tone: tone,
                                size: 60,
                              ),
                            ),
                          )
                        else
                          MemoryFace(list.first, tone: tone),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(
                            color: c.surface.withValues(alpha: .92),
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  list.first.text,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: T.strong.copyWith(color: c.ink),
                                ),
                                Text(
                                  whenOf(m, list.first),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: T.small.copyWith(color: c.soft),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (list.length > 1) ...[
                  gap(8),
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, x) in list.skip(1).take(2).indexed) ...[
                          if (i > 0) gap(8),
                          Expanded(
                            child: Semantics(
                              label: x.text,
                              child: frame(MemoryFace(x, tone: tone)),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
    final add = Btn(
      m.isChild ? 'Add a memory' : 'Write to baby',
      () => addMoment(
        context,
        m,
        kind: m.isChild ? KeepKind.moment : KeepKind.letter,
      ),
      icon: Ph.plus,
      small: true,
      second: true,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Tile(
        onTap: open,
        pad: 16,
        child: context.isWide
            ? Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [head, gap(16), add],
                    ),
                  ),
                  if (list.isNotEmpty) ...[
                    gap(24),
                    Expanded(flex: 3, child: look),
                  ],
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  head,
                  gap(16),
                  if (list.isNotEmpty) ...[look, gap(16)],
                  add,
                ],
              ),
      ),
    );
  }
}

const _years = [
  'first', 'second', 'third', 'fourth', 'fifth', 'sixth', //
  'seventh', 'eighth', 'ninth', 'tenth',
];

/// The part of the story a memory belongs to.
String chapterOf(Member m, Keep x) {
  if (!m.isChild || m.dob == null) return 'Before you were born';
  if (x.at.isBefore(m.dob!)) return 'Before the birth';
  final b = m.dob!, at = x.at;
  var n = at.year - b.year;
  if (at.month < b.month || (at.month == b.month && at.day < b.day)) n--;
  return n < _years.length ? 'The ${_years[n]} year' : 'At $n years';
}

class MemoryPage extends StatelessWidget {
  const MemoryPage(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, m = s.family.member(id);
    if (m == null) return const Missing(home: '/f/today');
    final tone = toneOf(m, s.now);
    final kind = m.isChild ? KeepKind.moment : KeepKind.letter;
    final list = memoriesOf(s, m);
    // The same day in an earlier year, or a month ago for a small baby.
    final again = list
        .where(
          (x) =>
              x.at.day == s.now.day &&
              daysBetween(x.at, s.now) > 27 &&
              (x.at.month == s.now.month || daysBetween(x.at, s.now) < 32),
        )
        .firstOrNull;
    final chapters = <String, List<Keep>>{};
    for (final x in list) {
      (chapters[chapterOf(m, x)] ??= []).add(x);
    }
    return Screen(
      home: '/f/today',
      width: deskWidth,
      tone: tone,
      art: Doodle(m.isChild ? Dood.feet : Dood.heart, size: 72, turn: .08),
      title: 'Memory book',
      lead: m.isChild
          ? '${m.name}’s story, in your words and photos.'
          : 'A line or a photo each week, for your baby to read one day.',
      bottom: Btn(
        m.isChild ? 'Add a memory' : 'Write to your baby',
        () => addMoment(context, m, kind: kind),
        icon: Ph.plus,
      ),
      children: [
        Cols(flex: 5, [
          if (list.isNotEmpty) Side(_BookCard(m, list)),
          Side(_Firsts(m, list)),
          if (again != null) ...[
            const _Head('On this day'),
            _Entry(m, again, tone),
          ],
          if (list.isEmpty)
            Blank(
              'The first page is empty',
              m.isChild
                  ? 'A smile, a tooth, a word. One line is enough.'
                  : 'Your bump, a scan picture, or just how today felt.',
              doodle: m.isChild ? Dood.feet : Dood.heart,
            ),
          for (final e in chapters.entries) ...[
            _Head(e.key),
            for (final x in e.value) _Entry(m, x, tone),
          ],
          Side(
            Pad(
              top: 8,
              bottom: 8,
              child: Row(
                children: [
                  Icon(Ph.lock, size: 18, color: c.soft),
                  gap(8),
                  Expanded(
                    child: Text(
                      'Only your family can see this. Doctors never do.',
                      style: T.small.copyWith(color: c.soft),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ]),
      ],
    );
  }
}

class _Head extends StatelessWidget {
  const _Head(this.text, {this.after = ''});
  final String text, after;
  @override
  Widget build(BuildContext context) => Pad(
    top: 16,
    bottom: 8,
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(text, style: T.head.copyWith(color: context.c.ink)),
          ),
        ),
        if (after != '')
          Text(after, style: T.small.copyWith(color: context.c.soft)),
      ],
    ),
  );
}

/// The printed book as it looks now, and the way to it.
class _BookCard extends StatelessWidget {
  const _BookCard(this.m, this.list);
  final Member m;
  final List<Keep> list;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final sheets = bookPages(s, m, planOf(s, m), list);
    final photos = list.where((x) => x.image != null).length;
    void open() => context.push('/f/memorybook/${m.id}');
    return Tile(
      onTap: open,
      pad: 16,
      child: Row(
        children: [
          SizedBox(width: 104, child: MiniPage(sheets.first, 'The cover')),
          gap(16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m.isChild ? '${m.name}’s book' : 'Your baby’s book',
                  style: T.title.copyWith(color: c.ink),
                ),
                gap(4),
                Text(
                  [
                    count(list.length, 'memory', 'memories'),
                    if (photos > 0) count(photos, 'photo'),
                    '${count(sheets.length, 'page')} to print',
                  ].join(', '),
                  style: T.small.copyWith(color: c.soft),
                ),
                gap(12),
                Btn('Design and print', open, small: true, second: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// What may be worth keeping next. What is kept is in the story.
class _Firsts extends StatelessWidget {
  const _Firsts(this.m, this.list);
  final Member m;
  final List<Keep> list;
  @override
  Widget build(BuildContext context) {
    final wide = context.isWide;
    final kind = m.isChild ? KeepKind.moment : KeepKind.letter;
    final ideas = m.isChild ? firstsList : letterIdeas;
    // “First word: amma” is a first word too.
    final all = [
      for (final f in ideas)
        if (!list.any((x) => x.text.startsWith(f))) f,
    ];
    if (all.isEmpty) return const SizedBox.shrink();
    Widget one(String f) =>
        _First(f, () => addMoment(context, m, text: f, kind: kind));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Head(
          m.isChild ? 'Firsts to keep' : 'Ideas to write about',
          after: '${ideas.length - all.length} of ${ideas.length} kept',
        ),
        if (wide)
          Pad(
            child: LayoutBuilder(
              builder: (_, box) {
                final n = (box.maxWidth / 112).floor().clamp(2, 5);
                final w = (box.maxWidth - 8 * (n - 1)) / n;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final f in all) SizedBox(width: w, child: one(f)),
                  ],
                );
              },
            ),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, f) in all.indexed) ...[
                    if (i > 0) gap(8),
                    SizedBox(width: 112, child: one(f)),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _First extends StatelessWidget {
  const _First(this.name, this.tap);
  final String name;
  final VoidCallback tap;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      child: Tile(
        margin: EdgeInsets.zero,
        pad: 8,
        onTap: tap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 56,
              decoration: BoxDecoration(color: c.band, borderRadius: R.all),
              child: Icon(Ph.plus, color: c.tone(Wearing.of(context)).deep),
            ),
            gap(8),
            Text(
              name,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: T.small.copyWith(
                color: c.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry(this.m, this.x, this.tone);
  final Member m;
  final Keep x;
  final ToneName tone;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final letter = x.kind == KeepKind.letter && x.text.length > 60;
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          x.text,
          maxLines: letter ? 5 : null,
          overflow: letter ? TextOverflow.ellipsis : null,
          style: (letter ? T.body : T.head).copyWith(color: c.ink),
        ),
        gap(4),
        Text(
          '${When.full(x.at)}. ${whenOf(m, x)}',
          style: T.small.copyWith(color: c.soft),
        ),
      ],
    );
    return Tile(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      pad: 0,
      onTap: () => editMemory(context, m, x),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (x.image != null)
            SizedBox(
              height: context.isWide ? 280 : 208,
              child: MemoryFace(x, tone: tone),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: x.image != null
                ? words
                : Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(R.md),
                        child: SizedBox(
                          width: 56,
                          height: 56,
                          child: MemoryFace(x, tone: tone, size: 34),
                        ),
                      ),
                      gap(12),
                      Expanded(child: words),
                      gap(8),
                      Tooltip(
                        message: 'Add a photo',
                        child: Icon(
                          Ph.camera,
                          size: 22,
                          color: c.tone(tone).deep,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
