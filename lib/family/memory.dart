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
        ClipRRect(borderRadius: BorderRadius.circular(16), child: w);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Tile(
        onTap: open,
        pad: 16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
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
            ),
            gap(16),
            if (list.isEmpty)
              frame(
                Container(
                  height: 92,
                  color: c.tone(tone).bold,
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final d in _drawn.take(4))
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Doodle(d, size: 46, color: c.tone(tone).deep),
                        ),
                    ],
                  ),
                ),
              )
            else
              SizedBox(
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
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  8,
                                  12,
                                  8,
                                ),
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
                            for (final (i, x)
                                in list.skip(1).take(2).indexed) ...[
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
              ),
            gap(16),
            Btn(
              m.isChild ? 'Add a memory' : 'Write to baby',
              () => addMoment(
                context,
                m,
                kind: m.isChild ? KeepKind.moment : KeepKind.letter,
              ),
              icon: Ph.plus,
              small: true,
              second: true,
            ),
          ],
        ),
      ),
    );
  }
}

enum _View { story, firsts, photos }

class MemoryPage extends StatefulWidget {
  const MemoryPage(this.id, {super.key});
  final String id;
  @override
  State<MemoryPage> createState() => _MemoryPageState();
}

class _MemoryPageState extends State<MemoryPage> {
  _View view = _View.story;

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, m = s.family.member(widget.id);
    if (m == null) return const Missing(home: '/f/today');
    final tone = toneOf(m, s.now);
    final kind = m.isChild ? KeepKind.moment : KeepKind.letter;
    final list = memoriesOf(s, m);
    final photos = list.where((x) => x.image != null).toList();
    final ideas = m.isChild ? firstsList : letterIdeas;
    // “First word: amma” is a first word too.
    final had = {
      for (final f in ideas)
        f: ?list.where((x) => x.text.startsWith(f)).lastOrNull,
    };
    // The same day in an earlier year, or a month ago for a small baby.
    final again = list
        .where(
          (x) =>
              x.at.day == s.now.day &&
              daysBetween(x.at, s.now) > 27 &&
              (x.at.month == s.now.month || daysBetween(x.at, s.now) < 32),
        )
        .firstOrNull;
    return Screen(
      home: '/f/today',
      tone: tone,
      art: Doodle(m.isChild ? Dood.feet : Dood.heart, size: 72, turn: .08),
      title: 'Memory book',
      lead: m.isChild
          ? '${m.name}’s story, in your words and photos.'
          : 'A line or a photo each week, for your baby to read one day.',
      actions: [
        if (list.isNotEmpty)
          IconAct(
            Ph.filePdf,
            'Make a book to print',
            () => context.push('/f/memorybook/${m.id}'),
            round: true,
          ),
      ],
      bottom: Btn(
        m.isChild ? 'Add a memory' : 'Write to your baby',
        () => addMoment(context, m, kind: kind),
        icon: Ph.plus,
      ),
      children: [
        Figures([
          Figure('${list.length}', list.length == 1 ? 'memory' : 'memories'),
          Figure('${photos.length}', photos.length == 1 ? 'photo' : 'photos'),
          Figure(
            '${ideas.where(had.containsKey).length} of ${ideas.length}',
            m.isChild ? 'firsts kept' : 'ideas used',
          ),
        ]),
        gap(12),
        PickRow([
          Pick(
            'Story',
            view == _View.story,
            () => setState(() => view = _View.story),
          ),
          Pick(
            m.isChild ? 'Firsts' : 'Ideas',
            view == _View.firsts,
            () => setState(() => view = _View.firsts),
          ),
          Pick(
            'Photos',
            view == _View.photos,
            () => setState(() => view = _View.photos),
          ),
        ]),
        gap(12),
        if (view == _View.story) ...[
          if (again != null) ...[
            Panel(
              tone: tone,
              onTap: () => editMemory(context, m, again),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: MemoryFace(again, tone: tone, size: 36),
                    ),
                  ),
                  gap(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'On this day, ${When.full(again.at)}',
                          style: T.small.copyWith(color: c.ink),
                        ),
                        Text(
                          again.text,
                          style: T.strong.copyWith(color: c.ink),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            gap(12),
          ],
          if (list.isEmpty)
            Blank(
              'The first page is empty',
              m.isChild
                  ? 'A smile, a tooth, a word. One line is enough.'
                  : 'Your bump, a scan picture, or just how today felt.',
              doodle: m.isChild ? Dood.feet : Dood.heart,
            ),
          for (final (i, x) in list.indexed) ...[
            if (i == 0 || list[i - 1].at.year != x.at.year)
              Pad(
                top: i == 0 ? 0 : 10,
                bottom: 6,
                child: Text(
                  '${x.at.year}',
                  style: T.head.copyWith(color: c.ink),
                ),
              ),
            _Entry(m, x, tone),
          ],
        ] else if (view == _View.firsts)
          Rows([
            for (final f in ideas)
              Item(
                lead: had[f] == null
                    ? Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: c.line, width: 2),
                        ),
                        child: Icon(Ph.plus, color: c.faint),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: MemoryFace(had[f]!, tone: tone, size: 32),
                        ),
                      ),
                title: f,
                sub: had[f] == null ? 'Not yet' : whenOf(m, had[f]!),
                go: true,
                onTap: () => had[f] == null
                    ? addMoment(context, m, text: f, kind: kind)
                    : editMemory(context, m, had[f]!),
              ),
          ], indent: 78)
        else if (photos.isEmpty)
          const Blank(
            'No photos yet',
            'Add one to any memory. It stays with your family.',
            doodle: Dood.star,
          )
        else
          Pad(
            child: LayoutBuilder(
              builder: (_, box) {
                final n = (box.maxWidth / 130).floor().clamp(2, 6);
                final w = (box.maxWidth - 8 * (n - 1)) / n;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final x in photos)
                      Semantics(
                        button: true,
                        label: x.text,
                        excludeSemantics: true,
                        child: InkWell(
                          onTap: () => editMemory(context, m, x),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: SizedBox(
                              width: w,
                              height: w,
                              child: MemoryFace(x, tone: tone),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        gap(16),
        if (list.isNotEmpty)
          Rows([
            Item(
              lead: Glyph(Ph.filePdf, tone: tone),
              title: 'Make a book to print',
              sub: 'Choose the cover, colours and pages',
              go: true,
              onTap: () => context.push('/f/memorybook/${m.id}'),
            ),
          ]),
        Pad(
          top: 12,
          child: Text(
            'Only your family can see this. Doctors never do.',
            style: T.small.copyWith(color: c.faint),
          ),
        ),
      ],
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
    return Tile(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      pad: 0,
      onTap: () => editMemory(context, m, x),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (x.image != null)
            SizedBox(height: 220, child: MemoryFace(x, tone: tone)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (x.image == null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      width: 52,
                      height: 52,
                      child: MemoryFace(x, tone: tone, size: 34),
                    ),
                  ),
                  gap(12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(x.text, style: T.head.copyWith(color: c.ink)),
                      Text(
                        '${When.full(x.at)}. ${whenOf(m, x)}',
                        style: T.small.copyWith(color: c.soft),
                      ),
                    ],
                  ),
                ),
                gap(8),
                Icon(Ph.caretRight, size: 18, color: c.faint),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
