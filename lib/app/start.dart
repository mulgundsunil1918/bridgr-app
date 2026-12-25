import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../design/kit.dart';
import '../domain/content.dart';
import '../domain/models.dart';
import '../domain/pregnancy.dart';
import '../family/babies.dart';
import 'place.dart';
import 'privacy.dart';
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
  });
  final int step, of;
  final String title, next;
  final String? lead;
  final List<Widget> children;
  final VoidCallback? onNext;
  final VoidCallback onBack;
  final ToneName tone;
  @override
  Widget build(BuildContext context) => Screen(
    width: 560,
    back: false,
    tone: tone,
    doodles: const [Dood.star, Dood.heart, Dood.spark],
    header: Builder(
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, gutter, 10),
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
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        selected: on,
        button: true,
        child: Material(
          color: on ? c.tone(tone).bold : c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: on ? c.ink : c.surface, width: 2.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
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
                  gap(14),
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

class StartFamily extends StatefulWidget {
  const StartFamily({super.key});
  @override
  State<StartFamily> createState() => _StartFamilyState();
}

class _StartFamilyState extends State<StartFamily> {
  int step = 0;
  bool pregnant = false,
      child = false,
      cycle = false,
      byPeriod = false,
      agreed = false;
  DateTime? date, dob;
  int expecting = 1;
  int? early;
  int earlyDays = 0;
  final babies = Babies();
  final you = TextEditingController(), phone = TextEditingController();
  String state = '', city = '';

  @override
  void dispose() {
    for (final c in [you, phone]) {
      c.dispose();
    }
    babies.dispose();
    super.dispose();
  }

  DateTime? get edd =>
      date == null ? null : (byPeriod ? Pregnancy.eddFromLmp(date!) : date);

  @override
  Widget build(BuildContext context) {
    final now = context.store.now, today = day(now), c = context.c;
    void back() => step == 0
        ? (context.canPop() ? context.pop() : context.go('/'))
        : setState(
            () => step = step == 2 && !pregnant && !child ? 0 : step - 1,
          );
    void next() => setState(() => step++);
    return switch (step) {
      0 => _Steps(
        step: 0,
        of: 3,
        tone: ToneName.plain,
        title: 'Who are we looking after?',
        lead: 'Choose all that apply. You can add more people later.',
        next: tr('Continue'),
        onBack: back,
        onNext: pregnant || child
            ? next
            : (cycle ? () => setState(() => step = 2) : null),
        children: [
          _Choice(
            'I’m pregnant',
            'Visits, scans and tests, week by week',
            Dood.balloon,
            ToneName.mother,
            pregnant,
            () => setState(() => (pregnant = !pregnant, cycle = false)),
          ),
          _Choice(
            'Myself: periods and women’s health',
            'Track periods, plan a baby, or avoid one',
            Dood.flower,
            ToneName.cycle,
            cycle,
            () => setState(() => (cycle = !cycle, pregnant = false)),
          ),
          _Choice(
            'I have a child',
            'From a newborn to a teenager',
            Dood.duck,
            ToneName.child,
            child,
            () => setState(() => child = !child),
          ),
        ],
      ),
      1 => _Steps(
        step: 1,
        of: 3,
        title: pregnant && child
            ? 'A few dates'
            : (pregnant
                  ? 'When is your baby due?'
                  : 'Tell us about your child'),
        lead: 'Every visit, test and vaccine is planned from these dates.',
        next: tr('Continue'),
        onBack: back,
        onNext:
            (!pregnant || date != null) &&
                (!child || (dob != null && babies.named))
            ? next
            : null,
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
          ],
          if (child) ...[
            Labelled(
              'Date of birth',
              DateField(
                dob,
                (d) => setState(() => dob = d),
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
            BabiesFields(babies, () => setState(() {})),
            if (dob != null && daysBetween(dob!, today) < 731)
              EarlyField(
                early,
                earlyDays,
                (w, d) => setState(() => (early = w, earlyDays = d)),
              ),
          ],
        ],
      ),
      _ => _Steps(
        step: 2,
        of: 3,
        title: 'And you?',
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
          gap(10),
          const PolicyFolds(),
          gap(6),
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
    final kidAge = dob == null ? 999 : daysBetween(dob!, s.now);
    final f = Family(
      id: s.newId('f'),
      name: name,
      phone: phone.text.trim(),
      city: city,
      state: state,
    );
    if (pregnant || cycle || kidAge <= 90) {
      f.members.add(
        Member(
          id: s.newId('m'),
          name: name.split(' ').first,
          role: MemberRole.mother,
          edd: pregnant ? edd : null,
          babies: pregnant ? expecting : 1,
          birthDate: !pregnant && kidAge <= 90 ? dob : null,
        ),
      );
    }
    if (child) {
      final kids = [
        for (final b in babies.list)
          Member(
            id: s.newId('m'),
            name: b.name.text.trim(),
            role: MemberRole.child,
            dob: dob,
            sex: b.sex,
            pretermWeeks: daysBetween(dob!, s.now) < 731 ? early : null,
            pretermDays: earlyDays,
          ),
      ];
      pregnant || cycle ? f.members.addAll(kids) : f.members.insertAll(0, kids);
    }
    s.families.add(f);
    s.enterFamily(f.id);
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
  'paediatrician' ||
  'neonatologist' ||
  'specialist' => 'Medical council registration number',
  _ => 'Registration or certificate number',
};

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
    if (step == 0) {
      return _Steps(
        tone: ToneName.care,
        step: 0,
        of: of,
        title: 'What do you offer?',
        next: tr('Continue'),
        onBack: back,
        onNext: spec == null ? null : next,
        children: [
          for (final g in {for (final n in needs) n.group}) ...[
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 8),
              child: Text(tr(g), style: T.label.copyWith(color: c.faint)),
            ),
            for (final n in needs.where((n) => n.group == g))
              _Choice(
                n.label,
                '',
                n.icon,
                n.tone,
                spec == n.id,
                () => setState(() {
                  spec = n.id;
                  mode = childcare ? Mode.home : Mode.clinic;
                  minutes = childcare ? 240 : 20;
                }),
              ),
          ],
        ],
      );
    }
    final license = licenseOf(spec);
    if (step == 1) {
      return _Steps(
        tone: ToneName.care,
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
        gap(6),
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
        tone: ToneName.care,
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
      tone: ToneName.care,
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
