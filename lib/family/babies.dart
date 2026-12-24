import 'package:flutter/material.dart';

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

/// Name, girl or boy, and sometimes the birth weight, for each child.
class BabiesFields extends StatelessWidget {
  const BabiesFields(
    this.babies,
    this.onChange, {
    super.key,
    this.weights = false,
    this.optional = false,
    this.checked = false,
  });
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
          gap(10),
          Text(
            'Weeks at birth',
            style: T.small.copyWith(color: context.c.soft),
          ),
          gap(6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var w = 22; w < 37; w++)
                Pick('$w', weeks == w, () => onPick(w, days)),
            ],
          ),
          gap(10),
          Text(
            'And days, if you know',
            style: T.small.copyWith(color: context.c.soft),
          ),
          gap(6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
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
