import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/news.dart';
import '../app/scope.dart';
import '../app/settings.dart';
import '../design/kit.dart';
import '../domain/models.dart';
import '../domain/nudge.dart';
import '../domain/store.dart';
import 'remind.dart';

/// What an alert is about, told from the page it opens and what it says.
enum _About {
  visits('Visits', Ph.calendarCheck),
  money('Money', Ph.wallet),
  orders('Orders', Ph.package),
  other('Other', Ph.bell);

  const _About(this.label, this.icon);
  final String label;
  final IconData icon;

  static final _pay = RegExp(
    'refund|payment|money|bill|₹',
    caseSensitive: false,
  );

  static _About of(Alert a) {
    final part = a.route.split('?').first.split('/').elementAtOrNull(2);
    if (part == 'bill' || _pay.hasMatch(a.title)) return money;
    return switch (part) {
      'booking' => visits,
      'order' => orders,
      _ => other,
    };
  }
}

IconData _icon(Alert a) {
  final kind = _About.of(a);
  if (kind != _About.other) {
    return a.title.contains('report') || a.title.contains('note')
        ? Ph.fileText
        : kind.icon;
  }
  return switch (a.route.split('?').first.split('/').elementAtOrNull(2)) {
    'support' || 'ticket' => Ph.question,
    'provider' || 'verify' || 'practice' => Ph.identificationCard,
    'reviews' => Ph.star,
    'report' => Ph.warning,
    'task' => Ph.listChecks,
    _ => Ph.bell,
  };
}

/// News from the app, for all three sides: what is new first, then the rest.
class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key});
  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  /// Told apart by what they say and when, since on a live account the same
  /// alert comes back from the server as a new object.
  final fresh = <String>{};
  _About? only;
  static String _key(Alert a) =>
      '${a.at.toIso8601String()} ${a.route} ${a.title}';

  /// Seen counts as read, but it stays under "New" until the page is left.
  void _see(Store s) {
    final now = s.myAlerts.where((a) => !a.read).toList();
    if (now.isEmpty) return;
    fresh.addAll(now.map(_key));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
      s.change(() {
        for (final a in s.myAlerts) {
          a.read = true;
        }
      });
    });
  }

  /// The bell stops counting a reminder once it has been on screen.
  void _seeNudges(Store s) {
    if (newNudges(s) == 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
      sawNudges(s, dueNow(s));
    });
  }

  void _clear(Store s, List<Alert> old) {
    s.clearAlerts(old);
    say(context, 'Cleared', undo: 'Undo', onUndo: () => s.bringBack(old));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final fam = s.role == Role.family, team = s.role == Role.ops;
    final base = fam ? '/f' : '/p';
    _see(s);
    _seeNudges(s);
    final all = s.myAlerts.toList()..sort((a, b) => b.at.compareTo(a.at));
    final kinds = {for (final a in all) _About.of(a)};
    if (!kinds.contains(only)) only = null;
    final list = only == null
        ? all
        : all.where((a) => _About.of(a) == only).toList();
    final news = list.where((a) => fresh.contains(_key(a))).toList();
    final old = list.where((a) => !fresh.contains(_key(a))).toList();
    final daily = s.reminders
        .where((r) => r.familyId == s.familyId && r.on)
        .length;
    void to(String x) => context.push(x);

    Widget rows(List<Alert> x) => Rows([
      for (final a in x)
        Item(
          lead: Glyph(_icon(a)),
          title: a.title,
          sub: a.body,
          note: When.ago(a.at, s.now),
          go: true,
          onTap: () =>
              a.route.endsWith('/f/journey') || a.route == '/p/practice'
              ? context.go(a.route)
              : to(a.route),
        ),
    ], indent: 64);

    final first = context.isWide ? 12.0 : 18.0;
    final quiet = Rows([
      Item(
        lead: const Glyph(Ph.check),
        title: 'Nothing new',
        sub: 'You have seen everything',
      ),
    ]);
    return Screen(
      home: switch (s.role) {
        Role.family => '/f/today',
        Role.ops => '/o/overview',
        _ => '/p/today',
      },
      width: deskWidth,
      tone: ToneName.plain,
      doodles: const [Dood.spark, Dood.star, Dood.cloud],
      title: 'Alerts',
      seam: team
          ? null
          : OneCard([
              Choice(
                Ph.chatCircle,
                tr('Messages'),
                () => to('$base/messages'),
                sub: s.unread == 0 ? 'Nothing unread' : '${s.unread} new',
                badge: s.unread,
              ),
              if (fam)
                Choice(
                  Ph.clock,
                  tr('Reminders'),
                  () => to('/f/reminders'),
                  sub: daily == 0
                      ? 'Tablets and drops'
                      : '$daily on the daily list',
                ),
              Choice(
                Ph.bellRinging,
                fam ? 'Choose reminders' : 'What rings',
                () => to('${settingsOf(s)}/alerts'),
                sub: fam
                    ? 'For each person'
                    : s.rings
                    ? 'Switched on'
                    : 'Nothing rings yet',
              ),
            ]),
      children: [
        const NewsOffer(),
        if (fam && only == null) const DueNudges(),
        if (only != null || (kinds.length > 1 && all.length > 4))
          Pad(
            top: 12,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Pick('All', only == null, () => setState(() => only = null)),
                for (final k in _About.values)
                  if (kinds.contains(k))
                    Pick(k.label, only == k, () => setState(() => only = k)),
              ],
            ),
          ),
        if (all.isEmpty)
          Blank('All quiet', switch (s.role) {
            Role.family =>
              'Replies, reports and changes to bookings show up here.',
            Role.ops => 'New requests, questions and refunds show up here.',
            _ => 'New bookings, payments and changes show up here.',
          }, doodle: Dood.moon)
        else ...[
          gap(4),
          Cols([
            Section(
              'New',
              top: 12,
              children: [news.isEmpty ? quiet : rows(news)],
            ),
            if (old.isNotEmpty)
              Side(
                Section(
                  'Earlier',
                  top: first,
                  // The team shares one list, so nobody clears it for others.
                  action: team ? null : 'Clear',
                  onAction: team ? null : () => _clear(s, old),
                  children: [rows(old)],
                ),
              ),
          ]),
          if (!team)
            Pad(
              top: 16,
              child: Text(
                'Alerts go away after two months. Bookings, orders and records stay.',
                style: T.small.copyWith(color: c.soft),
              ),
            ),
        ],
      ],
    );
  }
}
