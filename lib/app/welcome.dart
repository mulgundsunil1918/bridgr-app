import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' show ReadContext;

import '../design/kit.dart';
import '../domain/content.dart';
import '../domain/models.dart';
import '../family/faces.dart';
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
    final own = s.families.where((f) => !isSample(f.id)).toList();
    final ownPros = s.providers.where((p) => !p.sample).toList();
    void family(String id) {
      context.act.enterFamily(id);
      context.go('/f/today');
    }

    void pro(String id) {
      context.act.enterProvider(id);
      context.go('/p/today');
    }

    void open(bool pro_) => s.live
        ? context.push('/account?new=1&for=${pro_ ? 'provider' : 'family'}')
        : context.push(pro_ ? '/start/provider' : '/start/family');

    final people =
        <(String, List<(String, String, Look?, IconData, VoidCallback)>)>[
          (
            'A family',
            [
              for (final f in own)
                (f.name, 'Your family', null, Ph.heart, () => family(f.id)),
              (
                'Kavya and Aarav',
                '25 weeks pregnant, with a toddler',
                const Look(hair: Hair.bun),
                Ph.heart,
                () => family('f1'),
              ),
              (
                'Meera and Diya',
                'Home with a 9-day-old',
                const Look(hair: Hair.long, baby: true),
                Ph.heart,
                () => family('f2'),
              ),
              (
                'Nisha',
                'Tracking her periods, hoping for a baby',
                const Look(hair: Hair.bob),
                Ph.heart,
                () => family('f3'),
              ),
            ],
          ),
          (
            'Someone who gives care',
            [
              for (final p in ownPros)
                (
                  p.name,
                  'Your practice',
                  null,
                  Ph.stethoscope,
                  () => pro(p.id),
                ),
              for (final (id, what) in [
                ('d1', 'Pregnancy doctor'),
                ('d2', 'Child doctor'),
                ('l1', 'Laboratory'),
                ('c1', 'Clinic with a team'),
                ('x1', 'Seller'),
              ])
                if (s.provider(id) case final p?)
                  (
                    p.name,
                    what,
                    ProviderFace.look(p),
                    needOf(p.specialty).icon,
                    () => pro(id),
                  ),
            ],
          ),
          (
            'Bridgr’s own team',
            [
              (
                'Operations',
                'Check providers, watch bookings, set rates',
                null,
                Ph.compassTool,
                () {
                  context.act.enterOps();
                  context.go('/o/overview');
                },
              ),
            ],
          ),
        ];

    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'For every step, someone beside you.',
          style: T.display.copyWith(
            fontSize: wide ? 58 : 37,
            height: 1.04,
            color: c.ink,
          ),
        ),
        gap(8),
        Text(
          'Periods, pregnancy, birth and growing up. The right doctor, test or answer at every step.',
          style: T.body.copyWith(color: c.soft),
        ),
        gap(20),
        if (!s.live && (own.isNotEmpty || ownPros.isNotEmpty)) ...[
          Btn(
            'Carry on as ${own.lastOrNull?.name ?? ownPros.last.name}',
            () => own.isNotEmpty ? family(own.last.id) : pro(ownPros.last.id),
            icon: PhFill.heart,
          ),
          gap(8),
        ],
        Btn(
          'Start with my family',
          () => open(false),
          icon: own.isEmpty || s.live ? PhFill.heart : Ph.plus,
          second: !s.live && own.isNotEmpty,
        ),
        gap(8),
        Btn(
          'I give care or services',
          () => open(true),
          second: true,
          icon: Ph.stethoscope,
        ),
        gap(8),
        Btn(
          'Just explore the app',
          s.live
              ? () => context.read<Session>().look(true)
              : () => _peek(context, people),
          second: true,
          icon: Ph.compass,
        ),
        gap(8),
        Text(
          'Look around with sample people. Nothing to fill in, and you can start your own any time.',
          textAlign: TextAlign.center,
          style: T.small.copyWith(color: c.soft),
        ),
        if (!s.live)
          Center(
            child: Quiet('Reset and start fresh', () => startFresh(context)),
          ),
        gap(8),
        const Center(child: LangPick()),
        gap(16),
        Text(
          '${s.live ? '' : 'This is a preview. People, clinics and prices are samples, payments are simulated, and what you enter stays on this device. '}'
          'Bridgr gives general information and does not replace a doctor. In an emergency call 108.',
          textAlign: TextAlign.center,
          style: T.small.copyWith(fontSize: T.least, color: c.faint),
        ),
      ],
    );
    final top = Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Wordmark(size: 24),
        ),
        const Spacer(),
        if (s.live)
          Btn(
            'Sign in',
            () => context.push('/account'),
            small: true,
            wide: false,
          )
        else
          const LeavePreview(),
      ],
    );
    final sky = c.mother.solid;
    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            Expanded(
              flex: 11,
              child: ColoredBox(
                color: sky,
                child: Stack(
                  children: [
                    Positioned.fill(child: const BridgeScene()),
                    Positioned(left: 24, top: 24, right: 24, child: top),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 9,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(48),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: words,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
    final size = MediaQuery.sizeOf(context),
        safe = MediaQuery.paddingOf(context);
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          WhiteClock(
            child: Container(
              height: (size.height * .43).clamp(250.0, 420.0),
              color: sky,
              child: Stack(
                children: [
                  // Below the clock, so the name never covers the family.
                  Positioned.fill(top: safe.top, child: const BridgeScene()),
                  Positioned(
                    left: 14,
                    right: 14,
                    top: safe.top + 12,
                    child: top,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(gutter, 24, gutter, 20 + safe.bottom),
            child: words,
          ),
        ],
      ),
    );
  }

  static void _peek(
    BuildContext context,
    List<(String, List<(String, String, Look?, IconData, VoidCallback)>)> all,
  ) => sheet(
    context,
    title: 'Explore as',
    body: (ctx, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, (group, list)) in all.indexed) ...[
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 16, bottom: 4),
            child: Text(group, style: T.label.copyWith(color: ctx.c.soft)),
          ),
          for (final (name, what, look, icon, go) in list)
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                Navigator.pop(ctx);
                go();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    ArchPortrait(
                      name: name,
                      tone: ctx.c.tone(
                        i == 0
                            ? ToneName.plain
                            : (i == 1 ? ToneName.care : ToneName.plain),
                      ),
                      size: 58,
                      look: look,
                      icon: look == null ? icon : null,
                    ),
                    gap(16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: T.strong.copyWith(color: ctx.c.ink),
                          ),
                          Text(
                            what,
                            style: T.small.copyWith(color: ctx.c.soft),
                          ),
                        ],
                      ),
                    ),
                    Icon(Ph.caretRight, size: 18, color: ctx.c.faint),
                  ],
                ),
              ),
            ),
        ],
      ],
    ),
  );
}

/// Families that come with the app, for looking around.
bool isSample(String id) =>
    const {'f1', 'f2', 'f3'}.contains(id) || id.startsWith('z');

/// Puts the app back to its first day, after asking.
Future<void> startFresh(BuildContext context) async {
  if (await confirm(
        context,
        title: 'Reset and start fresh?',
        text:
            'Everything you added on this device is deleted: people, measurements, photos, bookings. The sample people go back to how they were. This cannot be undone.',
        yes: 'Reset everything',
        danger: true,
      ) &&
      context.mounted) {
    final s = context.act;
    context.go('/');
    s.reset();
    say(context, 'Done. The app is as new.');
  }
}

/// Shared by listings on both sides of the marketplace.
String kindLabel(Provider p) => needOf(p.specialty).label;
