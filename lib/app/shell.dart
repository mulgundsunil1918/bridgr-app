import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../design/kit.dart';
import '../domain/content.dart';
import '../domain/models.dart';
import '../domain/desk.dart';
import '../domain/store.dart';
import '../domain/team.dart';
import '../family/faces.dart';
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
      final at0 = path.endsWith('/settings') ? '' : _last;
      return Scaffold(
        body: Row(
          children: [
            Container(
              width: 232,
              color: c.surface,
              child: SafeArea(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(12, 24, 12, 16),
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 8, bottom: 4),
                      child: Wordmark(),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
                      child: Text(switch (s.role) {
                        Role.provider => s.me.name,
                        Role.ops => '${s.self.name}, ${s.self.role.label}',
                        _ => s.family.name,
                      }, style: T.small.copyWith(color: c.soft)),
                    ),
                    for (final t in side)
                      _Side(
                        t,
                        t.path == at0,
                        badge(t),
                        () => context.go(t.path),
                      ),
                    if (s.role != Role.ops)
                      _Side(
                        _Tab(
                          s.role == Role.family ? '/f/settings' : '/p/settings',
                          'Settings',
                          Ph.gear,
                          Ph.gear,
                        ),
                        path.endsWith('/settings'),
                        0,
                        () => context.push(
                          s.role == Role.family ? '/f/settings' : '/p/settings',
                        ),
                      ),
                    gap(16),
                    if (s.role == Role.family) ...[
                      Material(
                        color: c.tone(ToneName.alert).bold,
                        borderRadius: BorderRadius.circular(18),
                        clipBehavior: Clip.antiAlias,
                        child: Item(
                          lead: Icon(Ph.firstAid, color: c.ink),
                          title: tr('Get help now'),
                          sub: 'Something feels wrong?',
                          onTap: () => context.push('/f/help'),
                        ),
                      ),
                      gap(16),
                    ],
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
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      extendBody: true,
      body: child,
      bottomNavigationBar: at < 0 && !inMore && path != '/f/family'
          ? null
          : SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: 12),
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: lift(c),
                ),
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
          color: on ? c.plain.bold : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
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
                    color: on ? c.ink : c.soft,
                  ),
                  gap(12),
                  Expanded(
                    child: Text(
                      tr(tab.label),
                      style: T.strong.copyWith(color: c.ink),
                    ),
                  ),
                  if (badge > 0)
                    Text('$badge', style: T.label.copyWith(color: c.ink)),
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
        borderRadius: BorderRadius.circular(22),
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
                    borderRadius: BorderRadius.circular(16),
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
