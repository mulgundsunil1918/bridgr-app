import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/content.dart';
import '../domain/desk.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import 'guard.dart';
import 'shared.dart';

/// The other side of a conversation, seen from whoever is using the app.
class _Other {
  _Other(this.s, this.id);
  final Store s;
  final String id;
  bool get fam => s.role == Role.family;
  String get f => fam ? s.familyId : id;
  String get p => fam ? id : s.providerId;
  Provider? get provider => fam ? s.provider(id) : null;
  String? get name => fam ? provider?.name : s.familyBy(id)?.name;
  String get about =>
      fam ? needOf(provider!.specialty).say : (s.familyBy(id)?.city ?? '');
  List<Message> get said => s.thread(f, p);

  /// The next visit the two of them have together.
  Booking? get next =>
      (s.bookings
              .where(
                (b) =>
                    b.familyId == f &&
                    b.providerId == p &&
                    b.status.isOpen &&
                    b.end.isAfter(s.now),
              )
              .toList()
            ..sort((a, b) => a.start.compareTo(b.start)))
          .firstOrNull;

  Widget face(BuildContext context, double size) => provider != null
      ? ProviderFace(provider!, size: size)
      : ArchPortrait(
          name: name ?? '',
          tone: context.c.tone(ToneName.care),
          size: size,
        );
}

/// Everyone written to so far, newest first.
List<_Other> _threads(Store s) {
  final fam = s.role == Role.family;
  final last = <String, DateTime>{};
  for (final m in s.messages) {
    if ((fam ? m.familyId : m.providerId) !=
        (fam ? s.familyId : s.providerId)) {
      continue;
    }
    final k = fam ? m.providerId : m.familyId;
    if (last[k] == null || m.at.isAfter(last[k]!)) last[k] = m.at;
  }
  final keys = last.keys.toList()..sort((a, b) => last[b]!.compareTo(last[a]!));
  return [
    for (final k in keys)
      if (_Other(s, k) case final o when o.name != null) o,
  ];
}

/// People already met or booked who have not been written to yet.
List<_Other> _others(Store s, List<_Other> threads) {
  final fam = s.role == Role.family;
  final had = {for (final o in threads) o.id};
  final list = s.bookings.toList()..sort((a, b) => b.start.compareTo(a.start));
  final ids = {
    for (final b in list)
      if ((fam ? b.familyId : b.providerId) ==
              (fam ? s.familyId : s.providerId) &&
          b.status != BookingStatus.declined)
        fam ? b.providerId : b.familyId,
    if (fam) ...s.family.saved,
  }.difference(had);
  return [
    for (final id in ids)
      if (_Other(s, id) case final o
          when o.name != null &&
              !s.quiet(o.f, o.p) &&
              (o.provider?.isLive ?? true))
        o,
  ];
}

/// The inbox for both sides. On a desktop the list and the conversation stand
/// side by side on one card.
class MessagesPage extends StatefulWidget {
  const MessagesPage({super.key, this.open});
  final String? open;
  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  late String? open = widget.open;
  final find = TextEditingController();
  @override
  void dispose() {
    find.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final fam = s.role == Role.family, wide = context.isWide;
    final threads = _threads(s), others = _others(s, threads);
    final base = fam ? '/f' : '/p';
    final q = find.text.trim().toLowerCase();
    bool hit(_Other o) => q.isEmpty || o.name!.toLowerCase().contains(q);
    final had = threads.where(hit).toList();
    // The whole list would bury the conversations; a search reaches the rest.
    final more = others.where(hit).take(q.isEmpty ? 5 : 20).toList();
    final now = wide ? (open ?? threads.firstOrNull?.id) : null;
    void to(String id) =>
        wide ? setState(() => open = id) : context.push('$base/chat/$id');

    final search = threads.length + others.length > 6
        ? Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: Input(
              find,
              label: 'Search by name',
              hint: 'Search by name',
              onChanged: (_) => setState(() {}),
            ),
          )
        : null;
    final rows = [
      for (final o in had) _Thread(o, on: o.id == now, () => to(o.id)),
    ];
    final fresh = [
      for (final o in more)
        Item(
          lead: o.face(context, 48),
          title: o.name!,
          sub: o.about,
          go: true,
          onTap: () => to(o.id),
        ),
      if (fam && q.isEmpty)
        Item(
          lead: const SizedBox(
            width: 42,
            child: Center(child: Glyph(Ph.magnifyingGlass)),
          ),
          title: threads.isEmpty && others.isEmpty
              ? 'Find someone'
              : 'Find someone else',
          sub: 'Doctors, nurses, labs and more',
          go: true,
          onTap: () => context.go('/f/care'),
        ),
    ];
    final nobody = q.isNotEmpty && rows.isEmpty && more.isEmpty
        ? Pad(
            top: 16,
            child: Text(
              'No one by that name here.',
              style: T.body.copyWith(color: c.soft),
            ),
          )
        : null;
    final empty = Blank(
      'No messages yet',
      fam
          ? 'Ask before or after a visit. Replies come here.'
          : 'Families can write to you before and after a visit.',
      doodle: Dood.plane,
    );
    final title = fam ? 'Write to someone' : 'Write to a family';

    if (wide) {
      final o = now == null ? null : _Other(s, now);
      return Screen(
        home: fam ? '/f/today' : '/p/today',
        width: deskWidth,
        tone: ToneName.care,
        doodles: const [Dood.plane],
        title: tr('Messages'),
        fill: Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: c.surface, borderRadius: R.all),
          child: Material(
            color: Colors.transparent,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 340,
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: 16),
                    children: [
                      ?search,
                      ...rows,
                      if (fresh.isNotEmpty) ...[
                        Pad(
                          top: 20,
                          bottom: 4,
                          child: Text(
                            title,
                            style: T.head.copyWith(color: c.ink),
                          ),
                        ),
                        ...fresh,
                      ],
                      ?nobody,
                    ],
                  ),
                ),
                VerticalDivider(width: 1, thickness: 1, color: c.line),
                Expanded(
                  child: o?.name == null
                      ? Center(child: SingleChildScrollView(child: empty))
                      : _Talk(o!.id, card: true, key: ValueKey(o.id)),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Screen(
      home: fam ? '/f/today' : '/p/today',
      tone: ToneName.care,
      doodles: const [Dood.plane, Dood.cloud, Dood.star],
      title: tr('Messages'),
      children: [
        ?search,
        if (threads.isEmpty) empty,
        gap(8),
        Rows(rows, indent: 84),
        if (fresh.isNotEmpty)
          Section(title, children: [Rows(fresh, indent: 78)]),
        ?nobody,
      ],
    );
  }
}

/// One conversation in the list: who, when, and the last thing said.
class _Thread extends StatelessWidget {
  const _Thread(this.o, this.onTap, {required this.on});
  final _Other o;
  final VoidCallback onTap;
  final bool on;
  @override
  Widget build(BuildContext context) {
    final c = context.c, now = o.s.now;
    final said = o.said, last = said.last;
    final n = said.where((m) => !m.read && m.fromFamily != o.fam).length;
    return Semantics(
      button: true,
      selected: on,
      child: Material(
        color: on ? c.band : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                o.face(context, 56),
                gap(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              o.name!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: T.strong.copyWith(color: c.ink),
                            ),
                          ),
                          gap(8),
                          Text(
                            _day(last.at, now) == 'Today'
                                ? When.time(last.at)
                                : When.near(last.at, now),
                            style: T.small.copyWith(color: c.soft),
                          ),
                        ],
                      ),
                      gap(2),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              last.fromFamily == o.fam
                                  ? 'You: ${last.text}'
                                  : last.text,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: T.small.copyWith(
                                color: n > 0 ? c.ink : c.soft,
                                fontWeight: n > 0 ? FontWeight.w600 : null,
                              ),
                            ),
                          ),
                          if (n > 0) ...[
                            gap(12),
                            Badge(
                              backgroundColor: c.action,
                              textColor: c.onAction,
                              label: Semantics(
                                label: '$n new',
                                excludeSemantics: true,
                                child: Text(
                                  '$n',
                                  textScaler: TextScaler.noScaling,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _day(DateTime d, DateTime now) => When.near(d, now);

/// One conversation: a page of its own on a phone, beside the list on a
/// desktop.
class ChatPage extends StatelessWidget {
  const ChatPage(this.id, {super.key});
  final String id;

  /// Opens the chat with words ready to change or send. Nothing is sent by
  /// itself, and something half written already is kept.
  static void write(BuildContext context, String id, String words) {
    final s = context.act;
    _TalkState._drafts.putIfAbsent(
      _TalkState._keyOf(_Other(s, id)),
      () => words,
    );
    context.push(s.role == Role.family ? '/f/chat/$id' : '/p/chat/$id');
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, o = _Other(s, id);
    final home = o.fam ? '/f/messages' : '/p/messages';
    if (o.name == null) return Missing(home: home);
    if (context.isWide) return MessagesPage(open: id);
    return Screen(
      home: home,
      tone: ToneName.care,
      who: _Who(o),
      actions: [_Report(o, round: true)],
      fill: _Talk(id),
    );
  }
}

/// Face, name and what they do. Opens their page.
class _Who extends StatelessWidget {
  const _Who(this.o, {this.card = false});
  final _Other o;
  final bool card;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: R.all,
        onTap: () {
          final b = o.s.bookings
              .where((b) => b.familyId == o.f && b.providerId == o.p)
              .lastOrNull;
          if (o.fam) {
            context.push('/f/provider/${o.id}');
          } else if (b != null) {
            context.push('/p/patient/${b.memberId}');
          } else {
            say(context, 'No visits with this family yet.');
          }
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                o.face(context, 40),
                gap(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        o.name!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: T.strong.copyWith(color: c.ink),
                      ),
                      Text(
                        o.about,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: T.small.copyWith(color: c.soft),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Report extends StatelessWidget {
  const _Report(this.o, {this.round = false});
  final _Other o;
  final bool round;
  @override
  Widget build(BuildContext context) => IconAct(
    Ph.warning,
    'Report or block',
    () => apartSheet(context, o.f, o.p),
    round: round,
  );
}

/// What was said, and the place to write.
class _Talk extends StatefulWidget {
  const _Talk(this.id, {super.key, this.card = false});
  final String id;

  /// Beside the list on a desktop, where it carries its own heading.
  final bool card;
  @override
  State<_Talk> createState() => _TalkState();
}

class _TalkState extends State<_Talk> {
  /// Half-written messages, kept while the app is open. The key names both
  /// sides, so nobody meets someone else's words.
  static final _drafts = <String, String>{};
  static String _keyOf(_Other o) => '${o.fam} ${o.f} ${o.p}';
  final t = TextEditingController();
  final focus = FocusNode();
  late final String key;
  @override
  void initState() {
    super.initState();
    final o = _Other(context.act, widget.id);
    key = _keyOf(o);
    t.text = _drafts[key] ?? '';
    t.addListener(_wrote);
  }

  void _wrote() {
    t.text.isEmpty ? _drafts.remove(key) : _drafts[key] = t.text;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    t.dispose();
    focus.dispose();
    super.dispose();
  }

  /// Only what is on screen counts as read, not a page under another one.
  void _read() {
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final o = _Other(context.act, widget.id);
    o.s.readThread(o.f, o.p, asFamily: o.fam);
  }

  void _send() {
    if (t.text.trim().isEmpty) return;
    final o = _Other(context.act, widget.id);
    o.s.send(o.f, o.p, t.text, fromFamily: o.fam);
    t.clear();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final o = _Other(s, widget.id), fam = o.fam;
    final said = o.said, now = s.now;
    if (said.any((m) => !m.read && m.fromFamily != fam)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _read());
    }
    final typing = View.of(context).viewInsets.bottom > 0;
    final next = o.next, quiet = s.quiet(o.f, o.p);
    final strip = next != null
        ? Item(
            lead: const Glyph(Ph.calendarCheck),
            title: next.what,
            sub: When.both(next.start, now),
            go: true,
            onTap: () => context.push(
              fam ? '/f/booking/${next.id}' : '/p/booking/${next.id}',
            ),
          )
        : fam &&
              !quiet &&
              o.provider!.services.isNotEmpty &&
              cannotBook(s, o.provider!) == null
        ? Item(
            lead: const Glyph(Ph.calendarCheck),
            title: 'Book a visit',
            sub: 'Nothing planned yet',
            go: true,
            onTap: () => context.push('/f/book/${o.id}'),
          )
        : null;
    final line = BorderSide(color: c.line);
    final shop = s.provider(o.p)?.kind == ProviderKind.shop;
    // Offered to start with, then only when an answer is waited for.
    final start = t.text.isEmpty && !quiet
        ? (fam
              ? (said.isNotEmpty
                    ? const <String>[]
                    : shop
                    ? _shopAsks
                    : _asks)
              : (said.isEmpty || !said.last.fromFamily
                    ? const <String>[]
                    : shop
                    ? _shopAnswers
                    : _answers))
        : const <String>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.card)
          Container(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
            decoration: BoxDecoration(border: Border(bottom: line)),
            child: Row(
              children: [
                Expanded(child: _Who(o, card: true)),
                _Report(o),
              ],
            ),
          ),
        if (strip != null && !typing)
          widget.card
              ? DecoratedBox(
                  decoration: BoxDecoration(border: Border(bottom: line)),
                  child: strip,
                )
              : Tile(pad: 0, child: strip),
        Expanded(
          child: said.isEmpty
              ? Center(
                  child: SingleChildScrollView(
                    child: Blank(
                      'Say hello',
                      fam
                          ? '${o.name} reads this and answers when they are free.'
                          : 'The family sees this in their messages.',
                      doodle: Dood.plane,
                    ),
                  ),
                )
              : ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  itemCount: said.length,
                  itemBuilder: (_, i) =>
                      _said(context, said, said.length - 1 - i, fam, now),
                ),
        ),
        Container(
          decoration: BoxDecoration(
            color: c.surface,
            border: Border(top: line),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(gutter, 8, 8, 8),
              child: quiet
                  ? _Shut(o)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (start.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  for (final x in start)
                                    Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: Pick(x, false, () {
                                        t.value = TextEditingValue(
                                          text: x,
                                          selection: TextSelection.collapsed(
                                            offset: x.length,
                                          ),
                                        );
                                        focus.requestFocus();
                                      }),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Input(
                                t,
                                node: focus,
                                grow: true,
                                label: 'Message',
                                hint: 'Write a message',
                                onDone: (_) {
                                  _send();
                                  focus.requestFocus();
                                },
                              ),
                            ),
                            gap(4),
                            IconAct(
                              PhFill.paperPlaneRight,
                              'Send',
                              t.text.trim().isEmpty ? null : _send,
                            ),
                          ],
                        ),
                        if (fam)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              'Not for emergencies. If it cannot wait, call 108 or go in.',
                              style: T.small.copyWith(color: c.danger),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }

  static const _shopAnswers = [
    'It goes out today.',
    'It is on its way.',
    'Yes, please send it back unopened.',
  ];
  static const _shopAsks = [
    'When will my order arrive?',
    'I want to return something.',
    'Is this still available?',
  ];
  static const _asks = [
    'I have a question before our visit.',
    'Can I change my visit time?',
    'What should I bring?',
    'I have a question about my report.',
  ];
  static const _answers = [
    'Please book a visit so I can check.',
    'I will reply in detail this evening.',
    'Please go to the hospital now.',
  ];

  Widget _said(
    BuildContext context,
    List<Message> said,
    int i,
    bool fam,
    DateTime now,
  ) {
    final c = context.c, m = said[i], mine = m.fromFamily == fam;
    final day = _day(m.at, now);
    final before = i == 0 ? null : said[i - 1];
    final after = i == said.length - 1 ? null : said[i + 1];
    final first = before == null || _day(before.at, now) != day;
    // A run of messages from one person reads as one.
    final ends =
        after == null ||
        after.fromFamily != m.fromFamily ||
        _day(after.at, now) != day;
    const tail = Radius.circular(2), round = Radius.circular(R.md);
    return Column(
      crossAxisAlignment: mine
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        if (first)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(day, style: T.small.copyWith(color: c.soft)),
            ),
          ),
        Container(
          constraints: const BoxConstraints(maxWidth: 440),
          margin: EdgeInsets.fromLTRB(
            mine ? 56 : gutter,
            0,
            mine ? gutter : 56,
            ends ? 12 : 4,
          ),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          decoration: BoxDecoration(
            color: mine
                ? c.tone(ToneName.care).bold
                : (widget.card ? c.ground : c.surface),
            borderRadius: BorderRadius.only(
              topLeft: round,
              topRight: round,
              bottomLeft: mine || !ends ? round : tail,
              bottomRight: mine && ends ? tail : round,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(m.text, style: T.body.copyWith(color: c.ink)),
              gap(2),
              Text(
                [
                  When.time(m.at),
                  if (mine && after == null) m.read ? 'Seen' : 'Sent',
                ].join(', '),
                style: T.small.copyWith(color: mine ? c.ink : c.soft),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// In place of the writing line when one side has blocked the other.
class _Shut extends StatelessWidget {
  const _Shut(this.o);
  final _Other o;
  @override
  Widget build(BuildContext context) {
    final by = o.s.blockedBy(o.f, o.p, family: o.fam);
    return Row(
      children: [
        Expanded(
          child: Text(
            by
                ? 'You blocked ${o.name}.'
                : '${o.name} is not taking messages from you.',
            style: T.body.copyWith(color: context.c.soft),
          ),
        ),
        if (by)
          Quiet(
            'Unblock',
            () => context.act.setBlock(o.f, o.p, false, family: o.fam),
          ),
      ],
    );
  }
}
