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
  _Tab('/f/today', 'Overview', Ph.house, PhFill.house),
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
                builder: (context, tone, menu) =>
                    Wearing(tone ?? own, child: menu!),
                child: Container(
                  width: 232,
                  decoration: BoxDecoration(
                    color: c.surface,
                    border: Border(right: BorderSide(color: c.line)),
                  ),
                  child: _Menu(
                    side: side,
                    at: at0,
                    path: path,
                    badge: (t) => t.path == '/f/care' ? 0 : badge(t),
                  ),
                ),
              ),
              Expanded(
                child: s.role == Role.family
                    ? Wearing(
                        own,
                        child: Column(
                          children: [
                            _TopLine(path),
                            Expanded(child: child),
                          ],
                        ),
                      )
                    : child,
              ),
            ],
          ),
        ),
      );
    }

    return Wearing(
      s.role == Role.family ? toneOf(s.member, s.now) : ToneName.plain,
      child: Scaffold(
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
      ),
    );
  }
}

/// The desktop menu: who this is about, where to go, and help at the foot. It
/// is white, and only the page in view wears a colour.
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
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
              sliver: SliverList.list(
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
                    const _People(),
                    gap(16),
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
                ],
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (fam) const _HelpNow(),
                    gap(8),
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
            ),
          ],
        ),
      ),
    );
  }
}

/// Help in an emergency, always at the foot of the menu.
class _HelpNow extends StatelessWidget {
  const _HelpNow();
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      child: Material(
        color: c.dangerTint,
        borderRadius: R.all,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/f/help'),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(Ph.phone, size: 22, color: c.danger),
                gap(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('Get help now'),
                        style: T.strong.copyWith(color: c.danger),
                      ),
                      Text(
                        'Emergency: 108',
                        style: T.small.copyWith(color: c.ink),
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

/// Across the top of every family page on a desktop: search, and what may be
/// waiting.
class _TopLine extends StatelessWidget {
  const _TopLine(this.path);
  final String path;
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    return SafeArea(
      bottom: false,
      left: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: deskWidth),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      // On Services it looks through doctors and tests.
                      child: path == '/f/care'
                          ? const _Find(
                              '/f/find',
                              'Doctor, test, service or area',
                            )
                          : const _Find(),
                    ),
                  ),
                ),
                for (final (icon, name, to, n) in [
                  (Ph.chatCircle, 'Messages', '/f/messages', s.unread),
                  (
                    Ph.bell,
                    'Alerts',
                    '/f/alerts',
                    s.myAlerts.where((a) => !a.read).length,
                  ),
                  (Ph.gear, 'Settings', '/f/settings', 0),
                ]) ...[
                  gap(8),
                  _Small(
                    icon,
                    tr(name),
                    n,
                    path.startsWith(to) ||
                        (to == '/f/messages' && path.startsWith('/f/chat/')),
                    () => context.push(to),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One box that finds anything, from every page.
class _Find extends StatelessWidget {
  const _Find([this.to = '/f/search', this.hint = 'What do you need?']);
  final String to, hint;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: R.all,
          side: BorderSide(color: c.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(to),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(Ph.magnifyingGlass, size: 22, color: c.ink),
                gap(12),
                Expanded(
                  child: Text(tr(hint), style: T.body.copyWith(color: c.soft)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Everyone in the family, two beside each other. The one chosen gives the
/// page its colour.
class _People extends StatelessWidget {
  const _People();
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final all = s.family.members;
    Widget one(Member m) {
      final on = m.id == s.member.id;
      return Semantics(
        button: true,
        selected: on,
        label: m.name,
        excludeSemantics: true,
        child: Material(
          color: on ? c.surface : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: R.all,
            side: BorderSide(
              color: on
                  ? c.tone(toneOf(m, s.now)).deep
                  : c.line.withValues(alpha: 0),
              width: 1.5,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.act.change(() => context.act.memberId = m.id),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
              child: Column(
                children: [
                  ClipOval(
                    child: MemberDot(m, s.now, size: 44, twins: s.bornWith(m)),
                  ),
                  gap(4),
                  Text(
                    m.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: T.label.copyWith(color: on ? c.ink : c.soft),
                  ),
                  Text(
                    FamilyPage.about(m, s),
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: T.small.copyWith(
                      fontSize: T.least,
                      height: 1.25,
                      color: on ? c.ink : c.soft,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: c.band, borderRadius: R.all),
      child: Column(
        children: [
          for (var i = 0; i < all.length; i += 2)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final m in all.skip(i).take(2)) Expanded(child: one(m)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A square button at the top of a desktop page.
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
    return Tooltip(
      message: name,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        selected: on,
        label: badge > 0 ? '$name, $badge new' : name,
        excludeSemantics: true,
        child: Material(
          color: on ? c.band : c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: R.all,
            side: BorderSide(color: c.line),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox.square(
              dimension: 48,
              child: Center(
                child: Badge(
                  isLabelVisible: badge > 0,
                  backgroundColor: c.action,
                  textColor: c.onAction,
                  label: Text('$badge', textScaler: TextScaler.noScaling),
                  child: Icon(icon, size: 22, color: c.ink),
                ),
              ),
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
    final c = context.c, t = c.tone(Wearing.of(context));
    final ink = on ? t.deep : c.soft;
    return Semantics(
      selected: on,
      button: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Material(
          color: on ? t.tint : Colors.transparent,
          borderRadius: BorderRadius.circular(R.md),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  Icon(tab.icon, size: 22, color: ink),
                  gap(12),
                  Expanded(
                    child: Text(
                      tr(tab.label),
                      style: (on ? T.strong : T.body).copyWith(color: ink),
                    ),
                  ),
                  if (badge > 0)
                    Text('$badge', style: T.label.copyWith(color: ink)),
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
    final c = context.c, t = c.tone(Wearing.of(context));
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
                    color: on ? t.tint : t.tint.withValues(alpha: 0),
                    borderRadius: BorderRadius.circular(R.md),
                  ),
                  child: Icon(tab.icon, size: 22, color: on ? t.deep : c.faint),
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
                  color: on ? t.deep : c.faint,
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
