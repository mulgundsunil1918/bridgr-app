import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../design/kit.dart';
import '../domain/content.dart';
import '../domain/models.dart';
import '../domain/desk.dart';
import '../domain/store.dart';
import '../domain/team.dart';
import '../family/faces.dart';
import '../family/people.dart';
import '../ops/parts.dart';
import 'l10n.dart';
import 'scope.dart';
import 'scripts.dart';

class _Tab {
  const _Tab(this.path, this.label, this.icon, this.on);
  final String path, label;
  final IconData icon, on;
}

const _family = [
  _Tab('/f/today', 'Overview', Ph.sunHorizon, PhFill.sunHorizon),
  _Tab('/f/tools', 'Track', Ph.chartLineUp, PhFill.chartLineUp),
  _Tab('/f/learn', 'Learn', Ph.bookOpen, Ph.bookOpen),
  _Tab('/f/care', 'Services', Ph.stethoscope, PhFill.stethoscope),
  _Tab('/f/records', 'Records', Ph.folderOpen, Ph.folderOpen),
];

/// On a wide screen there is room for this beside the others. On a phone it
/// opens from the faces at the top of the overview.
const _home = _Tab('/f/family', 'Family', Ph.usersThree, PhFill.usersThree);
const _person = [
  _Tab('/p/today', 'Today', Ph.listChecks, PhFill.listChecks),
  _Tab('/p/calendar', 'Calendar', Ph.calendarBlank, PhFill.calendarBlank),
  _Tab('/p/patients', 'Patients', Ph.usersThree, PhFill.usersThree),
  _Tab('/p/earnings', 'Earnings', Ph.wallet, PhFill.wallet),
  _Tab('/p/practice', 'Practice', Ph.storefront, PhFill.storefront),
];

/// A nanny or manny minds children, not patients.
final _minder = [
  for (final t in _person)
    t.label == 'Patients' ? _Tab(t.path, 'Children', t.icon, t.on) : t,
];
const _seller = [
  _Tab('/p/today', 'Orders', Ph.package, PhFill.package),
  _Tab('/p/products', 'Products', Ph.tag, PhFill.tag),
  _Tab('/p/earnings', 'Earnings', Ph.wallet, PhFill.wallet),
  _Tab('/p/practice', 'Practice', Ph.storefront, PhFill.storefront),
];
const _more = _Tab('/o/more', 'More', Ph.listBullets, Ph.listBullets);

/// The icon of a chosen tab, where there is a filled one.
IconData _solid(IconData x) => switch (x) {
  Ph.chartLineUp => PhFill.chartLineUp,
  Ph.listChecks => PhFill.listChecks,
  Ph.sealCheck => PhFill.sealCheck,
  Ph.wallet => PhFill.wallet,
  Ph.package => PhFill.package,
  Ph.usersThree => PhFill.usersThree,
  Ph.mapPin => PhFill.mapPin,
  Ph.percent => PhFill.percent,
  _ => x,
};

String _last = '';

class Shell extends StatelessWidget {
  const Shell({super.key, required this.path, required this.child});
  final String path;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final child = s.role == Role.family
        ? Hue(toneOf(s.member, s.now), child: this.child)
        : this.child;
    // The team's menu follows the role: nobody sees a door they cannot open.
    final all = [
      if (s.role == Role.ops)
        for (final p in placesFor(s))
          _Tab(p.path, p.label, p.icon, _solid(p.icon)),
    ];
    final team = all.length < 6
        ? all
        : [
            for (final t in all.take(4))
              // Four words have to fit side by side on a small phone.
              t.path == '/o/bookings'
                  ? _Tab(t.path, 'Bookings', t.icon, t.on)
                  : t,
            _more,
          ];
    final tabs = switch (s.role) {
      Role.provider =>
        s.me.kind == ProviderKind.shop
            ? _seller
            : minds(s.me)
            ? _minder
            : _person,
      Role.ops => team,
      _ => _family,
    };
    final at = tabs.indexWhere((t) => t.path == path);
    final inMore = s.role == Role.ops && all.any((t) => t.path == path);
    final side = s.role == Role.ops
        ? all
        : [...tabs, if (tabs == _family) _home];
    int badge(_Tab t) => switch (t.path) {
      '/f/care' => s.unread,
      '/o/more' =>
        all.skip(4).fold(0, (n, t) => n + (waiting(s, t.path) > 0 ? 1 : 0)),
      _ => s.role == Role.ops ? waiting(s, t.path) : 0,
    };

    if (context.isWide) {
      // A page opened from a tab keeps that tab lit.
      if (side.any((t) => t.path == path)) _last = path;
      final at0 = path.contains('/settings') ? '' : _last;
      final own = s.role == Role.family
          ? toneOf(s.member, s.now)
          : ToneName.plain;
      return InFrame(
        child: Scaffold(
          body: Row(
            children: [
              ValueListenableBuilder(
                valueListenable: frameTone,
                builder: (context, tone, menu) => AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  width: 244,
                  color: c.tone(tone ?? own).solid,
                  child: OnColour(tone ?? own, child: menu!),
                ),
                child: _Menu(
                  side: side,
                  at: at0,
                  path: path,
                  badge: (t) => t.path == '/f/care' ? 0 : badge(t),
                ),
              ),
              Expanded(child: child),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      extendBody: true,
      body: child,
      bottomNavigationBar: at < 0 && !inMore && path != '/f/family'
          ? null
          // Part of the page, from edge to edge, like the desktop menu.
          : Container(
              key: const ValueKey('tabs'),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(R.md),
                ),
                boxShadow: lift(c),
              ),
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.fromLTRB(8, 0, 8, 4),
                child: Material(
                  type: MaterialType.transparency,
                  child: Row(
                    children: [
                      for (final (i, t) in tabs.indexed)
                        Expanded(
                          child: _Bottom(
                            t,
                            i == at || (at < 0 && inMore && t == _more),
                            badge(t),
                            () => context.go(t.path),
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

/// The desktop menu: who this is about, where to go, and help. It is the side
/// of the same coloured frame whose top is the head of the page.
class _Menu extends StatelessWidget {
  const _Menu({
    required this.side,
    required this.at,
    required this.path,
    required this.badge,
  });
  final List<_Tab> side;
  final String at, path;
  final int Function(_Tab) badge;

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final fam = s.role == Role.family;
    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        right: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Semantics(
                  button: true,
                  label: 'Bridgr, first page',
                  excludeSemantics: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(R.sm),
                    onTap: () => context.go(side.first.path),
                    child: SizedBox(
                      height: 48,
                      child: Wordmark(size: 24, color: c.ink),
                    ),
                  ),
                ),
              ),
            ),
            if (fam) ...[
              const _Find(),
              gap(12),
              const _People(),
              gap(12),
            ] else
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 20),
                child: Text(
                  s.role == Role.provider
                      ? s.me.name
                      : '${s.self.name}, ${s.self.role.label}',
                  style: T.small.copyWith(color: c.soft),
                ),
              ),
            for (final t in side)
              _Side(t, t.path == at, badge(t), () => context.go(t.path)),
            if (s.role == Role.provider) ...[
              _Side(
                const _Tab(
                  '/p/messages',
                  'Messages',
                  Ph.chatCircle,
                  Ph.chatCircle,
                ),
                path == '/p/messages' || path.startsWith('/p/chat/'),
                s.unread,
                () => context.push('/p/messages'),
              ),
              _Side(
                const _Tab('/p/settings', 'Settings', Ph.gear, Ph.gear),
                path.startsWith('/p/settings'),
                0,
                () => context.push('/p/settings'),
              ),
            ],
            if (fam) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    for (final (icon, name, to, n) in [
                      (Ph.chatCircle, 'Messages', '/f/messages', s.unread),
                      (
                        Ph.bell,
                        'Alerts',
                        '/f/alerts',
                        s.myAlerts.where((a) => !a.read).length,
                      ),
                      (Ph.gear, 'Settings', '/f/settings', 0),
                    ])
                      Expanded(
                        child: _Small(
                          icon,
                          tr(name),
                          n,
                          path.startsWith(to) ||
                              (to == '/f/messages' &&
                                  path.startsWith('/f/chat/')),
                          () => context.push(to),
                        ),
                      ),
                  ],
                ),
              ),
              Material(
                color: context.base.dangerTint,
                borderRadius: BorderRadius.circular(R.md),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.push('/f/help'),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Icon(Ph.firstAid, size: 22, color: context.base.danger),
                        gap(12),
                        Expanded(
                          child: Text(
                            tr('Get help now'),
                            style: T.strong.copyWith(color: context.base.ink),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            gap(12),
            if (!s.live)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'Preview with sample people and prices. Nothing is charged or sent.',
                  style: T.small.copyWith(color: c.faint),
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: Quiet('Back to the start page', () {
                context.act.leave();
                context.go('/');
              }),
            ),
          ],
        ),
      ),
    );
  }
}

/// One box that finds anything, from every page.
class _Find extends StatelessWidget {
  const _Find();
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      child: Material(
        color: c.surface,
        borderRadius: BorderRadius.circular(R.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/f/search'),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(Ph.magnifyingGlass, size: 22, color: c.ink),
                gap(12),
                Expanded(
                  child: Text(
                    tr('What do you need?'),
                    style: T.body.copyWith(color: c.soft),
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

/// Everyone in the family. The one chosen gives the page its colour.
class _People extends StatelessWidget {
  const _People();
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(R.md),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            for (final m in s.family.members)
              () {
                final on = m.id == s.member.id;
                return Semantics(
                  button: true,
                  selected: on,
                  label: m.name,
                  excludeSemantics: true,
                  child: InkWell(
                    onTap: () =>
                        context.act.change(() => context.act.memberId = m.id),
                    child: Container(
                      color: on ? c.band : null,
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: on ? c.ink : c.surface,
                            ),
                            foregroundDecoration: on && m.photo != ''
                                ? BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: c.ink, width: 2),
                                  )
                                : null,
                            child: MemberDot(
                              m,
                              s.now,
                              size: 40,
                              ink: on ? c.onAction : c.ink,
                              twins: s.bornWith(m),
                            ),
                          ),
                          gap(12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: T.strong.copyWith(color: c.ink),
                                ),
                                Text(
                                  FamilyPage.about(m, s),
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
                );
              }(),
          ],
        ),
      ),
    );
  }
}

/// A small button with its name under it.
class _Small extends StatelessWidget {
  const _Small(this.icon, this.name, this.badge, this.on, this.onTap);
  final IconData icon;
  final String name;
  final int badge;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      selected: on,
      child: Material(
        color: on ? c.band : Colors.transparent,
        borderRadius: BorderRadius.circular(R.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                Badge(
                  isLabelVisible: badge > 0,
                  backgroundColor: c.action,
                  textColor: c.onAction,
                  label: Text('$badge', textScaler: TextScaler.noScaling),
                  child: Icon(icon, size: 22, color: c.ink),
                ),
                gap(4),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textScaler: MediaQuery.textScalerOf(
                    context,
                  ).clamp(maxScaleFactor: 1.15),
                  style: T.small.copyWith(fontSize: T.least, color: c.ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Side extends StatelessWidget {
  const _Side(this.tab, this.on, this.badge, this.onTap);
  final _Tab tab;
  final bool on;
  final int badge;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      selected: on,
      button: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Material(
          color: on ? c.ink : Colors.transparent,
          borderRadius: BorderRadius.circular(R.md),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    on ? tab.on : tab.icon,
                    size: 22,
                    color: on ? c.onAction : c.ink,
                  ),
                  gap(12),
                  Expanded(
                    child: Text(
                      tr(tab.label),
                      style: T.strong.copyWith(color: on ? c.onAction : c.ink),
                    ),
                  ),
                  if (badge > 0)
                    Text(
                      '$badge',
                      style: T.label.copyWith(color: on ? c.onAction : c.ink),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Bottom extends StatelessWidget {
  const _Bottom(this.tab, this.on, this.badge, this.onTap);
  final _Tab tab;
  final bool on;
  final int badge;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      selected: on,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(R.md),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(2, 8, 2, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Badge(
                isLabelVisible: badge > 0,
                backgroundColor: c.action,
                textColor: c.onAction,
                label: Text('$badge', textScaler: TextScaler.noScaling),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: on
                        ? c.plain.bold
                        : c.plain.bold.withValues(alpha: 0),
                    borderRadius: BorderRadius.circular(R.md),
                  ),
                  child: Icon(
                    on ? tab.on : tab.icon,
                    size: 22,
                    color: on ? c.ink : c.faint,
                  ),
                ),
              ),
              gap(4),
              Text(
                tr(tab.label),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textScaler: MediaQuery.textScalerOf(
                  context,
                ).clamp(maxScaleFactor: 1.2),
                style: T.label.copyWith(
                  fontSize: T.least,
                  color: on ? c.ink : c.faint,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// For the moment before Kannada and Hindi letters have arrived.
const _plain = {'en': 'English', 'kn': 'Kannada', 'hi': 'Hindi'};

/// The other languages by their own names, where someone who cannot read this
/// page will see them first.
class LangLinks extends StatelessWidget {
  const LangLinks({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    return ValueListenableBuilder(
      valueListenable: lettersReady,
      builder: (context, ready, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final e in languages.entries)
            if (e.key != s.lang)
              Quiet(
                ready ? e.value : _plain[e.key]!,
                () => context.act.change(() => context.act.lang = e.key),
              ),
        ],
      ),
    );
  }
}

/// Language and night mode, reachable before anyone has signed in.
class LangPick extends StatelessWidget {
  const LangPick({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    return ValueListenableBuilder(
      valueListenable: lettersReady,
      builder: (context, ready, _) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final e in languages.entries)
            Pick(
              ready ? e.value : _plain[e.key]!,
              s.lang == e.key,
              () => context.act.change(() => context.act.lang = e.key),
            ),
        ],
      ),
    );
  }
}
