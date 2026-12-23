import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' show ReadContext;

import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/content.dart';
import '../domain/models.dart';
import 'account.dart';
import 'scope.dart';
import 'session.dart';
import 'shell.dart';

class Welcome extends StatelessWidget {
  const Welcome({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final wide = context.isWide;
    final own = s.families.where((f) => !_sample(f.id)).toList();
    final ownPros = s.providers.where((p) => !p.sample).toList();
    void family(String id) {
      context.act.enterFamily(id);
      context.go('/f/today');
    }

    void pro(String id) {
      context.act.enterProvider(id);
      context.go('/p/today');
    }

    final enter = s.live
        ? Btn(
            'Sign in',
            () => context.push('/account'),
            small: true,
            second: true,
            wide: false,
          )
        : const LeavePreview();
    final doors = [
      if (s.live) ...[
        _Door(
          tone: ToneName.teal,
          icon: Ph.usersThree,
          title: 'I’m looking after my family',
          text:
              'Know what comes next, book care, and keep every record together.',
          button: 'Start with my family',
          onStart: () => context.push('/account?new=1&for=family'),
        ),
        _Door(
          tone: ToneName.coral,
          icon: Ph.firstAidKit,
          title: 'I provide care or services',
          text:
              'Doctors, therapists, nurses, labs, scan centres, clinics and sellers.',
          button: 'List my practice',
          onStart: () => context.push('/account?new=1&for=provider'),
        ),
        _Door(
          tone: ToneName.blue,
          icon: Ph.compassTool,
          title: 'I want to look around first',
          text:
              'Open a preview with sample families and providers. Nothing is saved to an account.',
          button: 'Open the preview',
          second: true,
          onStart: () => context.read<Session>().look(true),
        ),
      ] else ...[
        _Door(
          tone: ToneName.teal,
          icon: Ph.usersThree,
          title: 'I’m looking after my family',
          text:
              'Know what comes next, book care, and keep every record together.',
          button: 'Start with my family',
          onStart: () => context.push('/start/family'),
          samples: [
            for (final f in own) (f.name, 'Your family', () => family(f.id)),
            (
              'Kavya and Aarav',
              '25 weeks pregnant, with a toddler',
              () => family('f1'),
            ),
            ('Meera and Diya', 'Home with a 9-day-old', () => family('f2')),
          ],
        ),
        _Door(
          tone: ToneName.coral,
          icon: Ph.firstAidKit,
          title: 'I provide care or services',
          text:
              'Doctors, therapists, nurses, labs, scan centres, clinics and sellers.',
          button: 'List my practice',
          onStart: () => context.push('/start/provider'),
          samples: [
            for (final p in ownPros) (p.name, 'Your practice', () => pro(p.id)),
            ('Dr. Ananya Kulkarni', 'Obstetrician', () => pro('d1')),
            ('Dr. Vivek Hiremath', 'Paediatrician', () => pro('d2')),
            ('Unkal Diagnostics', 'Laboratory', () => pro('l1')),
            ('Tungabhadra Clinic', 'Clinic with a team', () => pro('c1')),
            ('Ilkal Baby Co.', 'Seller', () => pro('x1')),
          ],
        ),
        _Door(
          tone: ToneName.blue,
          icon: Ph.compassTool,
          title: 'I work at Bridgr',
          text:
              'Verify providers, watch bookings, set rates and answer questions.',
          samples: [
            (
              'Operations',
              'Everything across the network',
              () {
                context.act.enterOps();
                context.go('/o/overview');
              },
            ),
          ],
        ),
      ],
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                gutter,
                wide ? 40 : 20,
                gutter,
                48 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 14,
                  spacing: 14,
                  children: [
                    SizedBox(
                      width: wide ? null : double.infinity,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Wordmark(size: 28),
                          if (!wide) const Spacer(),
                          if (!wide) enter,
                        ],
                      ),
                    ),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      children: [const LangPick(), if (wide) enter],
                    ),
                  ],
                ),
                gap(wide ? 56 : 32),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Text(
                    'From the first scan to the first day of school, and after.',
                    style: T.display.copyWith(
                      fontSize: wide ? 60 : 40,
                      color: c.ink,
                    ),
                  ),
                ),
                gap(16),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Text(
                    'Bridgr connects mothers and children with the doctors, tests and services they need at every stage.',
                    style: T.body.copyWith(
                      fontSize: wide ? 20 : 18,
                      color: c.soft,
                    ),
                  ),
                ),
                gap(28),
                Viaduct(
                  current: 5,
                  progress: 0,
                  tones: [c.teal, c.coral, c.amber, c.blue, c.teal],
                  height: wide ? 118 : 44,
                ),
                Container(height: 3, color: c.ink),
                gap(8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final st in Stage.values)
                      Expanded(
                        child: Text(
                          tr(wide ? st.label : _short(st)),
                          textAlign: TextAlign.center,
                          style: T.label.copyWith(
                            fontSize: wide ? 15 : 12.5,
                            color: c.soft,
                          ),
                        ),
                      ),
                  ],
                ),
                gap(wide ? 56 : 40),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (i, d) in doors.indexed) ...[
                        if (i > 0) gap(36),
                        Expanded(child: d),
                      ],
                    ],
                  )
                else
                  for (final d in doors) ...[d, gap(36)],
                gap(wide ? 48 : 4),
                Divider(color: c.line),
                gap(12),
                Text(
                  '${s.live ? '' : 'This is a preview. People, clinics and prices are samples, payments are simulated, and what you enter stays on this device. '}'
                  'Bridgr gives general information and does not replace a doctor. In an emergency call 108.',
                  style: T.small.copyWith(color: c.faint),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static bool _sample(String id) =>
      id == 'f1' || id == 'f2' || id.startsWith('z');
  static String _short(Stage s) => switch (s) {
    Stage.birth => 'Birth',
    _ => s.label,
  };
}

class _Door extends StatelessWidget {
  const _Door({
    required this.tone,
    required this.icon,
    required this.title,
    required this.text,
    this.button,
    this.onStart,
    this.samples = const [],
    this.second = false,
  });
  final ToneName tone;
  final IconData icon;
  final String title, text;
  final String? button;
  final VoidCallback? onStart;
  final bool second;
  final List<(String, String, VoidCallback)> samples;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Glyph(icon, tone: tone, size: 52),
        ),
        gap(14),
        Text(title, style: T.head.copyWith(fontSize: 22, color: c.ink)),
        gap(4),
        Text(text, style: T.body.copyWith(color: c.soft)),
        if (button != null) ...[gap(16), Btn(button!, onStart, second: second)],
        if (samples.isNotEmpty) gap(18),
        if (samples.isNotEmpty)
          Text('Look around as', style: T.label.copyWith(color: c.faint)),
        for (final (name, what, go) in samples)
          InkWell(
            onTap: go,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: c.line)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: T.strong.copyWith(color: c.ink)),
                        Text(what, style: T.small.copyWith(color: c.soft)),
                      ],
                    ),
                  ),
                  Icon(Ph.arrowRight, size: 20, color: c.tone(tone).deep),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Shared by listings on both sides of the marketplace.
String kindLabel(Provider p) => needOf(p.specialty).label;
