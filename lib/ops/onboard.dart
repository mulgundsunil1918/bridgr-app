import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../app/place.dart';
import '../app/info.dart';
import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/content.dart';
import '../domain/desk.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import '../domain/team.dart';
import '../family/shared.dart';
import 'parts.dart';

enum _Part { contact, check, waiting, live, paused }

/// From a name on a list to a listing families can book.
class OnboardPage extends StatefulWidget {
  const OnboardPage({super.key, this.at});
  final String? at;
  @override
  State<OnboardPage> createState() => _OnboardPageState();
}

class _OnboardPageState extends State<OnboardPage> {
  late _Part? part = _Part.values.where((x) => x.name == widget.at).firstOrNull;
  final find = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final s = context.store, q = find.text.trim().toLowerCase();
    List<Provider> of(Verification v) =>
        s.providers.where((p) => p.status == v).toList()..sort(
          (a, b) => (a.submittedAt ?? s.now).compareTo(b.submittedAt ?? s.now),
        );
    final by = {
      _Part.check: of(Verification.submitted),
      _Part.waiting: of(Verification.changes),
      _Part.live: of(Verification.live),
      _Part.paused: of(Verification.paused),
    };
    final leads = s.leads.where((x) => x.stage != LeadStage.joined).toList()
      ..sort((a, b) {
        if ((a.stage == LeadStage.no) != (b.stage == LeadStage.no)) {
          return a.stage == LeadStage.no ? 1 : -1;
        }
        return (a.next ?? DateTime(2999)).compareTo(b.next ?? DateTime(2999));
      });
    final on =
        part ?? (by[_Part.check]!.isNotEmpty ? _Part.check : _Part.contact);
    bool hit(String name, String spec, String city) =>
        q.isEmpty ||
        '$name ${needOf(spec).label} ${needOf(spec).say} $city'
            .toLowerCase()
            .contains(q);
    final people = [
      for (final p in by[on] ?? const <Provider>[])
        if (hit(p.name, p.specialty, p.city)) p,
    ];
    final cold = [
      for (final x in leads)
        if (hit(x.name, x.specialty, x.city)) x,
    ];
    return Screen(
      back: false,
      width: deskWidth,
      tone: ToneName.plain,
      title: 'Onboarding',
      lead: 'Doctors, labs, clinics and sellers, from first contact to live.',
      children: [
        ListHead(
          picks: [
            for (final (v, t, n) in [
              (_Part.contact, 'To contact', leads.length),
              (_Part.check, 'To check', by[_Part.check]!.length),
              (_Part.waiting, 'Waiting for them', by[_Part.waiting]!.length),
              (_Part.live, 'Live', by[_Part.live]!.length),
              (_Part.paused, 'Paused', by[_Part.paused]!.length),
            ])
              Pick('$t $n', on == v, () => setState(() => part = v)),
          ],
          search: SearchBox(
            find,
            'Search by name, work or city',
            (_) => setState(() {}),
          ),
          add: s.can(Area.onboard)
              ? ('Add someone to contact', () => leadSheet(context))
              : null,
        ),
        if (on == _Part.contact)
          cold.isEmpty
              ? const Blank(
                  'Nobody to contact',
                  'Add a doctor, lab or shop you would like on Bridgr.',
                )
              : Rows([
                  for (final x in cold)
                    Item(
                      lead: Glyph(needOf(x.specialty).icon, size: 44),
                      title: x.name,
                      sub: '${needOf(x.specialty).label}, ${x.city}',
                      note: x.next == null
                          ? null
                          : 'Next: ${When.near(x.next!, s.now)}',
                      flag:
                          x.next != null &&
                              x.next!.isBefore(day(s.now)) &&
                              x.stage != LeadStage.no
                          ? 'Late'
                          : null,
                      trail: Tag(x.stage.label),
                      go: true,
                      onTap: () => context.push('/o/lead/${x.id}'),
                    ),
                ], indent: 74)
        else if (people.isEmpty)
          Blank(
            q.isEmpty ? 'Nobody here' : 'Nobody matches',
            q.isEmpty
                ? 'New listings come here before families can see them.'
                : 'Try part of the name, or the city.',
          )
        else
          Rows([
            for (final p in people)
              Item(
                lead: ProviderFace(p, size: 52),
                title: p.name,
                sub: '${needOf(p.specialty).label}, ${p.city}',
                note: switch (on) {
                  _Part.check when p.submittedAt != null =>
                    'Sent ${When.ago(p.submittedAt!, s.now)}'
                        '${_with(s, p)}',
                  _Part.live when recheckDue(p, s.now) =>
                    'Police check is due again',
                  _Part.live =>
                    '${s.earned(p.id).length} completed'
                        '${s.rating(p.id) == null ? '' : ', ${s.rating(p.id)!.toStringAsFixed(1)} stars'}',
                  _ => p.reviewNote.isEmpty ? null : p.reviewNote,
                },
                go: true,
                onTap: () => context.push('/o/provider/${p.id}'),
              ),
          ], indent: 78),
      ],
    );
  }

  static String _with(Store s, Provider p) {
    final who = s.colleague(s.caseOf(Area.onboard, p.id)?.who ?? '');
    return who == null ? '' : ', with ${who.name.split(' ').first}';
  }
}

Future<void> leadSheet(BuildContext context, [Lead? was]) {
  final s = context.act;
  final name = TextEditingController(text: was?.name),
      phone = TextEditingController(text: was?.phone),
      email = TextEditingController(text: was?.email),
      from = TextEditingController(text: was?.from);
  var spec = was?.specialty ?? 'paediatrician';
  var state = was?.state ?? 'Karnataka', city = was?.city ?? '';
  return sheet(
    context,
    title: was == null ? 'Someone to contact' : 'Change details',
    body: (ctx, set) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Labelled(
          'Name',
          Input(name, label: 'Name', onChanged: (_) => set(() {}), max: 80),
        ),
        Labelled(
          'What they do',
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final n in needs)
                Pick(n.label, spec == n.id, () => set(() => spec = n.id)),
            ],
          ),
        ),
        PlaceFields(
          state: state,
          city: city,
          onPick: (a, b) => set(() => (state = a, city = b)),
        ),
        Labelled(
          'Phone, if you have it',
          Input(
            phone,
            label: 'Phone',
            type: TextInputType.phone,
            prefix: '+91 ',
            max: 10,
          ),
          help: 'Used to match them when they join.',
        ),
        Labelled(
          'Email, if you have it',
          Input(
            email,
            label: 'Email',
            type: TextInputType.emailAddress,
            max: 80,
          ),
        ),
        Labelled(
          'How you found them',
          Input(from, label: 'How you found them', max: 120),
        ),
        Btn(
          was == null ? 'Add' : tr('Save'),
          name.text.trim().isEmpty || city.isEmpty
              ? null
              : () {
                  final x =
                      was ??
                      Lead(
                        id: s.newId('n'),
                        name: '',
                        specialty: '',
                        city: '',
                        state: '',
                        at: s.now,
                        next: day(s.now),
                      );
                  void fill() => x
                    ..name = name.text.trim()
                    ..specialty = spec
                    ..city = city
                    ..state = state
                    ..phone = phone.text.trim()
                    ..email = email.text.trim()
                    ..from = from.text.trim();
                  if (was == null) {
                    fill();
                    s.saveLead(x, isNew: true);
                  } else {
                    s.change(fill);
                  }
                  Navigator.pop(ctx);
                },
        ),
      ],
    ),
  );
}

class LeadPage extends StatelessWidget {
  const LeadPage(this.id, {super.key});
  final String id;

  static String letter(Store s, Lead x) =>
      'Hello ${x.name},\n\nFamilies in ${x.city} look for a ${needOf(x.specialty).say.toLowerCase()} on Bridgr. '
      'You can list your services there, choose your own hours and prices, and families pay you directly.\n\n'
      'Listing costs nothing. Bridgr charges ${s.rates[switch (x.specialty) {
        'shop' => 'shop',
        'lab' => 'test',
        _ => 'visit',
      }]}% of what you earn through it.\n\n'
      'To join, open $appLink and choose “I provide care or products”. '
      'Keep your registration number ready.\n\n${s.self.name}\nBridgr';

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, x = s.lead(id);
    if (x == null) return const Missing(home: '/o/onboard');
    final mine = s.can(Area.onboard), text = letter(s, x);
    return Screen(
      home: '/o/onboard',
      width: deskWidth,
      tone: ToneName.plain,
      title: x.name,
      lead: '${needOf(x.specialty).label}, ${x.city}',
      children: [
        PickRow([
          for (final v in LeadStage.values)
            Pick(
              v.label,
              x.stage == v,
              mine ? () => context.act.moveLead(x, v) : null,
            ),
        ]),
        Cols([
          Side(
            Section(
              'Details',
              children: [
                Rows([
                  if (x.phone.isNotEmpty)
                    Item(lead: const Glyph(Ph.phone), title: '+91 ${x.phone}'),
                  if (x.email.isNotEmpty)
                    Item(lead: const Glyph(Ph.chatText), title: x.email),
                  if (x.from.isNotEmpty)
                    Item(lead: const Glyph(Ph.compass), title: x.from),
                  Item(
                    lead: const Glyph(Ph.clock),
                    title: x.next == null
                        ? 'No next step'
                        : 'Contact again ${When.nearIn(x.next!, s.now)}',
                    sub: 'Added ${When.ago(x.at, s.now)}',
                  ),
                ], indent: 78),
                if (mine) ...[
                  gap(12),
                  Pad(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final (n, t) in const [
                          (1, 'Tomorrow'),
                          (3, 'In 3 days'),
                          (7, 'In a week'),
                          (30, 'In a month'),
                        ])
                          Pick(
                            t,
                            x.next != null && daysBetween(s.now, x.next!) == n,
                            () => context.act.change(
                              () => x.next = addDays(day(s.now), n),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          Section(
            'Invitation to send',
            children: [
              Tile(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CopyText(text, style: T.body.copyWith(color: c.ink)),
                    gap(16),
                    Btn(
                      'Copy the message',
                      () async {
                        await Clipboard.setData(ClipboardData(text: text));
                        if (!context.mounted) return;
                        if (mine &&
                            (x.stage == LeadStage.found ||
                                x.stage == LeadStage.talking)) {
                          context.act.moveLead(x, LeadStage.invited);
                        }
                        say(
                          context,
                          'Copied. Send it on WhatsApp or by email.',
                        );
                      },
                      icon: Ph.copy,
                      second: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
          Side(
            CaseCard(
              Area.onboard,
              x.id,
              title: 'Bring in ${x.name}',
              route: '/o/lead/${x.id}',
            ),
          ),
          if (mine)
            Side(
              Pad(
                top: 16,
                child: Row(
                  children: [
                    Quiet('Change details', () => leadSheet(context, x)),
                    const Spacer(),
                    Quiet('Remove', () async {
                      final s = context.act;
                      if (await confirm(
                        context,
                        title: 'Remove ${x.name}?',
                        text: 'Their details and your notes are deleted.',
                        yes: 'Remove',
                        danger: true,
                      )) {
                        if (context.mounted) context.go('/o/onboard');
                        s.change(() {
                          s.leads.remove(x);
                          s.cases.removeWhere(
                            (k) => k.id == Desk.caseId(Area.onboard, x.id),
                          );
                        });
                      }
                    }, danger: true),
                  ],
                ),
              ),
            ),
        ]),
      ],
    );
  }
}

/// Everything about one provider, for whoever checks or follows them.
class ProviderDeskPage extends StatefulWidget {
  const ProviderDeskPage(this.id, {super.key});
  final String id;
  @override
  State<ProviderDeskPage> createState() => _ProviderDeskPageState();
}

class _ProviderDeskPageState extends State<ProviderDeskPage> {
  static List<String> checks(Provider p) => minds(p)
      ? const [
          'Photo identity matches the person, on a video call',
          'Is 18 or older',
          'Police verification is genuine and not older than a year',
          'Childcare training certificate is genuine',
          'First aid and CPR certificate is current',
          'Spoke to two families they worked for',
        ]
      : [
          switch (p.specialty) {
            'scan' => 'PCPNDT certificate is current and on display',
            'lab' =>
              'Laboratory registration and NABL or equivalent quality scheme',
            'shop' => 'GST or Udyam number matches the business',
            'clinic' => 'Clinic registration (KPME in Karnataka) is current',
            'obgyn' ||
            'fertility' ||
            'paediatrician' ||
            'neonatologist' ||
            'specialist' =>
              'Name and number match the medical council register',
            _ => 'Certificate or registration is genuine and current',
          },
          'Identity matches the person or business',
          'Qualification documents seen',
          p.kind == ProviderKind.shop
              ? 'No formula, bottles or baby food in the catalogue'
              : 'Profile makes no promise of cure or guaranteed result',
        ];

  static const askFor = [
    'Please add a clear photo of your registration certificate.',
    'Your registration number does not match the register. Please check it.',
    'Please add your police verification certificate, under Practice, Papers.',
    'Please add at least one service with a price.',
    'Please remove words that promise a cure or a result.',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && context.act.can(Area.onboard)) {
        context.act.openPapers(widget.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, p = s.provider(widget.id);
    if (p == null) return const Missing(home: '/o/onboard');
    final mine = s.can(Area.onboard), list = checks(p);
    final ticks = s.caseOf(Area.onboard, p.id)?.ticks ?? const <String>{};
    final papers = s.papers.where((x) => x.providerId == p.id).toList();
    final fresh = recheckSent(p, papers);
    // Nobody looks after a child on Bridgr until every paper has been sent.
    final missing = [
      if (minds(p))
        for (final k in papersOf(p))
          if (!papers.any((x) => x.kind == k)) k,
    ];
    final all = list.every(ticks.contains) && missing.isEmpty;
    final b = s.bookings.where((x) => x.providerId == p.id).toList()
      ..sort((x, y) => y.start.compareTo(x.start));
    final reports = s.reports.where((r) => r.about == 'p:${p.id}').toList();
    final bills = s.bills.where((x) => x.providerId == p.id).toList();
    void work(void Function(Case) f) => context.act.work(
      Area.onboard,
      p.id,
      title: 'Check ${p.name}',
      route: '/o/provider/${p.id}',
      edit: f,
    );
    final Widget? acts = !mine
        ? null
        : p.isLive
        ? Btn(
            'Pause this listing',
            () => _note(context, p, Verification.paused, 'Why is it paused?'),
            second: true,
            danger: true,
          )
        : Row(
            children: [
              Expanded(
                child: Btn(
                  'Approve',
                  all
                      ? () {
                          s.check(p, Verification.live);
                          say(context, '${p.name} is live');
                          context.canPop()
                              ? context.pop()
                              : context.go('/o/onboard');
                        }
                      : null,
                ),
              ),
              gap(8),
              Expanded(
                child: Btn(
                  'Ask for changes',
                  () => _note(
                    context,
                    p,
                    Verification.changes,
                    'What is needed?',
                  ),
                  second: true,
                ),
              ),
            ],
          );
    return Screen(
      home: '/o/onboard',
      width: deskWidth,
      tone: needOf(p.specialty).tone,
      title: p.name,
      lead:
          '${needOf(p.specialty).label}. ${switch (p.status) {
            Verification.live => 'Live',
            Verification.submitted => 'Waiting for a check',
            Verification.changes => 'Asked for changes',
            Verification.paused => 'Paused',
            Verification.draft => 'Not sent yet',
          }}',
      art: ProviderFace.look(p) == null
          ? null
          : Person(ProviderFace.look(p)!, width: 124),
      bottom: twoCols(context) ? null : acts,
      children: [
        if (p.reviewNote.isNotEmpty && !p.isLive)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Note('You wrote: ${p.reviewNote}', icon: Ph.chatText),
          ),
        Cols([
          Section(
            'About',
            top: 12,
            children: [
              Tile(
                pad: 16,
                child: Column(
                  children: [
                    if (p.qualification.isNotEmpty)
                      FactRow(Ph.graduationCap, p.qualification),
                    FactRow(
                      Ph.identificationCard,
                      p.registration.isEmpty
                          ? 'No registration number given'
                          : 'Registration: ${p.registration}',
                    ),
                    FactRow(
                      Ph.mapPin,
                      [
                        p.place,
                        p.area,
                        p.city,
                        p.state,
                      ].where((x) => x.isNotEmpty).join(', '),
                    ),
                    if (p.years > 0) FactRow(Ph.clock, count(p.years, 'year')),
                    if (p.about.isNotEmpty) FactRow(Ph.textAlignLeft, p.about),
                    if (p.clinicId != null && s.provider(p.clinicId!) != null)
                      FactRow(
                        Ph.hospital,
                        'Works at ${s.provider(p.clinicId!)!.name}',
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (acts != null && twoCols(context))
            Side(Section('Decide', top: 12, children: [Pad(child: acts)])),
          Side(
            Section(
              'Contact',
              top: acts != null && twoCols(context) ? 18 : 12,
              children: [
                Rows([
                  PhoneRow(p.phone, p.name, '/o/provider/${p.id}'),
                  if (s.sees(Area.money))
                    Item(
                      lead: const Glyph(Ph.wallet),
                      title: p.upi.isEmpty ? 'No UPI address yet' : p.upi,
                      sub: 'Where families pay',
                    ),
                ], indent: 78),
              ],
            ),
          ),
          if (mine)
            Section(
              'Certificates',
              children: [
                if (papers.isEmpty)
                  Pad(
                    child: Text(
                      'None added yet. Ask for a photo of the registration certificate.',
                      style: T.body.copyWith(color: c.soft),
                    ),
                  )
                else
                  Rows([
                    for (final x in papers)
                      Item(
                        lead: ClipRRect(
                          borderRadius: BorderRadius.circular(R.md),
                          child: Image.memory(
                            base64Decode(x.image),
                            width: 52,
                            height: 52,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                const Glyph(Ph.fileText, size: 52),
                          ),
                        ),
                        title: x.kind,
                        sub: 'Added ${When.ago(x.at, s.now)}',
                        go: true,
                        onTap: () => _look(context, x),
                      ),
                  ], indent: 80),
              ],
            ),
          if (recheckDue(p, s.now))
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Panel(
                tone: ToneName.alert,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Police check is due again',
                      style: T.strong.copyWith(color: c.ink),
                    ),
                    gap(4),
                    Text(
                      '${p.checkedOn == null ? 'Never checked.' : 'Last checked ${When.full(p.checkedOn!)}.'} ${fresh ? 'A new certificate is in. Look at it, then confirm.' : 'Wait for a new certificate, or pause the listing.'}',
                      style: T.small.copyWith(color: c.ink),
                    ),
                    if (mine) ...[
                      gap(8),
                      Btn(
                        'Checked again today',
                        fresh ? () => context.act.recheck(p) : null,
                        small: true,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          if (!p.isLive)
            Section(
              'Before you approve',
              children: [
                if (mine && missing.isNotEmpty)
                  Note(
                    'Not sent yet: ${missing.map((x) => x.toLowerCase()).join(', ')}. Ask for them before you approve.',
                    tone: ToneName.alert,
                    icon: Ph.warning,
                  ),
                Rows([
                  for (final x in list)
                    CheckboxListTile(
                      value: ticks.contains(x),
                      onChanged: mine
                          ? (v) => work(
                              (k) => k.ticks = v!
                                  ? {...k.ticks, x}
                                  : ({...k.ticks}..remove(x)),
                            )
                          : null,
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: c.action,
                      checkColor: c.onAction,
                      title: Text(x, style: T.body.copyWith(color: c.ink)),
                    ),
                ]),
              ],
            ),
          if (p.services.isNotEmpty)
            Section(
              'Services and prices',
              children: [
                Rows([
                  for (final x in p.services)
                    Item(
                      title: x.name,
                      sub: '${x.mode.label}, ${lasts(x.minutes)}',
                      trail: Text(
                        money(x.price),
                        style: T.strong.copyWith(color: c.ink),
                      ),
                    ),
                ]),
              ],
            ),
          if (b.isNotEmpty)
            Side(
              Section(
                'Record',
                children: [
                  Figures([
                    Figure('${s.earned(p.id).length}', 'completed'),
                    Figure(
                      '${b.where((x) => x.status == BookingStatus.cancelled || x.status == BookingStatus.declined).length}',
                      'cancelled or refused',
                    ),
                    Figure(
                      '${b.where((x) => x.status == BookingStatus.missed).length}',
                      'missed',
                    ),
                    Figure(s.rating(p.id)?.toStringAsFixed(1) ?? '–', 'rating'),
                  ]),
                  if (s.sees(Area.bookings)) ...[
                    gap(8),
                    Rows([
                      for (final x in b.take(4)) DeskBookingRow(x),
                    ], indent: 84),
                  ],
                ],
              ),
            ),
          if (reports.isNotEmpty && s.sees(Area.safety))
            Side(
              Section(
                'Reports about them',
                children: [
                  Rows([
                    for (final r in reports)
                      Item(
                        title: r.why,
                        sub: '${r.fromName}, ${When.ago(r.at, s.now)}',
                        trail: Tag(r.open ? 'Open' : 'Closed'),
                        onTap: () => context.push('/o/report/${r.id}'),
                      ),
                  ]),
                ],
              ),
            ),
          if (bills.isNotEmpty && s.sees(Area.money))
            Side(
              Section(
                'Bills',
                children: [
                  Rows([
                    for (final x in bills)
                      Item(
                        title: monthName(x.month),
                        sub: x.owes < 0
                            ? 'Bridgr pays ${money(-x.owes)}'
                            : money(x.owes),
                        trail: Tag(x.state.label),
                        onTap: () => context.push('/o/bill/${x.id}'),
                      ),
                  ]),
                ],
              ),
            ),
          Side(
            CaseCard(
              Area.onboard,
              p.id,
              title: 'Check ${p.name}',
              route: '/o/provider/${p.id}',
            ),
          ),
        ]),
      ],
    );
  }

  void _look(BuildContext context, Paper x) => showDialog<void>(
    context: context,
    builder: (ctx) => Dialog.fullscreen(
      child: Stack(
        children: [
          Positioned.fill(
            child: InteractiveViewer(
              maxScale: 6,
              child: Center(
                child: Image.memory(
                  base64Decode(x.image),
                  errorBuilder: (_, _, _) =>
                      const Text('This picture cannot be opened.'),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: IconAct(
                Ph.x,
                'Close',
                () => Navigator.pop(ctx),
                round: true,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  void _note(BuildContext context, Provider p, Verification to, String title) =>
      writeSheet(
        context,
        title: title,
        label: 'Message to ${p.name}',
        yes: 'Send',
        ready: to == Verification.changes ? askFor : const [],
        done: (t) {
          context.act.check(p, to, t);
          say(context, 'Sent');
        },
      );
}

String monthName(DateTime d) =>
    '${const [
      'January', 'February', 'March', 'April', 'May', 'June', //
      'July', 'August', 'September', 'October', 'November', 'December',
    ][d.month - 1]} ${d.year}';

class DeskBookingRow extends StatelessWidget {
  const DeskBookingRow(this.b, {super.key});
  final Booking b;
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final (label, tone) = bookingTag(b.status);
    return Item(
      lead: DateBlock(b.start),
      title: b.what,
      sub: '${When.time(b.start)}, ${s.provider(b.providerId)?.name ?? ''}',
      note: '${s.familyName(b.familyId)}, ${money(b.total)}',
      trail: Tag(
        b.owed ? 'Refund due' : label,
        tone: b.owed ? ToneName.alert : tone,
      ),
      onTap: () => context.push('/o/booking/${b.id}'),
    );
  }
}

/// Where a family could not find care. Empty places are the work to do.
class SupplyPage extends StatefulWidget {
  const SupplyPage({super.key});
  @override
  State<SupplyPage> createState() => _SupplyPageState();
}

class _SupplyPageState extends State<SupplyPage> {
  String? city;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final kinds = needs
        .where((n) => n.group != 'Shop' && n.group != 'Clinics')
        .toList();
    int at(String n, String city) => s.providers
        .where((p) => p.isLive && p.city == city && s.offers(p, n))
        .length;
    final seen = <String, int>{};
    for (final p in s.providers.where((p) => p.isLive)) {
      seen[p.city] = (seen[p.city] ?? 0) + 1;
    }
    for (final f in s.contacts) {
      if (f.city != '') seen[f.city] ??= 0;
    }
    final cities = seen.keys.toList()
      ..sort((a, b) => seen[b]!.compareTo(seen[a]!));
    if (cities.isEmpty) {
      return const Screen(
        back: false,
        title: 'Cities',
        children: [
          Blank('No cities yet', 'They appear when providers are live.'),
        ],
      );
    }
    final on = cities.contains(city) ? city! : cities.first;
    final gone = kinds.where((n) => at(n.id, on) == 0).toList();
    final here = kinds.where((n) => at(n.id, on) > 0).toList();
    final homes = s.contacts.where((f) => f.city == on).length;
    return Screen(
      back: false,
      width: deskWidth,
      tone: ToneName.plain,
      title: 'Cities',
      lead: 'Who a family finds near them, and who is still missing.',
      children: [
        PickRow([
          for (final x in cities.take(24))
            Pick('$x ${seen[x]}', on == x, () => setState(() => city = x)),
        ]),
        gap(12),
        Figures([
          Figure('${seen[on]}', 'live providers'),
          Figure('$homes', homes == 1 ? 'family' : 'families'),
          Figure('${here.length} of ${kinds.length}', 'kinds of care'),
        ]),
        Cols([
          Side(
            Section(
              'Still to find',
              children: [
                if (gone.isEmpty)
                  const Note('Every kind of care is here.', icon: Ph.sealCheck)
                else
                  Rows([
                    for (final n in gone)
                      Item(
                        lead: Glyph(n.icon),
                        title: n.label,
                        sub:
                            s.leads.any(
                              (x) =>
                                  x.city == on &&
                                  x.specialty == n.id &&
                                  x.stage != LeadStage.no,
                            )
                            ? 'Someone is being contacted'
                            : n.plain,
                      ),
                  ], indent: 78),
              ],
            ),
          ),
          Section(
            'Already here',
            children: [
              if (here.isEmpty)
                Pad(
                  child: Text(
                    'Nobody yet.',
                    style: T.body.copyWith(color: c.soft),
                  ),
                )
              else
                Tile(
                  pad: 16,
                  child: Bars([
                    for (final n
                        in here..sort(
                          (a, b) => at(b.id, on).compareTo(at(a.id, on)),
                        ))
                      (n.label, at(n.id, on)),
                  ]),
                ),
            ],
          ),
        ]),
      ],
    );
  }
}
