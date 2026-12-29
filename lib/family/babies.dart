import 'package:flutter/material.dart';

import '../app/portrait.dart';
import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/models.dart';

/// What twins, triplets and more are called.
String together(int n) => switch (n) {
  2 => 'twins',
  3 => 'triplets',
  4 => 'four babies',
  _ => 'one baby',
};

extension Capital on String {
  String get capital => isEmpty ? this : this[0].toUpperCase() + substring(1);
}

/// One child being written down, before it becomes a profile.
class BabyDraft {
  final name = TextEditingController(), weight = TextEditingController();
  Sex sex = Sex.unset;
  String photo = '';

  /// Own day of birth, when it is not the first baby’s, and the minute.
  DateTime? on;
  int? at;

  /// Null when nothing was written, NaN when it cannot be a birth weight.
  double? get kg {
    final t = weight.text.trim().replaceAll(',', '.');
    if (t.isEmpty) return null;
    final w = double.tryParse(t);
    return w == null || !(w >= .4 && w <= 7) ? double.nan : w;
  }

  void dispose() {
    name.dispose();
    weight.dispose();
  }
}

/// The drafts of children born together: always at least one.
class Babies {
  final list = [BabyDraft()];
  int get count => list.length;
  set count(int n) {
    while (list.length < n) {
      list.add(BabyDraft());
    }
    while (list.length > n) {
      list.removeLast().dispose();
    }
  }

  /// The day of the first baby, which the others follow until changed.
  DateTime? get date => list.first.on;
  set date(DateTime? d) {
    list.first.on = d;
    for (final b in list.skip(1)) {
      b.on = null;
    }
  }

  DateTime? dayOf(int i) => list[i].on ?? date;
  DateTime? get latest {
    if (date == null) return null;
    return [
      for (var i = 0; i < count; i++) dayOf(i)!,
    ].reduce((a, b) => b.isAfter(a) ? b : a);
  }

  /// True when this baby’s time is earlier than the one before on the same
  /// day: most often the clock had passed midnight in between.
  bool pastMidnight(int i) {
    if (i == 0 || date == null) return false;
    final a = list[i - 1].at, b = list[i].at;
    return a != null &&
        b != null &&
        b < a &&
        daysBetween(dayOf(i - 1)!, dayOf(i)!) == 0;
  }

  /// These drafts as children of one birth.
  List<Member> asChildren(
    String Function() newId, {
    int? early,
    int earlyDays = 0,
  }) {
    final birth = count > 1 ? newId() : null;
    return [
      for (final (i, b) in list.indexed)
        () {
          final e = earlyBy(early, earlyDays, daysBetween(date!, dayOf(i)!));
          return Member(
            id: newId(),
            name: b.name.text.trim(),
            role: MemberRole.child,
            dob: dayOf(i),
            bornAt: b.at,
            birthId: birth,
            sex: b.sex,
            photo: b.photo,
            pretermWeeks: e?.$1,
            pretermDays: e?.$2 ?? 0,
          );
        }(),
    ];
  }

  bool get named => list.every((b) => b.name.text.trim().isNotEmpty);
  bool get weighed => list.every((b) => !(b.kg?.isNaN ?? false));
  void dispose() {
    for (final b in list) {
      b.dispose();
    }
  }
}

/// One, twins, triplets or four.
class HowMany extends StatelessWidget {
  const HowMany(this.n, this.onPick, {super.key, this.label, this.help});
  final int n;
  final ValueChanged<int> onPick;
  final String? label, help;
  @override
  Widget build(BuildContext context) => Labelled(
    label ?? 'How many babies?',
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (k, w) in [
          (1, 'One'),
          (2, 'Twins'),
          (3, 'Triplets'),
          (4, 'Four'),
        ])
          Pick(w, n == k, () => onPick(k)),
      ],
    ),
    help: help,
  );
}

/// The time of birth. Never asked for, only offered.
class BirthTime extends StatelessWidget {
  const BirthTime(this.at, this.onPick, {super.key});
  final int? at;
  final ValueChanged<int?> onPick;
  @override
  Widget build(BuildContext context) => Labelled(
    'Time of birth, if you know',
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        Pick(
          at == null ? 'Add the time' : When.minutes(at!),
          at != null,
          () async {
            final x = await showTimePicker(
              context: context,
              initialTime: at == null
                  ? const TimeOfDay(hour: 9, minute: 0)
                  : TimeOfDay(hour: at! ~/ 60, minute: at! % 60),
            );
            if (x != null) onPick(x.hour * 60 + x.minute);
          },
          icon: Ph.clock,
        ),
        if (at != null) Pick('Clear', false, () => onPick(null)),
      ],
    ),
  );
}

/// Name, girl or boy, and sometimes the birth weight, for each child. Twins
/// and more each get their own day and time of birth.
class BabiesFields extends StatelessWidget {
  const BabiesFields(
    this.babies,
    this.onChange, {
    super.key,
    this.weights = false,
    this.optional = false,
    this.checked = false,
    required this.first,
    required this.last,
  });
  final DateTime first, last;
  final Babies babies;
  final VoidCallback onChange;
  final bool weights, optional, checked;
  static const _th = ['First', 'Second', 'Third', 'Fourth'];
  @override
  Widget build(BuildContext context) {
    final many = babies.count > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, b) in babies.list.indexed) ...[
          if (many)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 8, bottom: 8),
              child: Text(
                '${_th[i]} baby',
                style: T.head.copyWith(color: context.c.child.deep),
              ),
            ),
          Labelled(
            many ? 'Name' : 'Child’s name',
            Input(
              b.name,
              label: many ? 'Name of the ${_th[i].toLowerCase()} baby' : 'Name',
              hint: optional ? 'Leave empty if you have not decided' : null,
              onChanged: (_) => onChange(),
            ),
          ),
          PhotoField(b.photo, (x) {
            b.photo = x;
            onChange();
          }, tone: ToneName.child),
          if (many) ...[
            Labelled(
              'Date of birth',
              DateField(
                babies.dayOf(i),
                (d) {
                  // The others follow the first baby until they are changed.
                  b.on = d;
                  onChange();
                },
                key: ValueKey('born.$i'),
                first: first,
                last: last,
                show: When.full,
              ),
              help: i == 1
                  ? 'The same as the first baby. Change it if midnight came in between.'
                  : null,
            ),
            BirthTime(b.at, (x) {
              b.at = x;
              onChange();
            }),
            if (babies.pastMidnight(i))
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Panel(
                  tone: ToneName.child,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${When.minutes(b.at!)} is before the ${_th[i - 1].toLowerCase()} baby’s ${When.minutes(babies.list[i - 1].at!)}. Was it after midnight?',
                        style: T.small.copyWith(color: context.c.ink),
                      ),
                      if (daysBetween(babies.dayOf(i)!, last) > 0) ...[
                        gap(8),
                        Btn(
                          'Yes, born on ${When.date(addDays(babies.dayOf(i)!, 1))}',
                          () {
                            b.on = addDays(babies.dayOf(i)!, 1);
                            onChange();
                          },
                          small: true,
                          wide: false,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
          Labelled(
            'Girl or boy',
            Wrap(
              spacing: 8,
              children: [
                for (final (x, w) in [(Sex.girl, 'Girl'), (Sex.boy, 'Boy')])
                  Pick(w, b.sex == x, () {
                    b.sex = x;
                    onChange();
                  }),
              ],
            ),
            help: i == 0
                ? 'Growth charts are different for girls and boys.'
                : null,
          ),
          if (weights)
            Labelled(
              'Birth weight',
              Input(
                b.weight,
                label: 'Birth weight',
                suffix: 'kg',
                error: checked && (b.kg?.isNaN ?? false)
                    ? 'Enter the weight in kilograms, like 3.1'
                    : null,
                type: const TextInputType.numberWithOptions(decimal: true),
              ),
            ),
        ],
      ],
    );
  }
}

/// Whether a child was born early, and at how many weeks.
class EarlyField extends StatelessWidget {
  const EarlyField(this.weeks, this.days, this.onPick, {super.key});
  final int? weeks;
  final int days;
  final void Function(int? weeks, int days) onPick;
  @override
  Widget build(BuildContext context) => Labelled(
    'Born early?',
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Pick('On time', weeks == null, () => onPick(null, 0)),
            Pick(
              'Before 37 weeks',
              weeks != null,
              () => onPick(weeks ?? 34, days),
            ),
          ],
        ),
        if (weeks != null) ...[
          gap(8),
          Text(
            'Weeks at birth',
            style: T.small.copyWith(color: context.c.soft),
          ),
          gap(8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var w = 22; w < 37; w++)
                Pick('$w', weeks == w, () => onPick(w, days)),
            ],
          ),
          gap(8),
          Text(
            'And days, if you know',
            style: T.small.copyWith(color: context.c.soft),
          ),
          gap(8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var d = 0; d < 7; d++)
                Pick('$d', days == d, () => onPick(weeks, d)),
            ],
          ),
        ],
      ],
    ),
    help: weeks == null
        ? null
        : 'Growth and milestones are then read by the due date until 2 years. Vaccines stay on the real age.',
  );
}
