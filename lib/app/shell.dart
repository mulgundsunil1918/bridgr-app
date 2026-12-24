import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../design/kit.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import 'l10n.dart';
import 'scope.dart';

class _Tab {
  const _Tab(this.path, this.label, this.icon, this.on);
  final String path, label;
  final IconData icon, on;
}

const _family = [
  _Tab('/f/today', 'Today', Ph.sunHorizon, PhFill.sunHorizon),
  _Tab('/f/journey', 'Journey', Ph.path, PhFill.path),
  _Tab('/f/tools', 'Tools', Ph.compassTool, Ph.compassTool),
  _Tab('/f/care', 'Care', Ph.stethoscope, PhFill.stethoscope),
  _Tab('/f/shop', 'Shop', Ph.bag, PhFill.bag),
];

/// On a wide screen there is room for this beside the others. On a phone it
/// opens from the faces at the top of Today.
const _home = _Tab('/f/family', 'Family', Ph.usersThree, PhFill.usersThree);
const _person = [
  _Tab('/p/today', 'Today', Ph.listChecks, PhFill.listChecks),
  _Tab('/p/calendar', 'Calendar', Ph.calendarBlank, PhFill.calendarBlank),
  _Tab('/p/patients', 'Patients', Ph.usersThree, PhFill.usersThree),
  _Tab('/p/earnings', 'Earnings', Ph.wallet, PhFill.wallet),
  _Tab('/p/practice', 'Practice', Ph.storefront, PhFill.storefront),
];
const _seller = [
  _Tab('/p/today', 'Orders', Ph.package, PhFill.package),
  _Tab('/p/products', 'Products', Ph.tag, PhFill.tag),
  _Tab('/p/earnings', 'Earnings', Ph.wallet, PhFill.wallet),
  _Tab('/p/practice', 'Practice', Ph.storefront, PhFill.storefront),
];
const _ops = [
  _Tab('/o/overview', 'Overview', Ph.chartLineUp, PhFill.chartLineUp),
  _Tab('/o/verify', 'Verify', Ph.sealCheck, PhFill.sealCheck),
  _Tab('/o/activity', 'Activity', Ph.receipt, PhFill.receipt),
  _Tab('/o/supply', 'Supply', Ph.mapPin, PhFill.mapPin),
  _Tab('/o/rates', 'Rates', Ph.percent, PhFill.percent),
];

class Shell extends StatelessWidget {
  const Shell({super.key, required this.path, required this.child});
  final String path;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final tabs = switch (s.role) {
      Role.provider => s.me.kind == ProviderKind.shop ? _seller : _person,
      Role.ops => _ops,
      _ => _family,
    };
    final at = tabs.indexWhere((t) => t.path == path);
    final side = [...tabs, if (tabs == _family) _home];
    int badge(_Tab t) => switch (t.path) {
      '/o/verify' =>
        s.providers.where((p) => p.status == Verification.submitted).length,
      '/f/shop' => s.cartCount,
      _ => 0,
    };

    if (context.isWide) {
      return Scaffold(
        body: Row(
          children: [
            Container(
              width: 232,
              color: c.surface,
              child: SafeArea(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(12, 22, 12, 16),
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 10, bottom: 4),
                      child: Wordmark(),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 0, 10, 22),
                      child: Text(switch (s.role) {
                        Role.provider => s.me.name,
                        Role.ops => 'Operations',
                        _ => s.family.name,
                      }, style: T.small.copyWith(color: c.soft)),
                    ),
                    for (final t in side)
                      _Side(
                        t,
                        t.path == path,
                        badge(t),
                        () => context.go(t.path),
                      ),
                    gap(20),
                    if (s.role == Role.family) ...[
                      Btn(
                        tr('Get help now'),
                        () => context.push('/f/help'),
                        icon: Ph.firstAid,
                        second: true,
                        small: true,
                      ),
                      gap(20),
                    ],
                    if (!s.live)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          'Preview with sample people and prices. Nothing is charged or sent.',
                          style: T.small.copyWith(color: c.faint),
                        ),
                      ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Quiet('Switch workspace', () {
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
      bottomNavigationBar: at < 0 && path != '/f/family'
          ? null
          : SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: 12),
              child: Container(
                margin: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(34),
                  boxShadow: lift(c),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: Row(
                    children: [
                      for (final (i, t) in tabs.indexed)
                        Expanded(
                          child: t.path == '/f/tools'
                              ? _Middle(t, i == at, () => context.go(t.path))
                              : _Bottom(
                                  t,
                                  i == at,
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

/// The raised button in the middle: log something, or work something out.
class _Middle extends StatelessWidget {
  const _Middle(this.tab, this.on, this.onTap);
  final _Tab tab;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      selected: on,
      button: true,
      label: tr(tab.label),
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.translate(
              offset: const Offset(0, -9),
              child: Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: on ? c.coralBold : c.ink,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.surface, width: 3),
                ),
                child: Doodle(
                  Dood.spark,
                  size: 34,
                  pen: 9,
                  color: on ? c.ink : c.amberBold,
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -8),
              child: Text(
                tr(tab.label),
                maxLines: 1,
                textScaler: MediaQuery.textScalerOf(
                  context,
                ).clamp(maxScaleFactor: 1.2),
                style: T.label.copyWith(fontSize: 13, color: c.ink),
              ),
            ),
          ],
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
          color: on ? c.amberBold : Colors.transparent,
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
                    Text('$badge', style: T.label.copyWith(color: c.coralDeep)),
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
        borderRadius: BorderRadius.circular(28),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(2, 9, 2, 9),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Badge(
                isLabelVisible: badge > 0,
                backgroundColor: c.coralDeep,
                textColor: c.ground,
                label: Text('$badge', textScaler: TextScaler.noScaling),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: on ? c.amberBold : c.amberBold.withValues(alpha: 0),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    on ? tab.on : tab.icon,
                    size: 24,
                    color: on ? c.ink : c.faint,
                  ),
                ),
              ),
              gap(3),
              Text(
                tr(tab.label),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textScaler: MediaQuery.textScalerOf(
                  context,
                ).clamp(maxScaleFactor: 1.2),
                style: T.label.copyWith(
                  fontSize: 13,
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

/// Language and night mode, reachable before anyone has signed in.
class LangPick extends StatelessWidget {
  const LangPick({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final e in languages.entries)
          Pick(
            e.value,
            s.lang == e.key,
            () => context.act.change(() => context.act.lang = e.key),
          ),
      ],
    );
  }
}
