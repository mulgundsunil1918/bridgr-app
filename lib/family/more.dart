import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app/account.dart';
import '../app/nudges.dart';
import '../app/privacy.dart';
import '../app/scope.dart';
import '../cloud/live.dart';
import '../app/shell.dart';
import '../design/kit.dart';
import '../domain/content.dart';
import '../domain/cycle.dart';
import '../domain/models.dart';
import '../domain/nudge.dart';
import '../domain/pregnancy.dart';
import '../domain/store.dart';
import 'shared.dart';
import 'today.dart';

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

  static Future<void> call(BuildContext context, String n) async {
    bool ok;
    try {
      ok = await launchUrl(Uri(scheme: 'tel', path: n));
    } catch (_) {
      ok = false;
    }
    if (!ok && context.mounted) say(context, 'Dial $n from any phone.');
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
            gap(6),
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
                  onTap: () => call(context, h.number),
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
          onTap: () => _HelpPageState.call(context, h.number),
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
    final s = context.store, c = context.c;
    final list = s.reminders.where((r) => r.familyId == s.familyId).toList()
      ..sort((a, b) => a.minutes.compareTo(b.minutes));
    return Screen(
      home: '/f/family',
      tone: ToneName.plain,
      doodles: const [Dood.star, Dood.spark, Dood.heart],
      title: tr('Reminders'),
      lead: 'A daily list to tick off, and what your phone should ring for.',
      bottom: Btn('Add a reminder', () => _add(context), icon: Ph.plus),
      children: [
        if (list.isEmpty)
          const Blank(
            'None yet',
            'Good for iron, calcium or vitamin D drops. Take only what your doctor has advised.',
          )
        else
          Rows([
            for (final r in list)
              ReminderRow(
                r,
                trail: IconAct(Ph.trash, 'Remove', () {
                  s.change(() => s.reminders.remove(r));
                  say(
                    context,
                    'Removed',
                    undo: 'Undo',
                    onUndo: () => s.change(() => s.reminders.add(r)),
                  );
                }),
              ),
          ], indent: 64),
        if (list.isNotEmpty)
          Pad(
            top: 16,
            child: Text(
              '${list.where((r) => r.taken.contains(dayKey(s.now))).length} of ${list.length} done today',
              style: T.small.copyWith(color: c.soft),
            ),
          ),
        NudgeSwitches([
          (
            Nudging.daily,
            'My daily list',
            'At the time you set, even without internet',
          ),
          (Nudging.visits, 'Visits', 'The evening before, and one hour before'),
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
        ]),
      ],
    );
  }

  void _add(BuildContext context) {
    final t = TextEditingController();
    final s = context.act;
    var at = const TimeOfDay(hour: 9, minute: 0);
    var who = s.member.id;
    String? err;
    sheet(
      context,
      title: 'Add a reminder',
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
            s.change(
              () => s.reminders.add(
                Reminder(
                  s.newId('q'),
                  s.familyId,
                  who,
                  t.text.trim(),
                  at.hour * 60 + at.minute,
                ),
              ),
            );
            Navigator.pop(ctx);
          }),
        ],
      ),
    );
  }
}

/// What the phone rings for. Off until someone switches it on.
class NudgeSwitches extends StatelessWidget {
  const NudgeSwitches(this.list, {super.key});
  final List<(Nudging, String, String)> list;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    return Section(
      'Ring on this phone',
      top: 22,
      children: [
        Rows([
          for (final (n, title, sub) in list)
            SwitchListTile(
              contentPadding: const EdgeInsets.fromLTRB(18, 4, 14, 4),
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
            top: 10,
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
            maxWidth: MediaQuery.sizeOf(context).width * .6,
          ),
          child: Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Text(
              name,
              overflow: TextOverflow.ellipsis,
              style: T.head.copyWith(color: c.ink),
            ),
          ),
        ),
        if (fam) ProviderFace(s.provider(p)!, size: 46),
      ],
      bottom: Row(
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
                5,
                m.fromFamily == fam ? gutter : 56,
                5,
              ),
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 9),
              decoration: BoxDecoration(
                color: m.fromFamily == fam ? c.blueBold : c.surface,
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
                    style: T.small.copyWith(fontSize: 12, color: c.faint),
                  ),
                ],
              ),
            ),
          ),
        if (fam)
          const Padding(
            padding: EdgeInsets.only(bottom: 14),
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
      home: s.role == Role.family ? '/f/today' : '/p/today',
      tone: ToneName.plain,
      doodles: const [Dood.spark, Dood.star, Dood.cloud],
      title: 'Alerts',
      children: [
        if (list.isEmpty)
          const Blank(
            'All quiet',
            'Replies, reports and changes to bookings show up here.',
          )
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

/// Six sizes, each shown as it is.
class TextSizePick extends StatelessWidget {
  const TextSizePick({super.key});
  static const names = [
    'Smallest',
    'Small',
    'Normal',
    'Large',
    'Larger',
    'Largest',
  ];
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (final (i, k) in textSizes.indexed) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: Semantics(
                  button: true,
                  selected: s.textSize == i,
                  label: '${names[i]} text',
                  excludeSemantics: true,
                  child: Material(
                    color: s.textSize == i ? c.ink : c.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: s.textSize == i ? c.ink : c.line,
                        width: 1.2,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: ValueKey('text-$i'),
                      onTap: () =>
                          context.act.change(() => context.act.textSize = i),
                      child: SizedBox(
                        height: 48,
                        child: Center(
                          child: Text(
                            'A',
                            textScaler: TextScaler.noScaling,
                            style: T.strong.copyWith(
                              fontSize: 17 * k,
                              color: s.textSize == i ? c.surface : c.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        gap(8),
        Text(
          '${names[s.textSize]}. Words look like this.',
          style: T.body.copyWith(color: c.soft),
        ),
      ],
    );
  }
}

class ShadePick extends StatelessWidget {
  const ShadePick({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (id, name, icon) in [
          ('light', 'Light', Ph.sun),
          ('dark', 'Dark', Ph.moon),
          ('auto', 'Same as phone', null),
        ])
          Pick(
            name,
            s.shade == id,
            () => context.act.change(() => context.act.shade = id),
            icon: icon,
          ),
      ],
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final fam = s.role == Role.family;
    return Screen(
      home: fam ? '/f/family' : '/p/practice',
      tone: ToneName.plain,
      doodles: const [Dood.star, Dood.moon, Dood.sun],
      title: tr('Settings'),
      children: [
        Pad(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Labelled(
                'Language',
                LangPick(),
                help:
                    'Menus and headings change. Medical wording stays in English until it has been checked by clinicians in each language.',
              ),
              const Labelled('Text size', TextSizePick()),
              const Labelled(
                'Colours',
                ShadePick(),
                help: 'Dark is easier on the eyes for night feeds.',
              ),
            ],
          ),
        ),
        if (fam)
          Section(
            'Privacy',
            children: [
              Rows([
                Item(
                  title: 'Who can see records',
                  go: true,
                  onTap: () => context.push('/f/sharing'),
                ),
                Item(
                  title: 'Where your data is',
                  sub: s.live
                      ? 'In your account on Bridgr’s server. A provider sees a person only while you share them. The Bridgr team cannot open health details.'
                      : 'On this device only. Nothing is sent to a server in this preview.',
                ),
                Item(
                  title: 'Privacy policy',
                  sub: 'What is kept, who sees it, your rights',
                  go: true,
                  onTap: () => context.push('/privacy'),
                ),
                Item(
                  title: 'Get a copy of my data',
                  sub: 'Everything about your family, as text',
                  go: true,
                  onTap: () => copyMyData(context),
                ),
              ]),
            ],
          ),
        if (!fam)
          Rows([
            Item(
              title: 'Privacy policy',
              go: true,
              onTap: () => context.push('/privacy'),
            ),
          ]),
        if (s.role == Role.provider)
          const NudgeSwitches([
            (
              Nudging.visits,
              'Before each visit',
              '30 minutes before. It never names the patient',
            ),
          ]),
        gap(20),
        Pad(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Btn('Switch workspace', () {
                context.act.leave();
                context.go('/');
              }, second: true),
              gap(10),
              if (s is LiveStore) ...[
                Btn('Sign out', () async {
                  if (await s.signOut() && context.mounted) context.go('/');
                }, second: true),
                gap(10),
                Btn(
                  'Delete my account',
                  () => eraseSheet(context),
                  second: true,
                  danger: true,
                ),
                gap(12),
                Text(
                  'Signed in as ${s.cloud.email ?? ''}',
                  style: T.small.copyWith(color: c.faint),
                ),
              ] else
                Btn('Reset the preview', () async {
                  if (await confirm(
                        context,
                        title: 'Reset the preview?',
                        text:
                            'Everything goes back to the original sample data. Anything you added is removed.',
                        yes: 'Reset',
                        danger: true,
                      ) &&
                      context.mounted) {
                    context.act.reset();
                    context.go('/');
                  }
                }, second: true),
              if (fam && !s.live) ...[
                gap(10),
                Btn(
                  'Erase my family',
                  () async {
                    if (await confirm(
                          context,
                          title: 'Erase everything about your family?',
                          text:
                              'People, records, bookings, messages and orders are deleted from this device. This cannot be undone.',
                          yes: 'Erase everything',
                          danger: true,
                        ) &&
                        context.mounted) {
                      final s = context.act;
                      context.go('/');
                      s.eraseFamily(s.familyId);
                    }
                  },
                  second: true,
                  danger: true,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class SupportPage extends StatefulWidget {
  const SupportPage({super.key});
  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  final t = TextEditingController();
  @override
  void dispose() {
    t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final mine = s.tickets.where((x) => x.from == s.who).toList();
    return Screen(
      home: s.role == Role.family ? '/f/family' : '/p/practice',
      tone: ToneName.plain,
      doodles: const [Dood.plane, Dood.heart, Dood.star],
      title: 'Ask Bridgr',
      lead:
          'About a booking, a payment, an order or the app. For health questions, message your provider.',
      children: [
        Pad(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Input(
                t,
                label: 'Your question',
                lines: 3,
                hint: 'What happened?',
                onChanged: (_) => setState(() {}),
              ),
              gap(12),
              Btn(
                'Send',
                t.text.trim().length < 5
                    ? null
                    : () {
                        context.act.ask(t.text);
                        t.clear();
                        say(context, 'Sent. The answer will appear here.');
                      },
              ),
            ],
          ),
        ),
        if (mine.isNotEmpty)
          Section(
            'Your questions',
            children: [
              Rows([
                for (final x in mine)
                  Pad(
                    top: 14,
                    bottom: 14,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(x.text, style: T.strong.copyWith(color: c.ink)),
                        gap(3),
                        Text(
                          x.reply.isEmpty ? 'Waiting for a reply' : x.reply,
                          style: T.body.copyWith(
                            color: x.reply.isEmpty ? c.faint : c.soft,
                          ),
                        ),
                      ],
                    ),
                  ),
              ]),
            ],
          ),
      ],
    );
  }
}
