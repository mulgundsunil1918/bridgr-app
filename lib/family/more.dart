import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app/news.dart';
import '../app/nudges.dart';
import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/content.dart';
import '../domain/cycle.dart';
import '../domain/desk.dart';
import '../domain/models.dart';
import '../domain/nudge.dart';
import '../domain/pregnancy.dart';
import '../domain/store.dart';
import 'guard.dart';
import 'shared.dart';
import 'today.dart';

/// Opens the phone's dialler, or says the number where there is none.
Future<void> dial(BuildContext context, String n) async {
  bool ok;
  try {
    ok = await launchUrl(Uri(scheme: 'tel', path: n));
  } catch (_) {
    ok = false;
  }
  if (!ok && context.mounted) say(context, 'Dial $n from any phone.');
}

class HelpPage extends StatefulWidget {
  const HelpPage({super.key});
  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> {
  late String who = _guess();

  String _guess() {
    final s = context.act, m = s.member;
    if (m.isPregnant) return 'I am pregnant';
    if (cyclic(m, s.now)) return 'My periods or women’s health';
    if (!m.isChild) return 'I gave birth recently';
    return m.dob != null && daysBetween(m.dob!, s.now) < 92
        ? 'Baby under 3 months'
        : 'Older child';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c, s = context.store;
    return Screen(
      home: '/f/today',
      tone: ToneName.plain,
      doodles: const [Dood.heart, Dood.cloud],
      title: tr('Get help now'),
      children: [
        Pad(
          child: Row(
            children: [
              Expanded(child: _Dial(hotlines[0], strong: true)),
              gap(12),
              Expanded(child: _Dial(hotlines[1])),
            ],
          ),
        ),
        Section(
          'Go to hospital now if you see any of these',
          top: 28,
          children: [
            gap(8),
            PickRow([
              for (final k in dangerSigns.keys)
                Pick(k, who == k, () => setState(() => who = k)),
            ]),
            gap(8),
            Rows([
              for (final d in dangerSigns[who]!)
                Pad(
                  top: 12,
                  bottom: 12,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Icon(PhFill.warning, size: 22, color: c.danger),
                      ),
                      gap(12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              d.sign,
                              style: T.strong.copyWith(color: c.ink),
                            ),
                            if (d.more.isNotEmpty)
                              Text(
                                d.more,
                                style: T.small.copyWith(color: c.soft),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ], indent: 54),
          ],
        ),
        gap(12),
        const Note(
          'Not on the list, but it feels wrong to you? That is reason enough to go in.',
          tone: ToneName.plain,
          icon: Ph.heart,
        ),
        Section(
          'Other numbers',
          children: [
            Rows([
              for (final h in hotlines.skip(2))
                Item(
                  title: h.name,
                  sub: h.what,
                  trail: Text(
                    h.number,
                    style: T.head.copyWith(color: c.action),
                  ),
                  onTap: () => dial(context, h.number),
                ),
            ]),
          ],
        ),
        Section(
          'Show this at the hospital',
          children: [
            for (final m in s.family.members)
              Item(
                title: m.name,
                sub: [
                  if (m.isPregnant)
                    '${Pregnancy.weeksAt(m.edd!, s.now)} weeks pregnant',
                  m.blood.isEmpty
                      ? 'Blood group not added'
                      : 'Blood group ${m.blood}',
                  m.allergies.isEmpty
                      ? 'No allergies added'
                      : 'Allergic to ${m.allergies.toLowerCase()}',
                ].join(', '),
                go: true,
                onTap: () => context.push('/f/summary/${m.id}'),
              ),
          ],
        ),
      ],
    );
  }
}

class _Dial extends StatelessWidget {
  const _Dial(this.h, {this.strong = false});
  final Hotline h;
  final bool strong;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final ink = strong ? c.ground : c.danger;
    return Semantics(
      button: true,
      label: 'Call ${h.number}, ${h.name}',
      excludeSemantics: true,
      child: Material(
        color: strong ? c.danger : c.dangerTint,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => dial(context, h.number),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(PhFill.phone, color: ink),
                gap(8),
                Text(h.number, style: T.display.copyWith(color: ink)),
                Text(h.name, style: T.strong.copyWith(color: ink)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class RemindersPage extends StatelessWidget {
  const RemindersPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final list = s.reminders.where((r) => r.familyId == s.familyId).toList()
      ..sort((a, b) => a.minutes.compareTo(b.minutes));
    final done = list.where((r) => r.taken.contains(dayKey(s.now))).length;
    final add = Btn('Add a reminder', () => _edit(context), icon: Ph.plus);
    return Screen(
      home: '/f/family',
      tone: ToneName.plain,
      doodles: const [Dood.star, Dood.spark, Dood.heart],
      title: tr('Reminders'),
      lead: 'A daily list to tick off, and what your phone should ring for.',
      width: deskWidth,
      bottom: context.isWide ? null : add,
      children: [
        gap(8),
        Cols([
          if (list.isEmpty)
            const Blank(
              'None yet',
              'Good for iron, calcium or vitamin D drops. Take only what your doctor has advised.',
            )
          else
            Section(
              done == list.length
                  ? 'All done today'
                  : '$done of ${list.length} done today',
              top: 0,
              children: [
                Rows([
                  for (final r in list)
                    ReminderRow(
                      r,
                      trail: IconAct(
                        Ph.pencil,
                        'Change ${r.title}',
                        () => _edit(context, r),
                      ),
                    ),
                ], indent: 70),
                gap(12),
              ],
            ),
          Side(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (context.isWide) Pad(child: add),
                NudgeSwitches([
                  (
                    Nudging.daily,
                    'My daily list',
                    'At the time you set, even without internet',
                  ),
                  (
                    Nudging.visits,
                    'Visits',
                    'The evening before, and one hour before',
                  ),
                  (
                    Nudging.plan,
                    'Vaccines, scans and checks',
                    'When one is due, and once more before it is late',
                  ),
                  if (s.family.members.any((m) => !m.isChild))
                    (
                      Nudging.period,
                      'Period',
                      'Two days before. It never says why on the lock screen',
                    ),
                ], top: context.isWide ? 16 : 22),
              ],
            ),
          ),
        ]),
      ],
    );
  }

  void _edit(BuildContext context, [Reminder? was]) {
    final t = TextEditingController(text: was?.title);
    final s = context.act;
    var at = was == null
        ? const TimeOfDay(hour: 9, minute: 0)
        : TimeOfDay(hour: was.minutes ~/ 60, minute: was.minutes % 60);
    var who = was?.memberId ?? s.member.id;
    String? err;
    sheet(
      context,
      title: was == null ? 'Add a reminder' : 'Change this reminder',
      body: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Labelled(
            'What?',
            Input(
              t,
              label: 'What?',
              hint: 'For example Vitamin D drops',
              error: err,
            ),
          ),
          if (s.family.members.length > 1)
            Labelled(
              'For',
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in s.family.members)
                    Pick(m.name, who == m.id, () => set(() => who = m.id)),
                ],
              ),
            ),
          Labelled(
            'Time',
            Align(
              alignment: Alignment.centerLeft,
              child: Pick(
                When.minutes(at.hour * 60 + at.minute),
                false,
                () async {
                  final x = await showTimePicker(context: ctx, initialTime: at);
                  if (x != null) set(() => at = x);
                },
                icon: Ph.clock,
              ),
            ),
          ),
          Btn(tr('Save'), () {
            if (t.text.trim().isEmpty) {
              set(() => err = 'Write what to remember');
              return;
            }
            final now = Reminder(
              was?.id ?? s.newId('q'),
              s.familyId,
              who,
              t.text.trim(),
              at.hour * 60 + at.minute,
              on: was?.on ?? true,
              taken: was?.taken,
            );
            s.change(() {
              // Looked up, because news from another phone replaces it.
              final i = s.reminders.indexWhere((r) => r.id == now.id);
              i < 0 ? s.reminders.add(now) : s.reminders[i] = now;
            });
            Navigator.pop(ctx);
          }),
          if (was != null) ...[
            gap(8),
            Btn(
              'Remove',
              () {
                Navigator.pop(ctx);
                s.change(() => s.reminders.removeWhere((r) => r.id == was.id));
                say(
                  context,
                  'Removed',
                  undo: 'Undo',
                  onUndo: () => s.change(() => s.reminders.add(was)),
                );
              },
              second: true,
              danger: true,
            ),
          ],
        ],
      ),
    );
  }
}

/// What the phone rings for. Off until someone switches it on.
class NudgeSwitches extends StatelessWidget {
  const NudgeSwitches(this.list, {super.key, this.top = 22});
  final List<(Nudging, String, String)> list;
  final double top;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    return Section(
      'Ring on this phone',
      top: top,
      children: [
        Rows([
          for (final (n, title, sub) in list)
            SwitchListTile(
              contentPadding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              value: s.nudging.contains(n),
              onChanged: (v) async {
                if (!v) {
                  s.change(() => s.nudging.remove(n));
                  return;
                }
                if (Nudges.possible && !await Nudges.it.ask()) {
                  if (context.mounted) {
                    say(
                      context,
                      'Your phone is blocking Bridgr. Allow notifications in its settings.',
                    );
                  }
                  return;
                }
                s.change(() => s.nudging.add(n));
              },
              title: Text(title, style: T.strong.copyWith(color: c.ink)),
              subtitle: Text(sub, style: T.small.copyWith(color: c.soft)),
            ),
        ], indent: 18),
        if (!Nudges.possible)
          Pad(
            top: 8,
            child: Text(
              'A web page cannot ring once it is closed. Your choice is kept, and works in the phone app.',
              style: T.small.copyWith(color: c.faint),
            ),
          ),
      ],
    );
  }
}

/// One inbox page for both sides of a conversation.
class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final fam = s.role == Role.family;
    final threads = <String, Message>{};
    for (final m in s.messages) {
      if ((fam ? m.familyId : m.providerId) !=
          (fam ? s.familyId : s.providerId))
        continue;
      final k = fam ? m.providerId : m.familyId;
      if (threads[k] == null || m.at.isAfter(threads[k]!.at)) threads[k] = m;
    }
    final keys = threads.keys.toList()
      ..sort((a, b) => threads[b]!.at.compareTo(threads[a]!.at));
    return Screen(
      home: fam ? '/f/today' : '/p/today',
      tone: ToneName.care,
      doodles: const [Dood.plane, Dood.cloud, Dood.star],
      title: tr('Messages'),
      children: [
        if (keys.isEmpty)
          Blank(
            'No messages',
            fam
                ? 'Open a provider’s page to ask them something.'
                : 'Families can write to you before and after a visit.',
            action: fam ? 'Find care' : null,
            onAction: fam ? () => context.go('/f/care') : null,
          )
        else
          Rows([
            for (final k in keys)
              Builder(
                builder: (_) {
                  final m = threads[k]!;
                  final name = fam
                      ? (s.provider(k)?.name ?? '')
                      : (s.familyBy(k)?.name ?? '');
                  final fresh = !m.read && m.fromFamily != fam;
                  return Item(
                    lead: fam && s.provider(k) != null
                        ? ProviderFace(s.provider(k)!, size: 56)
                        : ArchPortrait(
                            name: name,
                            tone: c.tone(ToneName.care),
                            size: 56,
                          ),
                    title: name,
                    sub: m.text.length > 70
                        ? '${m.text.substring(0, 68)}…'
                        : m.text,
                    note: When.ago(m.at, s.now),
                    trail: fresh ? const Tag('New', tone: ToneName.care) : null,
                    onTap: () =>
                        context.push(fam ? '/f/chat/$k' : '/p/chat/$k'),
                  );
                },
              ),
          ], indent: 80),
      ],
    );
  }
}

class ChatPage extends StatefulWidget {
  const ChatPage(this.id, {super.key});
  final String id;
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final t = TextEditingController();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _read());
  }

  void _read() {
    if (!mounted) return;
    final s = context.act, fam = s.role == Role.family;
    s.readThread(
      fam ? s.familyId : widget.id,
      fam ? widget.id : s.providerId,
      asFamily: fam,
    );
  }

  @override
  void dispose() {
    t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final fam = s.role == Role.family;
    final f = fam ? s.familyId : widget.id, p = fam ? widget.id : s.providerId;
    final name = fam ? s.provider(p)?.name : s.familyBy(f)?.name;
    if (name == null) return Missing(home: fam ? '/f/messages' : '/p/messages');
    final list = s.thread(f, p).reversed.toList();
    void send() {
      if (t.text.trim().isEmpty) return;
      s.send(f, p, t.text, fromFamily: fam);
      t.clear();
    }

    return Screen(
      home: fam ? '/f/messages' : '/p/messages',
      tone: ToneName.care,
      reverse: true,
      actions: [
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * .52,
          ),
          child: Text(
            name,
            overflow: TextOverflow.ellipsis,
            style: T.head.copyWith(color: Colors.white),
          ),
        ),
        if (fam) ProviderFace(s.provider(p)!, size: 40),
        IconAct(
          Ph.warning,
          'Report or block',
          () => apartSheet(context, f, p),
          round: true,
        ),
      ],
      bottom: s.quiet(f, p)
          ? Row(
              children: [
                Expanded(
                  child: Text(
                    s.blockedBy(f, p, family: fam)
                        ? 'You blocked $name.'
                        : '$name is not taking messages from you.',
                    style: T.body.copyWith(color: c.soft),
                  ),
                ),
                if (s.blockedBy(f, p, family: fam))
                  Quiet(
                    'Unblock',
                    () => context.act.setBlock(f, p, false, family: fam),
                  ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Input(
                    t,
                    label: 'Message',
                    hint: 'Write a message',
                    onDone: (_) => send(),
                  ),
                ),
                gap(8),
                IconAct(PhFill.paperPlaneRight, 'Send', send),
              ],
            ),
      children: [
        gap(8),
        for (final m in list)
          Align(
            alignment: m.fromFamily == fam
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 440),
              margin: EdgeInsets.fromLTRB(
                m.fromFamily == fam ? 56 : gutter,
                4,
                m.fromFamily == fam ? gutter : 56,
                4,
              ),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              decoration: BoxDecoration(
                color: m.fromFamily == fam ? c.plain.bold : c.surface,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(m.fromFamily == fam ? 16 : 3),
                  bottomRight: Radius.circular(m.fromFamily == fam ? 3 : 16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.text, style: T.body.copyWith(color: c.ink)),
                  Text(
                    When.ago(m.at, s.now),
                    style: T.small.copyWith(fontSize: T.least, color: c.faint),
                  ),
                ],
              ),
            ),
          ),
        if (fam)
          const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Note(
              'Messages are not for emergencies. If it cannot wait, call 108 or go in.',
              tone: ToneName.alert,
              icon: Ph.warning,
            ),
          ),
      ],
    );
  }
}

class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key});
  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  late final Set<Alert> fresh;
  @override
  void initState() {
    super.initState();
    final s = context.act;
    fresh = s.myAlerts.where((a) => !a.read).toSet();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (fresh.isEmpty) return;
      s.change(() {
        for (final a in fresh) {
          a.read = true;
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final list = s.myAlerts.toList();
    return Screen(
      home: switch (s.role) {
        Role.family => '/f/today',
        Role.ops => '/o/overview',
        _ => '/p/today',
      },
      tone: ToneName.plain,
      doodles: const [Dood.spark, Dood.star, Dood.cloud],
      title: 'Alerts',
      children: [
        const NewsOffer(),
        if (list.isEmpty)
          Blank('All quiet', switch (s.role) {
            Role.family =>
              'Replies, reports and changes to bookings show up here.',
            Role.ops => 'New requests, questions and refunds show up here.',
            _ => 'New bookings, messages and changes show up here.',
          })
        else
          Rows([
            for (final a in list)
              Item(
                title: a.title,
                sub: a.body,
                note: When.ago(a.at, s.now),
                trail: fresh.contains(a)
                    ? const Tag('New', tone: ToneName.plain)
                    : null,
                go: true,
                onTap: () =>
                    a.route.endsWith('/f/journey') || a.route == '/p/practice'
                    ? context.go(a.route)
                    : context.push(a.route),
              ),
          ]),
      ],
    );
  }
}
