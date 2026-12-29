import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../design/kit.dart';
import '../domain/content.dart';
import '../domain/models.dart';
import '../domain/pregnancy.dart';
import '../family/babies.dart';
import 'colours.dart';
import 'place.dart';
import 'privacy.dart';
import 'portrait.dart';
import 'scope.dart';

/// One question at a time. Progress is drawn as spans.
class _Steps extends StatelessWidget {
  const _Steps({
    required this.step,
    required this.of,
    required this.title,
    this.lead,
    required this.children,
    required this.next,
    required this.onNext,
    required this.onBack,
    this.tone = ToneName.plain,
    this.part,
  });
  final int step, of;

  /// Whose part of the questions this is.
  final String? part;
  final String title, next;
  final String? lead;
  final List<Widget> children;
  final VoidCallback? onNext;
  final VoidCallback onBack;
  final ToneName tone;
  @override
  Widget build(BuildContext context) => Screen(
    width: 680,
    back: false,
    tone: tone,
    doodles: const [Dood.star, Dood.heart, Dood.spark],
    header: Builder(
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, gutter, 8),
          child: Row(
            children: [
              IconAct(Ph.arrowLeft, 'Back', onBack, round: true),
              gap(12),
              SizedBox(
                width: of * 34.0,
                child: Semantics(
                  label: 'Step ${step + 1} of $of',
                  child: Viaduct(
                    current: step + 1,
                    progress: 0,
                    height: 19,
                    tones: List.filled(of, context.c.ink),
                  ),
                ),
              ),
              if (part != null) ...[
                gap(12),
                Expanded(
                  child: Text(
                    part!,
                    style: T.strong.copyWith(color: context.c.ink),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    ),
    title: title,
    lead: lead,
    bottom: Btn(next, onNext),
    children: [
      Pad(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ],
  );
}

class _Choice extends StatelessWidget {
  const _Choice(
    this.title,
    this.sub,
    this.icon,
    this.tone,
    this.on,
    this.onTap,
  );
  final String title, sub;

  /// A [Dood] or an [IconData].
  final Object icon;
  final ToneName tone;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        selected: on,
        button: true,
        child: Material(
          color: on ? c.tone(tone).bold : c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(R.md),
            side: on ? BorderSide(color: c.ink, width: 2.5) : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 62,
                    height: 62,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: on ? c.surface : c.tone(tone).bold,
                      shape: BoxShape.circle,
                    ),
                    child: switch (icon) {
                      final Dood d => Doodle(
                        d,
                        size: 38,
                        color: c.ink.withValues(alpha: .7),
                      ),
                      final Object i => Icon(
                        i as IconData,
                        size: 28,
                        color: c.ink,
                      ),
                    },
                  ),
                  gap(16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: T.strong.copyWith(color: c.ink)),
                        if (sub.isNotEmpty)
                          Text(
                            sub,
                            style: T.small.copyWith(color: on ? c.ink : c.soft),
                          ),
                      ],
                    ),
                  ),
                  if (on) Icon(PhFill.checkCircle, color: c.ink),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The sides of the family: under each other on a phone, beside each other on a
/// desktop.
class _Sides extends StatelessWidget {
  const _Sides(this.list);
  final List<_Side> list;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final k = MediaQuery.textScalerOf(context).scale(16) / 16;
      if (box.maxWidth < 600 * k) {
        return Column(
          children: [
            for (final x in list)
              Padding(padding: const EdgeInsets.only(bottom: 12), child: x),
          ],
        );
      }
      return _Beside(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, x) in list.indexed) ...[
                  if (i > 0) gap(12),
                  Expanded(child: x),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Tells a [_Side] that it stands beside others, so it is tall.
class _Beside extends InheritedWidget {
  const _Beside({required super.child});
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Beside>() != null;
  @override
  bool updateShouldNotify(_Beside old) => false;
}

/// One side of the family, on its own card in its own colour, so a mother’s
/// questions and a child’s never mix. The whole card is one button.
class _Side extends StatelessWidget {
  const _Side(
    this.tone,
    this.side,
    this.title,
    this.sub,
    this.dood,
    this.on,
    this.onTap,
  );
  final ToneName tone;
  final String side, title, sub;
  final Dood dood;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.c, t = c.tone(tone);
    final tall = _Beside.of(context);
    final picture = Container(
      width: 62,
      height: 62,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: on ? c.surface : t.bold,
        shape: BoxShape.circle,
      ),
      child: Doodle(dood, size: 38, color: c.ink.withValues(alpha: .7)),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: T.strong.copyWith(color: c.ink)),
        Text(sub, style: T.small.copyWith(color: on ? c.ink : c.soft)),
      ],
    );
    return Semantics(
      selected: on,
      button: true,
      child: Material(
        color: on ? t.bold : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(R.md),
          side: on ? BorderSide(color: c.ink, width: 2.5) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: t.solid,
                padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
                child: OnColour(
                  tone,
                  child: Builder(
                    builder: (context) => Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 200,
                            children: [
                              Text(
                                side,
                                style: T.strong.copyWith(color: context.c.ink),
                              ),
                              Text(
                                colourName(tone),
                                style: T.small.copyWith(color: context.c.ink),
                              ),
                            ],
                          ),
                        ),
                        gap(8),
                        Icon(
                          on ? PhFill.checkCircle : Ph.circle,
                          size: 22,
                          color: context.c.ink,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: tall
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [picture, gap(12), words],
                      )
                    : Row(
                        children: [
                          picture,
                          gap(16),
                          Expanded(child: words),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _Part { who, mother, child, after, you }

enum _Mum { me, other, skip }

class StartFamily extends StatefulWidget {
  const StartFamily({super.key, this.first});

  /// What was chosen on the start page: `pregnancy`, `women` or `child`.
  final String? first;
  @override
  State<StartFamily> createState() => _StartFamilyState();
}

class _StartFamilyState extends State<StartFamily> {
  /// Of the woman whose profile is being made.
  String photo = '';
  int step = 0;
  late bool pregnant = widget.first == 'pregnancy',
      child = widget.first == 'child',
      cycle = widget.first == 'women';
  bool byPeriod = false, agreed = false;
  DateTime? date, period;
  DateTime? get dob => babies.date;
  int expecting = 1;
  int? early;
  int earlyDays = 0;
  _Mum mum = _Mum.me;
  final babies = Babies();
  final you = TextEditingController(),
      phone = TextEditingController(),
      mumName = TextEditingController();
  String state = '', city = '';

  @override
  void dispose() {
    for (final c in [you, phone, mumName]) {
      c.dispose();
    }
    babies.dispose();
    super.dispose();
  }

  DateTime? get edd =>
      date == null ? null : (byPeriod ? Pregnancy.eddFromLmp(date!) : date);

  /// The mother’s own care goes on for about three months after a birth.
  bool get newborn =>
      child && dob != null && daysBetween(dob!, context.act.now) <= 90;

  /// The pages for everyone wear the colour of what was chosen, and that of the
  /// start page before anything is.
  ToneName get tone => pregnant
      ? ToneName.mother
      : cycle
      ? ToneName.cycle
      : child
      ? ToneName.child
      : ToneName.mother;

  /// The mother’s questions and the child’s are never on one page.
  List<_Part> get parts => [
    _Part.who,
    if (pregnant || cycle) _Part.mother,
    if (child) _Part.child,
    if (newborn && !pregnant && !cycle) _Part.after,
    _Part.you,
  ];

  @override
  Widget build(BuildContext context) {
    final now = context.store.now, today = day(now), c = context.c;
    final all = parts, of = all.length < 3 ? 3 : all.length;
    void back() => step == 0
        ? (context.canPop() ? context.pop() : context.go('/'))
        : setState(() => step--);
    void next() => setState(() => step++);
    return switch (all[step]) {
      _Part.who => _Steps(
        step: 0,
        of: of,
        tone: tone,
        title: 'Who are we looking after?',
        lead: 'Mother, child or both. You can add more people later.',
        next: tr('Continue'),
        onBack: back,
        onNext: pregnant || child || cycle ? next : null,
        children: [
          _Sides([
            _Side(
              ToneName.mother,
              'Pregnancy',
              'I’m pregnant',
              'Visits, scans and tests, week by week',
              Dood.balloon,
              pregnant,
              () => setState(() => (pregnant = !pregnant, cycle = false)),
            ),
            _Side(
              ToneName.cycle,
              'Women’s health',
              'Periods and women’s health',
              'Track periods, plan a baby, avoid one, or infertility',
              Dood.flower,
              cycle,
              () => setState(() => (cycle = !cycle, pregnant = false)),
            ),
            _Side(
              ToneName.child,
              'Child',
              'I have a child',
              'Growth, vaccines and milestones, from birth to 18',
              Dood.duck,
              child,
              () => setState(() => child = !child),
            ),
          ]),
          const Fold('What the colours mean', child: ColourGuide()),
        ],
      ),
      _Part.mother => _Steps(
        step: step,
        of: of,
        tone: pregnant ? ToneName.mother : ToneName.cycle,
        part: pregnant ? 'Pregnancy' : 'Women’s health',
        title: pregnant
            ? 'When is your baby due?'
            : 'When was your last period?',
        lead: pregnant
            ? 'Your visits, scans and tests are planned from this date.'
            : 'You can leave this empty and add it later.',
        next: tr('Continue'),
        onBack: back,
        onNext: pregnant && date == null ? null : next,
        children: [
          if (pregnant) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Pick(
                  'I know my due date',
                  !byPeriod,
                  () => setState(() => (byPeriod = false, date = null)),
                ),
                Pick(
                  'Use my last period',
                  byPeriod,
                  () => setState(() => (byPeriod = true, date = null)),
                ),
              ],
            ),
            gap(12),
            Labelled(
              byPeriod ? 'First day of your last period' : 'Due date',
              DateField(
                date,
                (d) => setState(() => date = d),
                key: ValueKey(byPeriod),
                first: byPeriod ? addDays(today, -290) : addDays(today, -14),
                last: byPeriod ? today : addDays(today, 280),
                show: When.full,
              ),
            ),
            if (edd != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Text(
                  'You are ${count(Pregnancy.weeksAt(edd!, now), 'week')} pregnant${byPeriod ? ', due around ${When.full(edd!)}' : ''}.',
                  style: T.strong.copyWith(color: c.ink),
                ),
              ),
            HowMany(expecting, (n) => setState(() => expecting = n)),
          ] else
            Labelled(
              'First day of your last period',
              DateField(
                period,
                (d) => setState(() => period = d),
                first: addDays(today, -120),
                last: today,
                show: When.full,
              ),
              help: 'Only you see this. Providers never do.',
            ),
        ],
      ),
      _Part.child => _Steps(
        step: step,
        of: of,
        tone: ToneName.child,
        part: 'Child',
        title: 'Tell us about your child',
        lead: 'Vaccines, growth and milestones are planned from the birthday.',
        next: tr('Continue'),
        onBack: back,
        onNext: dob != null && babies.named ? next : null,
        children: [
          if (babies.count == 1)
            Labelled(
              'Date of birth',
              DateField(
                dob,
                (d) => setState(() => babies.date = d),
                first: DateTime(now.year - 18, now.month, now.day),
                last: today,
                show: When.full,
              ),
            ),
          HowMany(
            babies.count,
            (n) => setState(() => babies.count = n),
            label: 'Born together?',
            help:
                'Each child gets a profile. Add brothers and sisters of other ages later.',
          ),
          BabiesFields(
            babies,
            () => setState(() {}),
            first: DateTime(now.year - 18, now.month, now.day),
            last: today,
          ),
          if (dob != null && daysBetween(dob!, today) < 731)
            EarlyField(
              early,
              earlyDays,
              (w, d) => setState(() => (early = w, earlyDays = d)),
            ),
        ],
      ),
      _Part.after => _Steps(
        step: step,
        of: of,
        tone: ToneName.mother,
        part: 'Mother',
        title: 'And the mother?',
        lead:
            'She needs check-ups after the birth too. Her care gets a page of its own, apart from the baby’s.',
        next: tr('Continue'),
        onBack: back,
        onNext: mum == _Mum.other && mumName.text.trim().isEmpty ? null : next,
        children: [
          for (final (x, title, sub) in [
            (_Mum.me, 'I am the mother', 'Add my care after birth'),
            (_Mum.other, 'Someone else is', 'Add her by name'),
            (_Mum.skip, 'Only the child for now', 'She can be added later'),
          ])
            _Choice(
              title,
              sub,
              switch (x) {
                _Mum.me => Dood.heart,
                _Mum.other => Dood.flower,
                _ => Dood.duck,
              },
              x == _Mum.skip ? ToneName.child : ToneName.mother,
              mum == x,
              () => setState(() => (mum = x, photo = '')),
            ),
          if (mum == _Mum.other)
            Labelled(
              'Her name',
              Input(
                mumName,
                label: 'Her name',
                max: 60,
                onChanged: (_) => setState(() {}),
              ),
            ),
          if (mum == _Mum.other)
            PhotoField(
              photo,
              (x) => setState(() => photo = x),
              tone: ToneName.mother,
            ),
        ],
      ),
      _Part.you => _Steps(
        step: step,
        of: of,
        tone: tone,
        title: 'And you?',
        part: 'You',
        next: 'Open my plan',
        onBack: back,
        onNext: agreed && city != '' && you.text.trim().isNotEmpty
            ? () => _finish(context)
            : null,
        children: [
          Labelled(
            'Your name',
            Input(you, label: 'Your name', onChanged: (_) => setState(() {})),
          ),
          // Only somebody with a profile of their own has a picture to show.
          if (pregnant || cycle || (newborn && mum == _Mum.me))
            PhotoField(
              photo,
              (x) => setState(() => photo = x),
              tone: cycle ? ToneName.cycle : ToneName.mother,
            ),
          Labelled(
            'Phone number',
            Input(
              phone,
              label: 'Phone number',
              type: TextInputType.phone,
              prefix: '+91 ',
            ),
            help: 'Optional. Providers call this number about a booking.',
          ),
          PlaceFields(
            state: state,
            city: city,
            onPick: (s, c) => setState(() => (state = s, city = c)),
          ),
          Text('Your privacy', style: T.strong.copyWith(color: c.ink)),
          gap(4),
          Text(
            '${context.act.live ? 'Your family’s details are kept in your account on Bridgr’s server.' : 'Your family’s details are kept on this device.'} A provider sees a person’s records only when you share them, and only until the date you set. You can erase everything at any time.',
            style: T.small.copyWith(color: c.soft),
          ),
          gap(8),
          const PolicyFolds(),
          gap(8),
          CheckboxListTile(
            value: agreed,
            onChanged: (v) => setState(() => agreed = v!),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            activeColor: c.action,
            checkColor: c.onAction,
            title: Text(
              child
                  ? 'I agree to the terms and the privacy policy, and I am this child’s parent or guardian'
                  : 'I agree to the terms and the privacy policy',
              style: T.body.copyWith(color: c.ink),
            ),
          ),
        ],
      ),
    };
  }

  void _finish(BuildContext context) {
    final s = context.act;
    final name = you.text.trim();
    // Dates typed on a page that was then unticked do not count.
    final after = newborn;
    final f = Family(
      id: s.newId('f'),
      name: name,
      phone: phone.text.trim(),
      city: city,
      state: state,
    );
    final own = pregnant || cycle || mum == _Mum.me;
    final Member? mother = pregnant || cycle || (after && mum != _Mum.skip)
        ? Member(
            id: s.newId('m'),
            name: (own ? name : mumName.text.trim()).split(' ').first,
            role: MemberRole.mother,
            edd: pregnant ? edd : null,
            babies: pregnant ? expecting : 1,
            birthDate: !pregnant && after ? babies.latest : null,
            photo: photo,
          )
        : null;
    if (mother != null) f.members.add(mother);
    if (child) {
      final kids = babies.asChildren(
        () => s.newId('m'),
        early: daysBetween(dob!, s.now) < 731 ? early : null,
        earlyDays: earlyDays,
      );
      pregnant || cycle ? f.members.addAll(kids) : f.members.insertAll(0, kids);
    }
    s.families.add(f);
    s.enterFamily(f.id);
    if (cycle && mother != null && period != null) s.logPeriod(mother, period!);
    context.go('/f/today');
  }
}

/// What we ask to see, by the kind of work.
String licenseOf(String? spec) => switch (spec) {
  'scan' => 'PCPNDT registration number',
  'lab' => 'Laboratory registration number',
  'shop' => 'GST or Udyam number',
  'clinic' => 'Clinic registration number (KPME in Karnataka)',
  'nanny' || 'manny' => 'Childcare certificate number',
  'obgyn' ||
  'fertility' ||
  'paediatrician' ||
  'neonatologist' ||
  'specialist' => 'Medical council registration number',
  _ => 'Registration or certificate number',
};

/// Every kind of work, in short lists by group: one column on a phone, two on a
/// desktop.
class _Work extends StatelessWidget {
  const _Work(this.on, this.onPick);
  final String? on;
  final ValueChanged<Need> onPick;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    Widget list(String g) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Semantics(
              header: true,
              child: Text(tr(g), style: T.head.copyWith(color: c.ink)),
            ),
          ),
          Material(
            color: c.surface,
            borderRadius: BorderRadius.circular(R.md),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (i, n)
                    in needs.where((n) => n.group == g).indexed) ...[
                  if (i > 0) const Rule(indent: 63),
                  Semantics(
                    selected: on == n.id,
                    button: true,
                    child: Material(
                      color: on == n.id ? c.tone(n.tone).bold : c.surface,
                      child: Item(
                        lead: Glyph(n.icon, tone: n.tone),
                        title: n.label,
                        trail: Icon(
                          on == n.id ? PhFill.checkCircle : Ph.circle,
                          size: 22,
                          color: on == n.id ? c.ink : c.faint,
                        ),
                        onTap: () => onPick(n),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    final groups = {for (final n in needs) n.group}.toList();
    return LayoutBuilder(
      builder: (_, box) {
        if (box.maxWidth < 600)
          return Column(children: groups.map(list).toList());
        // The next group goes under the shorter column.
        final tall = [0, 0];
        final cols = [<Widget>[], <Widget>[]];
        for (final g in groups) {
          final i = tall[0] <= tall[1] ? 0 : 1;
          cols[i].add(list(g));
          tall[i] += needs.where((n) => n.group == g).length + 1;
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Column(children: cols[0])),
            gap(16),
            Expanded(child: Column(children: cols[1])),
          ],
        );
      },
    );
  }
}

class StartProvider extends StatefulWidget {
  const StartProvider({super.key});
  @override
  State<StartProvider> createState() => _StartProviderState();
}

class _StartProviderState extends State<StartProvider> {
  int step = 0;
  String? spec;
  final name = TextEditingController(),
      qual = TextEditingController(),
      reg = TextEditingController(),
      years = TextEditingController(),
      place = TextEditingController(),
      area = TextEditingController(),
      about = TextEditingController(),
      service = TextEditingController(),
      price = TextEditingController();
  String state = '', city = '';
  Mode mode = Mode.clinic;
  int minutes = 20;
  final days = {1, 2, 3, 4, 5, 6};
  bool truthful = false;

  @override
  void dispose() {
    for (final c in [
      name,
      qual,
      reg,
      years,
      place,
      area,
      about,
      service,
      price,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  ProviderKind get kind => switch (spec) {
    'lab' => ProviderKind.lab,
    'shop' => ProviderKind.shop,
    'clinic' => ProviderKind.clinic,
    _ => ProviderKind.person,
  };
  bool get childcare => mindsKind(spec);
  bool get sells => kind == ProviderKind.shop || kind == ProviderKind.clinic;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    void back() => step == 0
        ? (context.canPop() ? context.pop() : context.go('/'))
        : setState(() => step--);
    void next() => setState(() => step++);
    void re(String _) => setState(() {});
    final of = sells ? 3 : 4;
    // The colour of the work, from the moment it is chosen.
    final tone = switch (needs.where((n) => n.id == spec).firstOrNull?.tone) {
      null || ToneName.care || ToneName.plain => ToneName.mother,
      final x => x,
    };
    if (step == 0) {
      return _Steps(
        tone: tone,
        step: 0,
        of: of,
        title: 'What do you offer?',
        next: tr('Continue'),
        onBack: back,
        onNext: spec == null ? null : next,
        children: [
          _Work(
            spec,
            (n) => setState(() {
              spec = n.id;
              mode = childcare ? Mode.home : Mode.clinic;
              minutes = childcare ? 240 : 20;
            }),
          ),
        ],
      );
    }
    final license = licenseOf(spec);
    if (step == 1) {
      return _Steps(
        tone: tone,
        step: 1,
        of: of,
        title: kind == ProviderKind.person
            ? 'About you'
            : 'About your business',
        lead: 'Bridgr checks these details before families can see you.',
        next: tr('Continue'),
        onBack: back,
        onNext: [name, qual, reg].every((t) => t.text.trim().isNotEmpty)
            ? next
            : null,
        children: [
          Labelled(
            kind == ProviderKind.person
                ? 'Full name, as registered'
                : 'Business name',
            Input(name, label: 'Name', onChanged: re),
          ),
          Labelled(
            kind == ProviderKind.person ? 'Qualifications' : 'Type of business',
            Input(
              qual,
              label: 'Qualifications',
              hint: childcare
                  ? 'For example childcare course, first aid'
                  : kind == ProviderKind.person
                  ? 'For example MBBS, MD'
                  : null,
              onChanged: re,
            ),
          ),
          Labelled(license, Input(reg, label: license, onChanged: re)),
          Labelled(
            'Years of experience',
            Input(
              years,
              label: 'Years of experience',
              type: TextInputType.number,
            ),
          ),
          if (childcare)
            Note(
              'Next you will be asked for photos of these: ${childcarePapers.map((x) => x.$1.toLowerCase()).join(', ')}. Families can find you once the team has seen them all.',
              icon: Ph.identificationCard,
            ),
        ],
      );
    }
    final agree = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PolicyFolds(),
        gap(8),
        CheckboxListTile(
          value: truthful,
          onChanged: (v) => setState(() => truthful = v!),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          activeColor: c.action,
          checkColor: c.onAction,
          title: Text(
            spec == 'scan'
                ? 'These details are true, we never disclose the sex of a baby, and I agree to the terms and the privacy policy'
                : childcare
                ? 'I am 18 or older, these details are true, nobody has a police case against me for harming anyone, and I agree to the terms and the privacy policy'
                : 'These details are true, my registration is current, and I agree to the terms and the privacy policy',
            style: T.body.copyWith(color: c.ink),
          ),
        ),
      ],
    );
    if (step == 2) {
      return _Steps(
        tone: tone,
        step: 2,
        of: of,
        title: 'Where do you work?',
        next: sells ? 'Send for checking' : tr('Continue'),
        onBack: back,
        onNext: city == '' || area.text.trim().isEmpty || (sells && !truthful)
            ? null
            : (sells ? () => _finish(context) : next),
        children: [
          PlaceFields(
            state: state,
            city: city,
            onPick: (s, c) => setState(() => (state = s, city = c)),
          ),
          Labelled(
            'Area',
            Input(
              area,
              label: 'Area',
              hint: 'For example Vidyanagar',
              onChanged: re,
            ),
          ),
          if (!childcare)
            Labelled(
              'Clinic or place name',
              Input(place, label: 'Place'),
              help: 'Leave empty if you only visit homes or work online.',
            ),
          Labelled(
            'What should families know about you?',
            Input(about, label: 'About', lines: 3, max: 300),
          ),
          if (sells) agree,
        ],
      );
    }
    final p = int.tryParse(price.text) ?? 0;
    return _Steps(
      tone: tone,
      step: 3,
      of: 4,
      title: 'Your first service',
      lead: 'You can add more services and change your hours at any time.',
      next: 'Send for checking',
      onBack: back,
      onNext:
          service.text.trim().isNotEmpty && p > 0 && days.isNotEmpty && truthful
          ? () => _finish(context)
          : null,
      children: [
        Labelled(
          'Name of the service',
          Input(
            service,
            label: 'Service',
            hint: childcare
                ? 'For example Half day'
                : 'For example Child visit',
            onChanged: re,
          ),
        ),
        Labelled(
          'Price',
          Input(
            price,
            label: 'Price',
            prefix: '₹ ',
            type: TextInputType.number,
            onChanged: re,
          ),
          help: p > 0
              ? 'You receive ${money(p - (p * (mode == Mode.home ? context.store.rates['home']! : context.store.rates['visit']!) / 100).round())} after Bridgr’s share.'
              : null,
        ),
        if (!childcare)
          Labelled(
            'Where',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in Mode.values)
                  Pick(m.label, mode == m, () => setState(() => mode = m)),
              ],
            ),
          ),
        Labelled(
          'How long',
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m
                  in childcare
                      ? const [120, 180, 240, 480, 600]
                      : const [15, 20, 30, 45, 60])
                Pick(lasts(m), minutes == m, () => setState(() => minutes = m)),
            ],
          ),
        ),
        Labelled(
          'Days you work',
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, d) in [
                'Mon',
                'Tue',
                'Wed',
                'Thu',
                'Fri',
                'Sat',
                'Sun',
              ].indexed)
                Pick(
                  d,
                  days.contains(i + 1),
                  () => setState(
                    () => days.contains(i + 1)
                        ? days.remove(i + 1)
                        : days.add(i + 1),
                  ),
                ),
            ],
          ),
          help: childcare
              ? 'Set to 8 am to 8 pm for now.'
              : 'Set to 10 am to 1 pm and 5 pm to 8 pm for now.',
        ),
        agree,
      ],
    );
  }

  void _finish(BuildContext context) {
    final s = context.act;
    final p = Provider(
      id: s.newId('d'),
      name: name.text.trim(),
      kind: kind,
      specialty: spec!,
      city: city,
      state: state,
      area: area.text.trim(),
      qualification: qual.text.trim(),
      registration: reg.text.trim(),
      years: int.tryParse(years.text) ?? 0,
      place: place.text.trim(),
      about: about.text.trim(),
      services: [
        if (!sells)
          Service(
            id: s.newId('s'),
            name: service.text.trim(),
            price: int.parse(price.text),
            minutes: minutes,
            mode: mode,
          ),
      ],
      hours: {
        for (final d in days)
          d: childcare ? [480, 1200] : [600, 780, 1020, 1200],
      },
    );
    s.providers.add(p);
    s.submit(p);
    s.enterProvider(p.id);
    context.go('/p/today');
  }
}
