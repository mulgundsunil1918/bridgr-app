import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' show ReadContext, WatchContext;

import '../cloud/cloud.dart';
import '../cloud/live.dart';
import '../design/kit.dart';
import '../domain/desk.dart';
import '../domain/models.dart';
import '../domain/nudge.dart';
import '../domain/store.dart';
import '../domain/team.dart';
import '../family/more.dart';
import '../family/profiles.dart';
import '../family/shared.dart';
import '../ops/support.dart' show TalkLine;
import 'account.dart';
import 'colours.dart';
import 'info.dart';
import 'lock.dart';
import 'nudges.dart';
import 'news.dart';
import 'place.dart';
import 'privacy.dart';
import 'scope.dart';
import 'shell.dart';
import 'welcome.dart';

String homeOf(Store s, String fam, String pro) => switch (s.role) {
  Role.provider => pro,
  Role.ops => '/o/overview',
  _ => fam,
};
String _side(Store s) => switch (s.role) {
  Role.provider => '/p',
  Role.ops => '/o',
  _ => '/f',
};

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
    final s = context.store, c = context.c, lock = context.watch<AppLock>();
    final fam = s.role == Role.family, team = s.role == Role.ops;
    final pro = s.role == Role.provider ? s.me : null;
    final at = _side(s);
    void to(String x) => context.push(x);
    Item row(IconData i, String title, String sub, String at) => Item(
      lead: Glyph(i),
      title: title,
      sub: sub,
      go: true,
      onTap: () => to(at),
    );
    Widget toggle(String key, String title, String sub) => SwitchListTile(
      contentPadding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      value: s.picks[key] != null,
      onChanged: (v) => context.act.pickFor(key, v ? '1' : null),
      title: Text(title, style: T.strong.copyWith(color: c.ink)),
      subtitle: Text(sub, style: T.small.copyWith(color: c.soft)),
    );
    final blocked = fam || pro != null ? blockedList(s).length : 0;
    return Screen(
      home: homeOf(s, '/f/family', '/p/practice'),
      tone: ToneName.plain,
      doodles: const [Dood.star, Dood.moon, Dood.sun],
      title: tr('Settings'),
      children: [
        Rows([
          if (fam)
            Item(
              lead: const Glyph(Ph.usersThree),
              title: s.family.name,
              sub: [
                if (s.family.phone.isNotEmpty) '+91 ${s.family.phone}',
                s.family.city,
              ].where((x) => x.isNotEmpty).join(', '),
              note: 'Name, phone, address and city',
              go: true,
              onTap: () => to('/f/contact'),
            )
          else if (pro != null)
            Item(
              lead: ProviderFace(pro, size: 48),
              title: pro.name,
              sub: 'Your listing, papers and payment details',
              go: true,
              onTap: () => to('/p/profile'),
            )
          else
            Item(
              lead: const Glyph(Ph.identificationCard),
              title: s.self.name,
              sub: s.self.role.label,
              note: 'Your role and teams',
              go: true,
              onTap: () => to('/o/staff/${s.staffId}'),
            ),
          if (fam) ...[
            row(
              Ph.usersThree,
              'Mother and children',
              '${count(s.family.members.length, 'profile')}. Add, change, move or remove',
              '/f/profiles',
            ),
            Item(
              lead: const Glyph(Ph.camera),
              title: 'Profile photos',
              sub: switch (s.family.members
                  .where((m) => m.photo != '')
                  .length) {
                0 => 'Add a photo of each person',
                final n =>
                  '$n of ${s.family.members.length} added. Tap to change',
              },
              go: true,
              onTap: () => photosSheet(context),
            ),
            row(
              Ph.heart,
              'Partner and grandparents',
              s.live
                  ? 'Invite someone to share this family'
                  : 'Who may call or book for you',
              '/f/family',
            ),
          ],
        ], indent: 78),
        Section(
          'Alerts and reminders',
          children: [
            Rows([
              if (fam)
                row(
                  Ph.bellRinging,
                  'Reminders',
                  s.nudging.isEmpty
                      ? 'Nothing rings on this phone yet'
                      : '${count(s.nudging.length, 'kind')} switched on',
                  '/f/reminders',
                ),
              row(
                Ph.bell,
                'Alerts',
                'Everything Bridgr told you',
                '$at/alerts',
              ),
            ], indent: 78),
            const NewsSwitch(),
          ],
        ),
        if (fam)
          Section(
            'Your child’s vaccines',
            children: [
              Pad(
                child: Labelled(
                  'Which schedule?',
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (gov, name) in const [
                        (false, 'IAP, 2025'),
                        (true, 'Government (NIS)'),
                      ])
                        Pick(
                          name,
                          s.family.governmentSchedule == gov,
                          () => context.act.change(
                            () => context.act.family.governmentSchedule = gov,
                          ),
                        ),
                    ],
                  ),
                  help: 'The IAP list is what most private doctors use.',
                ),
              ),
              Rows([
                row(
                  Ph.wallet,
                  'Vaccine prices',
                  'Your brands, and the clinic’s fee',
                  '/f/prices',
                ),
              ], indent: 78),
            ],
          ),
        if (fam)
          Section(
            'Visits, orders and money',
            children: [
              Rows([
                row(
                  Ph.calendarCheck,
                  'Bookings',
                  'Change, cancel or book again',
                  '/f/bookings',
                ),
                row(Ph.package, 'Orders', 'What you bought', '/f/orders'),
                row(
                  Ph.wallet,
                  'Money for the birth',
                  'What to keep ready',
                  '/f/money',
                ),
              ], indent: 78),
            ],
          ),
        if (pro != null)
          Section(
            'Your work',
            children: [
              Rows([
                if (pro.kind != ProviderKind.shop &&
                    pro.kind != ProviderKind.clinic) ...[
                  row(
                    Ph.listBullets,
                    pro.kind == ProviderKind.lab
                        ? 'Tests and prices'
                        : 'Services and prices',
                    count(pro.services.length, 'service'),
                    '/p/services',
                  ),
                  row(
                    Ph.clock,
                    'Working hours and leave',
                    'When families can book you',
                    '/p/hours',
                  ),
                ],
                if (pro.kind == ProviderKind.clinic)
                  row(Ph.usersThree, 'Team', 'Who works here', '/p/team'),
                row(
                  Ph.identificationCard,
                  'Papers',
                  'Certificates for ${pro.name}',
                  '/p/papers',
                ),
                if (pro.kind != ProviderKind.shop)
                  row(
                    Ph.star,
                    'Reviews',
                    'What families say, and your replies',
                    '/p/reviews',
                  ),
                Item(
                  lead: const Glyph(Ph.wallet),
                  title: 'Earnings and bills',
                  sub: 'What came in, and Bridgr’s share',
                  go: true,
                  onTap: () => context.go('/p/earnings'),
                ),
              ], indent: 78),
            ],
          ),
        Section(
          'Look and language',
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
                  Labelled(
                    'Light or dark',
                    const ShadePick(),
                    help: fam
                        ? 'Dark is easier on the eyes for night feeds.'
                        : null,
                  ),
                ],
              ),
            ),
            Rows([
              toggle('bold', 'Thicker words', 'Easier to read in poor light'),
              toggle('calm', 'Less movement', 'Pages change without sliding'),
            ], indent: 18),
            gap(12),
            const ColourGuide(margin: EdgeInsets.symmetric(horizontal: 12)),
          ],
        ),
        if (pro != null && pro.kind != ProviderKind.shop)
          NudgeSwitches([
            (
              Nudging.visits,
              pro.kind == ProviderKind.lab
                  ? 'Before each collection'
                  : 'Before each visit',
              '30 minutes before. It never names the patient',
            ),
          ]),
        Section(
          'Privacy and safety',
          children: [
            Rows([
              SwitchListTile(
                contentPadding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                value: lock.on,
                onChanged: (v) => v
                    ? pinSheet(context, context.read<AppLock>())
                    : _unlock(context),
                title: Text(
                  'Lock Bridgr with a PIN',
                  style: T.strong.copyWith(color: c.ink),
                ),
                subtitle: Text(
                  'Asked for when the app opens on this phone',
                  style: T.small.copyWith(color: c.soft),
                ),
              ),
              if (lock.on) const _ByBody(),
              if (lock.on)
                Item(
                  title: 'Change the PIN',
                  go: true,
                  onTap: () => pinSheet(context, context.read<AppLock>()),
                ),
              if (Nudges.possible)
                toggle(
                  'quiet',
                  'Hide details in reminders',
                  'A locked phone shows only that Bridgr has a reminder',
                ),
              if (fam)
                Item(
                  title: 'Who can see records',
                  sub: 'Share with a provider, or stop',
                  go: true,
                  onTap: () => to('/f/sharing'),
                ),
              if (!team)
                Item(
                  title: 'Blocked',
                  sub: blocked == 0
                      ? 'No one. Block someone from a conversation'
                      : count(blocked, 'person', 'people'),
                  go: true,
                  onTap: () => to('$at/blocked'),
                ),
              if (fam) ...[
                Item(
                  title: 'Emergency numbers',
                  sub: '108, and what to do first',
                  go: true,
                  onTap: () => to('/f/help'),
                ),
                Item(
                  title: 'Get a copy of my data',
                  sub: 'Everything about your family, as text',
                  go: true,
                  onTap: () => copyMyData(context),
                ),
                Item(
                  title: 'Where your data is',
                  sub: s.live
                      ? 'In your account on Bridgr’s server. A provider sees a person only while you share them. The Bridgr team cannot open health details.'
                      : 'On this device only. Nothing is sent to a server in this preview.',
                ),
              ],
            ]),
          ],
        ),
        Section(
          'Help and about',
          children: [
            Rows([
              if (!team)
                Item(
                  title: 'Ask Bridgr',
                  sub: 'Common questions, or write to us',
                  go: true,
                  onTap: () => to('$at/support'),
                ),
              Item(
                title: 'Share Bridgr',
                sub: 'Copy a link for a friend or a colleague',
                onTap: () {
                  Clipboard.setData(ClipboardData(text: appLink));
                  say(context, 'Link copied. Paste it into any message.');
                },
              ),
              Item(title: 'Terms of use', go: true, onTap: () => to('/terms')),
              Item(
                title: 'Privacy policy',
                sub: 'What is kept, who sees it, your rights',
                go: true,
                onTap: () => to('/privacy'),
              ),
              Item(
                title: 'About this app',
                sub: 'Version $appVersion, sources and licences',
                go: true,
                onTap: () => to('/about'),
              ),
            ]),
          ],
        ),
        if (s is LiveStore) _Account(s),
        gap(20),
        Pad(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Btn('Back to the start page', () {
                context.act.leave();
                context.go('/');
              }, second: true),
              gap(8),
              if (s is LiveStore) ...[
                Btn('Sign out', () async {
                  if (await s.signOut() && context.mounted) context.go('/');
                }, second: true),
                gap(8),
                Btn(
                  'Delete my account',
                  () => eraseSheet(context),
                  second: true,
                  danger: true,
                ),
              ] else
                Btn(
                  'Reset and start fresh',
                  () => startFresh(context),
                  second: true,
                ),
              if (fam && !s.live) ...[
                gap(8),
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

  /// Someone who picked up an open phone should not be able to take the lock
  /// off.
  void _unlock(BuildContext context) {
    final lock = context.read<AppLock>();
    sheet(
      context,
      title: 'Take the lock off',
      body: (ctx, _) => Center(
        child: PinPad(
          title: 'Enter your PIN',
          onPin: (p) {
            if (!lock.matches(p)) return 'That is not the PIN.';
            lock.clear();
            Navigator.pop(ctx);
            say(context, 'The lock is off');
            return null;
          },
        ),
      ),
    );
  }
}

/// Shown only on a phone that has a fingerprint or face set up.
class _ByBody extends StatefulWidget {
  const _ByBody();
  @override
  State<_ByBody> createState() => _ByBodyState();
}

class _ByBodyState extends State<_ByBody> {
  late final can = context.read<AppLock>().body.can();
  @override
  Widget build(BuildContext context) {
    final lock = context.watch<AppLock>(), c = context.c;
    return FutureBuilder(
      future: can,
      builder: (_, x) => x.data != true
          ? const SizedBox.shrink()
          : SwitchListTile(
              contentPadding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              value: lock.byBody,
              onChanged: (v) async {
                if (!v || await lock.body.pass()) lock.useBody(v);
              },
              title: Text(
                'Open with fingerprint or face',
                style: T.strong.copyWith(color: c.ink),
              ),
              subtitle: Text(
                'Your PIN still works. Bridgr never sees either one',
                style: T.small.copyWith(color: c.soft),
              ),
            ),
    );
  }
}

/// Email and password. Only for real accounts.
class _Account extends StatefulWidget {
  const _Account(this.s);
  final LiveStore s;
  @override
  State<_Account> createState() => _AccountState();
}

class _AccountState extends State<_Account> {
  bool sent = false;
  Cloud get net => widget.s.cloud;

  Future<void> _verify() async {
    try {
      if (sent) {
        await net.refresh();
        if (!mounted) return;
        setState(() => sent = net.verified);
        say(
          context,
          net.verified
              ? 'Your email is confirmed'
              : 'Not opened yet. Look in your spam folder too.',
        );
      } else {
        await net.sendVerify();
        if (!mounted) return;
        setState(() => sent = true);
        say(context, 'Sent. Open the link in the email, then tap here again.');
      }
    } on Trouble catch (e) {
      if (mounted) say(context, e.words);
    }
  }

  @override
  Widget build(BuildContext context) => Section(
    'Account',
    children: [
      Rows([
        Item(
          title: net.email ?? '',
          sub: net.verified
              ? 'Confirmed'
              : 'Not confirmed. A confirmed email lets you get back in if you forget your password',
          trail: net.verified
              ? null
              : Quiet(sent ? 'I opened it' : 'Confirm', _verify),
        ),
        Item(
          title: 'Change my password',
          go: true,
          onTap: () => _password(context),
        ),
      ]),
    ],
  );

  void _password(BuildContext context) {
    final old = TextEditingController(), fresh = TextEditingController();
    var busy = false;
    String? problem;
    sheet(
      context,
      title: 'Change my password',
      body: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Labelled(
            'Password now',
            Input(
              old,
              label: 'Password now',
              hidden: true,
              error: problem,
              autofill: const [AutofillHints.password],
              onChanged: (_) => set(() {}),
            ),
          ),
          Labelled(
            'New password',
            Input(
              fresh,
              label: 'New password',
              hidden: true,
              autofill: const [AutofillHints.newPassword],
              onChanged: (_) => set(() {}),
            ),
            help: 'At least 8 characters.',
          ),
          Btn(
            busy ? 'One moment' : 'Change it',
            busy || old.text.isEmpty || fresh.text.length < 8
                ? null
                : () async {
                    set(() => (busy = true, problem = null));
                    try {
                      await net.changePassword(old.text, fresh.text);
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (context.mounted) {
                        say(context, 'Your password is changed');
                      }
                    } on Trouble catch (e) {
                      if (ctx.mounted) {
                        set(() {
                          busy = false;
                          problem = e.words;
                        });
                      }
                    }
                  },
          ),
        ],
      ),
    );
  }
}

/// How providers reach this family.
class ContactPage extends StatefulWidget {
  const ContactPage({super.key});
  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  late final f = context.act.family;
  late final name = TextEditingController(text: f.name),
      phone = TextEditingController(text: f.phone),
      address = TextEditingController(text: f.address);
  late String city = f.city, state = f.state;

  @override
  void dispose() {
    for (final x in [name, phone, address]) {
      x.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final digits = phone.text.replaceAll(RegExp(r'\D'), '');
    final wrong = digits.isNotEmpty && digits.length != 10;
    return Screen(
      home: '/f/settings',
      width: 560,
      tone: ToneName.plain,
      doodles: const [Dood.heart, Dood.star],
      title: 'Your details',
      lead: 'Providers you book use these to find and reach you.',
      bottom: Btn(
        tr('Save'),
        name.text.trim().isEmpty || city == '' || wrong
            ? null
            : () {
                final s = context.act;
                s.change(
                  () => s.family
                    ..name = name.text.trim()
                    ..phone = digits
                    ..address = address.text.trim()
                    ..city = city
                    ..state = state,
                );
                say(context, 'Saved');
                context.canPop() ? context.pop() : context.go('/f/settings');
              },
      ),
      children: [
        Pad(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Labelled(
                'Your name',
                Input(
                  name,
                  label: 'Your name',
                  max: 60,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              Labelled(
                'Phone',
                Input(
                  phone,
                  label: 'Phone',
                  prefix: '+91 ',
                  type: TextInputType.phone,
                  error: wrong ? 'Enter 10 numbers' : null,
                  onChanged: (_) => setState(() {}),
                ),
                help: 'A provider sees it only once you book them.',
              ),
              PlaceFields(
                state: state,
                city: city,
                onPick: (s, c) => setState(() => (state = s, city = c)),
              ),
              Labelled(
                'Address',
                Input(address, label: 'Address', lines: 3, max: 200),
                help: 'For home visits, sample collection and deliveries.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Everyone the open side has blocked: id and name.
List<(String, String)> blockedList(Store s) {
  final fam = s.role == Role.family;
  final me = fam ? s.familyId : s.providerId;
  return [
    for (final x in s.blocks)
      if (x.split('_') case [
        final f,
        final p,
        final by,
      ] when by == (fam ? 'f' : 'p') && (fam ? f : p) == me)
        fam
            ? (p, s.provider(p)?.name ?? 'A provider')
            : (f, s.familyBy(f)?.name ?? 'A family'),
  ];
}

class BlockedPage extends StatelessWidget {
  const BlockedPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, fam = s.role == Role.family;
    final list = blockedList(s);
    return Screen(
      home: '${_side(s)}/settings',
      tone: ToneName.plain,
      doodles: const [Dood.cloud],
      title: 'Blocked',
      children: [
        if (list.isEmpty)
          const Blank(
            'No one is blocked',
            'Open a conversation and tap the warning sign to block or report someone.',
          ),
        Rows([
          for (final (id, name) in list)
            Item(
              title: name,
              trail: Quiet(
                'Unblock',
                () => context.act.setBlock(
                  fam ? s.familyId : id,
                  fam ? id : s.providerId,
                  false,
                  family: fam,
                ),
              ),
            ),
        ]),
      ],
    );
  }
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    return Screen(
      home: '/',
      width: 640,
      tone: ToneName.plain,
      doodles: const [Dood.kite, Dood.heart],
      title: 'About Bridgr',
      lead: 'Version $appVersion',
      children: [
        Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Bridgr joins up care for women, pregnancy and children: what is due next, the people who can do it, and one place for your records.',
                style: T.body.copyWith(color: c.ink),
              ),
              gap(8),
              Text(
                'What it tells you is general information. Bridgr is not a medical device, does not diagnose or treat, and does not replace your doctor. In an emergency call 108.',
                style: T.body.copyWith(color: c.soft),
              ),
            ],
          ),
        ),
        Section(
          'Where the health information comes from',
          children: [
            Pad(
              child: Text(
                'Lessons name their source at the end: mainly the Indian Academy of Pediatrics, the Ministry of Health and Family Welfare, FOGSI and the World Health Organization. Growth charts use the WHO, IAP and Fenton references named on each chart.',
                style: T.body.copyWith(color: c.soft),
              ),
            ),
          ],
        ),
        gap(12),
        Rows([
          if (s.role == Role.family)
            Item(
              title: 'Pictures and sources',
              go: true,
              onTap: () => context.push('/f/credits'),
            ),
          Item(
            title: 'Terms of use',
            go: true,
            onTap: () => context.push('/terms'),
          ),
          Item(
            title: 'Privacy policy',
            go: true,
            onTap: () => context.push('/privacy'),
          ),
          Item(
            title: 'Open-source licences',
            sub: 'Work by others that this app is built with',
            go: true,
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'Bridgr',
              applicationVersion: appVersion,
            ),
          ),
        ]),
      ],
    );
  }
}

const _familyFaq = [
  (
    'How do I cancel or move a booking?',
    'Open Bookings, choose the booking, then Change the time or Cancel. It is free until ${Store.freeCancelHours} hours before.',
  ),
  (
    'How do I pay?',
    'You pay the provider directly, by UPI from the booking page or at the visit. Bridgr never holds your money.',
  ),
  (
    'How do I get money back?',
    'If you cancel in time or the provider cancels, all of it comes back. For anything else, open the booking and choose Ask for a refund.',
  ),
  (
    'Who can see my health records?',
    'Only the adults in your family, and a provider while you share a person with them. You choose the end date and can stop at any time.',
  ),
  (
    'My partner has their own phone. Can we share?',
    'Yes. Under Family, choose Invite. They make their own account and type the code.',
  ),
  (
    'I have twins, or more than one child',
    'Under Family, choose Manage profiles, then add each child. Every child has their own plan, growth chart and vaccines.',
  ),
  (
    'Why does the vaccine date differ from my card?',
    'Bridgr can follow the IAP list or the Government list. Change it at the top of the vaccine page, and always go by what your doctor says.',
  ),
  (
    'How do I delete everything?',
    'Settings has a delete button at the bottom. It removes your family’s records for good.',
  ),
];
const _providerFaq = [
  (
    'When can families see me?',
    'After the Bridgr team has checked your registration. Add your certificates under Practice, Papers, to make it quicker.',
  ),
  (
    'How am I paid?',
    'Families pay you directly, by UPI or in cash. Add your UPI ID in your profile so they can pay from the booking.',
  ),
  (
    'What does Bridgr charge?',
    'A share of each completed visit or order, shown before you accept. You get one bill a month, to pay by the 10th. See Earnings.',
  ),
  (
    'A family paid and then cancelled',
    'If they cancelled in time, open the booking. It shows how much to send back. Send it from your own UPI app and tap I have sent it back.',
  ),
  (
    'I am going on leave',
    'Under Practice, Working hours, add time away. Families cannot book those days.',
  ),
  (
    'Someone is rude or unsafe',
    'Open the conversation and tap the warning sign to report or block them.',
  ),
];

class SupportPage extends StatefulWidget {
  const SupportPage({super.key, this.topic});

  /// Chosen already, when someone comes from an order or a payment.
  final String? topic;
  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  final t = TextEditingController();
  late String topic = Ticket.topics.contains(widget.topic) ? widget.topic! : '';
  @override
  void dispose() {
    t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, k = s.config;
    final fam = s.role == Role.family;
    final mine = s.tickets.where((x) => x.from == s.who).toList();
    final told = s.reports.where((x) => x.from == s.who).toList();
    return Screen(
      home: homeOf(s, '/f/family', '/p/practice'),
      tone: ToneName.plain,
      doodles: const [Dood.plane, Dood.heart, Dood.star],
      title: 'Ask Bridgr',
      lead: fam
          ? 'About a booking, a payment, an order or the app. For health questions, message your provider.'
          : 'About bookings, payments, your listing or the app.',
      children: [
        if (mine.isNotEmpty)
          Section(
            'Your questions',
            top: 4,
            children: [
              Rows([
                for (final x in mine)
                  Item(
                    title: x.text.length > 80
                        ? '${x.text.substring(0, 78)}…'
                        : x.text,
                    sub: x.open
                        ? (x.turns.isNotEmpty && x.turns.last.byTeam
                              ? 'Bridgr replied'
                              : 'Waiting for a reply')
                        : 'Answered',
                    note: When.ago(x.at, s.now),
                    go: true,
                    onTap: () => context.push('${_side(s)}/question/${x.id}'),
                  ),
              ]),
            ],
          ),
        Section(
          'Common questions',
          top: mine.isEmpty ? 4 : 20,
          children: [
            Rows([
              for (final (q, a) in fam ? _familyFaq : _providerFaq)
                Fold(
                  q,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    child: Text(a, style: T.body.copyWith(color: c.soft)),
                  ),
                ),
            ]),
          ],
        ),
        Section(
          'Write to us',
          children: [
            Pad(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Labelled(
                    'About',
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final x in Ticket.topics)
                          Pick(
                            x,
                            topic == x,
                            () => setState(() => topic = topic == x ? '' : x),
                          ),
                      ],
                    ),
                  ),
                  Input(
                    t,
                    label: 'Your question',
                    lines: 3,
                    max: 1500,
                    hint: 'What happened?',
                    onChanged: (_) => setState(() {}),
                  ),
                  gap(12),
                  Btn(
                    'Send',
                    t.text.trim().length < 5
                        ? null
                        : () {
                            context.act.ask(t.text, topic);
                            setState(() {
                              t.clear();
                              topic = '';
                            });
                            say(context, 'Sent. The answer will appear here.');
                          },
                  ),
                ],
              ),
            ),
          ],
        ),
        if (told.isNotEmpty)
          Section(
            'What you reported',
            children: [
              Rows([
                for (final x in told)
                  Item(
                    title: x.aboutName,
                    sub: x.why,
                    note: x.open
                        ? 'Being looked at, ${When.ago(x.at, s.now)}'
                        : x.answer,
                  ),
              ]),
            ],
          ),
        if ('${k.email}${k.phone}${k.hours}${k.officer}'.isNotEmpty)
          Section(
            'Other ways to reach us',
            children: [
              Tile(
                child: Column(
                  children: [
                    if (k.email.isNotEmpty) FactRow(Ph.chatText, k.email),
                    if (k.phone.isNotEmpty) FactRow(Ph.phone, k.phone),
                    if (k.hours.isNotEmpty) FactRow(Ph.clock, k.hours),
                    if (k.officer.isNotEmpty)
                      FactRow(
                        Ph.identificationCard,
                        '${k.officer}, grievance officer',
                      ),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// One question and everything said about it.
class MyQuestionPage extends StatefulWidget {
  const MyQuestionPage(this.id, {super.key});
  final String id;
  @override
  State<MyQuestionPage> createState() => _MyQuestionPageState();
}

class _MyQuestionPageState extends State<MyQuestionPage> {
  final t = TextEditingController();
  @override
  void dispose() {
    t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, x = s.ticket(widget.id);
    final home = '${_side(s)}/support';
    if (x == null || x.from != s.who) return Missing(home: home);
    void send() {
      final x = context.act.ticket(widget.id);
      if (x == null || t.text.trim().isEmpty) return;
      context.act.askMore(x, t.text);
      setState(t.clear);
    }

    return Screen(
      home: home,
      tone: ToneName.plain,
      doodles: const [Dood.cloud],
      title: x.topic.isEmpty ? 'Your question' : x.topic,
      lead: x.open ? 'Open' : 'Answered. Write again if it is not solved.',
      bottom: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Input(
              t,
              label: 'Write again',
              hint: 'Write again',
              max: 1500,
              onDone: (_) => send(),
            ),
          ),
          gap(8),
          IconAct(PhFill.paperPlaneRight, 'Send', send),
        ],
      ),
      children: [
        for (final y in [
          Turn(false, x.text, x.at),
          if (x.turns.isEmpty && x.reply.isNotEmpty) Turn(true, x.reply, x.at),
          ...x.turns,
        ])
          TalkLine(y, mine: !y.byTeam, name: 'You'),
      ],
    );
  }
}
