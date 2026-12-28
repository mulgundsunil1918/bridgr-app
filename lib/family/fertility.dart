import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/fertility.dart';
import '../domain/lessons.dart';
import '../domain/models.dart';
import '../domain/myths.dart';
import 'keeps.dart';
import 'learn.dart';
import 'shared.dart';

const _tone = ToneName.cycle;

/// Everything for a couple whose baby is taking time. What is ticked here
/// stays on this device: no doctor and nobody at Bridgr sees it.
class FertilityPage extends StatelessWidget {
  const FertilityPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final m = s.member.isChild ? s.family.mother : s.member;
    if (m == null) return const Missing(home: '/f/tools');
    String key(FertilityTest t) => 'fert.${m.id}.${t.id}';
    bool has(FertilityTest t) => s.picks[key(t)] != null;
    final all = [...testsForHim, ...testsForHer];
    final done = all.where(has).length;
    Widget test(FertilityTest t) => TickRow(
      t.name,
      has(t),
      () => s.pickFor(key(t), has(t) ? null : '1'),
      sub: '${t.why}. ${t.when}.',
      trail: IconAct(
        Ph.info,
        'About: ${t.name}',
        () => context.push('/f/lesson/${t.lesson}'),
      ),
    );
    final odd = myths.where((x) => x.stage == 'fertility').toList();
    final groups_ = groups['fertility']!;
    Widget lessonsOf(List<String> ids) =>
        Rows([for (final l in ids) LessonRow(lesson(l)!)], indent: 92);
    return Screen(
      home: '/f/tools',
      tone: _tone,
      doodles: const [Dood.flower],
      title: 'Infertility',
      lead:
          'When a baby is taking time. It is common, it is nobody’s fault, and there is a lot that can be done.',
      children: [
        Cols([
          TimeToGo(m, key: ValueKey(m.id)),
          Section(
            'Tests, for both of you',
            children: [
              Pad(
                bottom: 8,
                child: Text(
                  done == 0
                      ? 'Tick what is done. Only this phone remembers it.'
                      : '$done of ${all.length} done. Only this phone remembers it.',
                  style: T.small.copyWith(color: context.c.soft),
                ),
              ),
              Tile(
                pad: 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _Head('For him, first'),
                    for (final t in testsForHim) test(t),
                    const Rule(),
                    const _Head('For her'),
                    for (final t in testsForHer) test(t),
                  ],
                ),
              ),
            ],
          ),
          Section(
            'Learn',
            children: [
              for (final (i, g) in groups_.indexed)
                Fold(
                  g.$1,
                  count: g.$2.length,
                  open: i == 0,
                  child: lessonsOf(g.$2),
                ),
            ],
          ),
          Side(
            Section(
              'What do you need?',
              children: [
                Choices([
                  Choice(
                    Ph.stethoscope,
                    'Fertility doctor',
                    () => context.push(
                      linkTo('/f/find', {
                        'need': 'fertility',
                        'about': 'We are trying for a baby.',
                      }),
                    ),
                    sub: 'See one together',
                    tone: _tone,
                  ),
                  Choice(
                    Ph.calendarBlank,
                    'Best days to try',
                    () => context.push('/f/period'),
                    sub: 'From your periods',
                    tone: _tone,
                  ),
                  Choice(
                    Ph.testTube,
                    'Read a semen report',
                    () => context.push('/f/semen'),
                    sub: 'In plain words',
                    tone: _tone,
                  ),
                  Choice(
                    Ph.chatText,
                    'Someone to talk to',
                    () =>
                        context.push(linkTo('/f/find', {'need': 'counsellor'})),
                    sub: 'Alone or together',
                    tone: _tone,
                  ),
                ]),
              ],
            ),
          ),
          Side(
            Section(
              'Get help now',
              children: [
                Pad(
                  child: Note(
                    '${lesson('fert-warning')!.when} Say that you are having fertility treatment.',
                    tone: ToneName.alert,
                    icon: Ph.warning,
                  ),
                ),
              ],
            ),
          ),
          Side(
            Section(
              'Myth or fact?',
              children: [
                for (final x in odd.take(3)) MythCard(x, key: ValueKey(x.id)),
                Fold(
                  'More myths and facts',
                  count: odd.length - 3,
                  child: Column(
                    children: [
                      for (final x in odd.skip(3))
                        MythCard(x, key: ValueKey(x.id)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Side(
            Section(
              'At the clinic',
              children: [
                Fold(
                  'Questions to ask',
                  count: clinicQuestions.length,
                  child: _Questions(m),
                ),
              ],
            ),
          ),
        ]),
      ],
    );
  }
}

class _Head extends StatelessWidget {
  const _Head(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 2),
    child: Text(text, style: T.strong.copyWith(color: context.c.ink)),
  );
}

/// Three short questions, and a plain answer: go now, soon, or keep trying.
class TimeToGo extends StatefulWidget {
  const TimeToGo(this.m, {super.key});
  final Member m;
  @override
  State<TimeToGo> createState() => _TimeToGoState();
}

class _TimeToGoState extends State<TimeToGo> {
  static const _ages = [('Under 35', 30), ('35 to 39', 36), ('40 or over', 42)];
  static const _months = [
    ('Under 6 months', 3),
    ('6 to 12 months', 8),
    ('A year or more', 12),
  ];
  int? age, months;
  bool? reason;

  @override
  void initState() {
    super.initState();
    final dob = widget.m.dob;
    if (dob == null) return;
    final y = daysBetween(dob, context.act.now) ~/ 365.25;
    age = y >= 40
        ? 42
        : y >= 35
        ? 36
        : 30;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    Widget ask(String q, List<Widget> picks) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(q, style: T.label.copyWith(color: c.ink)),
          gap(8),
          Wrap(spacing: 8, runSpacing: 8, children: picks),
        ],
      ),
    );
    final ready =
        reason == true || age == 42 || (age != null && months != null);
    final turn = ready
        ? fertilityTurn(months: months ?? 0, age: age, reason: reason ?? false)
        : null;
    final (title, body) = switch (turn) {
      FertilityTurn.now => (
        'It is time to see a doctor',
        reason == true
            ? 'With one of these, there is no need to wait a year. Go together.'
            : 'Go together, and ask for both of you to be tested.',
      ),
      FertilityTurn.soon => (
        'Nearly time. Book a visit',
        'You are close to when tests are advised. Until then, sex every 2 or 3 days is enough.',
      ),
      FertilityTurn.wait => (
        'Keep trying for now',
        age == 36
            ? 'See a doctor after 6 months of trying. Go sooner if you are worried.'
            : 'More than 8 in 10 couples conceive within a year. See a doctor after 12 months, or sooner if you are worried.',
      ),
      null => ('', ''),
    };
    return Section(
      'Is it time to see a doctor?',
      top: 14,
      children: [
        Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ask('Her age', [
                for (final (t, v) in _ages)
                  Pick(t, age == v, () => setState(() => age = v)),
              ]),
              ask('How long have you been trying?', [
                for (final (t, v) in _months)
                  Pick(t, months == v, () => setState(() => months = v)),
              ]),
              ask('Is any of these true, for either of you?', [
                Pick(
                  'None',
                  reason == false,
                  () => setState(() => reason = false),
                ),
                Pick(
                  'Yes, at least one',
                  reason == true,
                  () => setState(() => reason = true),
                ),
              ]),
              for (final x in fertilityReasons)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('•  ', style: T.small.copyWith(color: c.soft)),
                      Expanded(
                        child: Text(x, style: T.small.copyWith(color: c.soft)),
                      ),
                    ],
                  ),
                ),
              if (turn != null) ...[
                gap(8),
                Semantics(
                  liveRegion: true,
                  child: Panel(
                    tone: _tone,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(title, style: T.strong.copyWith(color: c.ink)),
                        gap(4),
                        Text(body, style: T.small.copyWith(color: c.ink)),
                        gap(8),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: turn == FertilityTurn.wait
                              ? Btn(
                                  'See the best days',
                                  () => context.push('/f/period'),
                                  small: true,
                                  wide: false,
                                )
                              : Btn(
                                  'Find a fertility doctor',
                                  () => context.push(
                                    linkTo('/f/find', {
                                      'need': 'fertility',
                                      'about': 'We are trying for a baby.',
                                    }),
                                  ),
                                  small: true,
                                  wide: false,
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Questions extends StatelessWidget {
  const _Questions(this.m);
  final Member m;
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final kept = {for (final x in keepsOf(s, KeepKind.ask, m.id)) x.text};
    final left = clinicQuestions.where((q) => !kept.contains(q)).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Rows([
          for (final q in clinicQuestions)
            Item(
              title: q,
              trail: kept.contains(q)
                  ? Icon(Ph.check, size: 20, color: context.c.soft)
                  : null,
            ),
        ]),
        Pad(
          top: 8,
          bottom: 12,
          child: left.isEmpty
              ? Btn(
                  'See my questions',
                  () => context.push('/f/ask'),
                  second: true,
                )
              : Btn(
                  'Add to my questions',
                  () => s.change(() {
                    for (final q in left) {
                      s.keeps.add(newKeep(s, KeepKind.ask, q, of: m.id));
                    }
                  }),
                  second: true,
                  icon: Ph.plus,
                ),
        ),
      ],
    );
  }
}

/// A semen report in plain words. Nothing typed here is saved.
class SemenPage extends StatefulWidget {
  const SemenPage({super.key});
  @override
  State<SemenPage> createState() => _SemenPageState();
}

class _SemenPageState extends State<SemenPage> {
  final ctrls = {
    for (final (id, _, _, _, _) in semenLimits) id: TextEditingController(),
  };
  bool none = false;

  @override
  void dispose() {
    for (final x in ctrls.values) {
      x.dispose();
    }
    super.dispose();
  }

  double? _of(String id) =>
      double.tryParse(ctrls[id]!.text.trim().replaceAll(',', '.'));

  String? _wrong(String id, double top) {
    final t = ctrls[id]!.text.trim();
    if (t.isEmpty) return null;
    final v = _of(id);
    if (v == null) return 'Numbers only';
    return v < 0 || v > top ? 'Please check this number' : null;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final values = <String, double>{
      for (final (id, _, _, _, top) in semenLimits)
        if (_wrong(id, top) == null) id: ?_of(id),
    };
    final low = semenLow(values);
    final volume = values['volume'], count = values['count'];
    final total = volume != null && count != null ? volume * count : null;
    final zero = none || count == 0;
    final (title, body) = zero
        ? (
            'No sperm were seen',
            'See a fertility doctor or a urologist soon. The test is repeated first. Sometimes there is only a block, and sperm can still be found.',
          )
        : low.isEmpty && (total == null || total >= 39)
        ? (
            'Nothing here is below the usual',
            'These numbers do not need repeating. If a baby is still taking time, look at the rest of the tests.',
          )
        : (
            low.isEmpty
                ? 'The total count is below the usual'
                : 'Below the usual: ${low.join(', ').toLowerCase()}',
            'One low report is not final. Men with low numbers do become fathers. Repeat it after at least 11 weeks, and show both reports to a doctor.',
          );
    return Screen(
      home: '/f/fertility',
      width: 640,
      tone: _tone,
      title: 'Read a semen report',
      lead: 'Copy the numbers from the report. Nothing here is saved.',
      children: [
        gap(8),
        Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (id, name, unit, limit, top) in semenLimits)
                Labelled(
                  name,
                  Input(
                    ctrls[id]!,
                    key: ValueKey('semen.$id'),
                    type: const TextInputType.numberWithOptions(decimal: true),
                    suffix: unit,
                    label: name,
                    error: _wrong(id, top),
                    max: 6,
                    onChanged: (_) => setState(() {}),
                  ),
                  help:
                      'Usual: ${limit == limit.roundToDouble() ? limit.round() : limit} $unit or more',
                ),
              Pick(
                'The report says no sperm seen',
                none,
                () => setState(() => none = !none),
              ),
            ],
          ),
        ),
        if (zero || values.isNotEmpty) ...[
          gap(12),
          Semantics(
            liveRegion: true,
            child: Pad(
              child: Panel(
                tone: _tone,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(title, style: T.strong.copyWith(color: c.ink)),
                    gap(4),
                    Text(body, style: T.small.copyWith(color: c.ink)),
                    if (total != null && !zero) ...[
                      gap(8),
                      Text(
                        'Total: about ${total.round()} million. Usual: 39 million or more.',
                        style: T.small.copyWith(color: c.soft),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
        gap(12),
        const Pad(
          child: Note(
            'The usual values come from men who became fathers within a year (WHO, 2021). They cannot say for certain who can or cannot have a baby.',
            tone: _tone,
            icon: Ph.info,
          ),
        ),
        gap(12),
        Rows([
          LessonRow(lesson('fert-semen')!),
          LessonRow(lesson('fert-him')!),
        ], indent: 92),
        Pad(
          top: 16,
          child: Btn(
            'Find a fertility doctor',
            () => context.push(linkTo('/f/find', {'need': 'fertility'})),
          ),
        ),
      ],
    );
  }
}
