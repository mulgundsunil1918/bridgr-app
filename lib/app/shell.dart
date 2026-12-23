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
  _Tab('/f/care', 'Care', Ph.stethoscope, PhFill.stethoscope),
  _Tab('/f/shop', 'Shop', Ph.bag, PhFill.bag),
  _Tab('/f/family', 'Family', Ph.usersThree, PhFill.usersThree),
];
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
              color: c.band,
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
                    for (final (i, t) in tabs.indexed)
                      _Side(t, i == at, badge(t), () => context.go(t.path)),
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
      body: child,
      bottomNavigationBar: at < 0
          ? null
          : Container(
              decoration: BoxDecoration(
                color: c.ground,
                border: Border(top: BorderSide(color: c.line)),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    for (final (i, t) in tabs.indexed)
                      Expanded(
                        child: _Bottom(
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
          color: on ? c.tealTint : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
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
                    color: on ? c.tealDeep : c.soft,
                  ),
                  gap(12),
                  Expanded(
                    child: Text(
                      tr(tab.label),
                      style: T.strong.copyWith(color: on ? c.tealDeep : c.ink),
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
        child: Padding(
          padding: const EdgeInsets.fromLTRB(2, 9, 2, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Badge(
                isLabelVisible: badge > 0,
                backgroundColor: c.coralDeep,
                textColor: c.ground,
                label: Text('$badge', textScaler: TextScaler.noScaling),
                child: Icon(
                  on ? tab.on : tab.icon,
                  size: 25,
                  color: on ? c.action : c.faint,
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
                  color: on ? c.action : c.faint,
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
