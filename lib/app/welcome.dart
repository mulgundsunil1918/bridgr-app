import 'dart:math' as math;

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
        <
          (
            String,
            List<(String, String, Look?, IconData, ToneName, VoidCallback)>,
          )
        >[
          (
            'A family',
            [
              for (final f in own)
                (
                  f.name,
                  'Your family',
                  null,
                  Ph.heart,
                  ToneName.plain,
                  () => family(f.id),
                ),
              (
                'Kavya and Aarav',
                '25 weeks pregnant, with a toddler',
                const Look(hair: Hair.bun),
                Ph.heart,
                ToneName.mother,
                () => family('f1'),
              ),
              (
                'Meera and Diya',
                'Home with a 9-day-old',
                const Look(hair: Hair.long, baby: true),
                Ph.heart,
                ToneName.child,
                () => family('f2'),
              ),
              (
                'Nisha',
                'Tracking her periods, hoping for a baby',
                const Look(hair: Hair.bob),
                Ph.heart,
                ToneName.cycle,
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
                  needOf(p.specialty).tone,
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
                    needOf(p.specialty).tone,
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
                ToneName.plain,
                () {
                  context.act.enterOps();
                  context.go('/o/overview');
                },
              ),
            ],
          ),
        ];

    final again = !s.live && (own.isNotEmpty || ownPros.isNotEmpty);
    // Which card was touched is already an answer to the first question.
    void begin(String who) =>
        s.live ? open(false) : context.push('/start/family?for=$who');

    final top = OnColour(
      ToneName.mother,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(gutter, 4, 8, 4),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Wordmark(size: 24, color: Colors.white),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LangLinks(),
                if (s.live)
                  Quiet('Sign in', () => context.push('/account'))
                else
                  const LeavePreview(),
              ],
            ),
          ],
        ),
      ),
    );
    final words = OnColour(
      ToneName.mother,
      child: Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                'For every step, someone beside you.',
                style: T.display.copyWith(
                  fontSize: wide ? 52 : 34,
                  height: 1.08,
                  color: context.c.ink,
                ),
              ),
            ),
            gap(8),
            Text(
              'Periods, pregnancy, birth and growing up. The right doctor, test or answer at every step.',
              style: T.body.copyWith(color: context.c.ink),
            ),
          ],
        ),
      ),
    );
    final main = again
        ? Btn(
            'Carry on as ${own.lastOrNull?.name ?? ownPros.last.name}',
            () => own.isNotEmpty ? family(own.last.id) : pro(ownPros.last.id),
            icon: PhFill.heart,
          )
        : Btn('Start with my family', () => open(false), icon: PhFill.heart);
    final card = OneCard([
      Choice(
        Ph.babyCarriage,
        'Pregnancy',
        () => begin('pregnancy'),
        sub: 'Visits, scans and birth',
        tone: ToneName.mother,
      ),
      Choice(
        Ph.flower,
        'Women’s health',
        () => begin('women'),
        sub: 'Periods, fertility, planning',
        tone: ToneName.cycle,
      ),
      Choice(
        Ph.baby,
        'Child',
        () => begin('child'),
        sub: 'Growth, vaccines, up to 18',
        tone: ToneName.child,
      ),
    ]);
    final ways = Rows([
      if (again)
        Item(
          lead: const Glyph(Ph.plus),
          title: 'Start with my family',
          sub: 'Set up another family on this device',
          go: true,
          onTap: () => open(false),
        ),
      Item(
        lead: const Glyph(Ph.compass),
        title: 'Just explore the app',
        sub: 'Sample people, and nothing to fill in',
        go: true,
        onTap: s.live
            ? () => context.read<Session>().look(true)
            : () => _peek(context, people),
      ),
      Item(
        lead: const Glyph(Ph.stethoscope),
        title: 'I give care or services',
        sub: 'Doctors, nurses, therapists, labs, nannies and shops',
        go: true,
        onTap: () => open(true),
      ),
    ], indent: 78);
    final small = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!s.live)
          Center(
            child: Quiet('Reset and start fresh', () => startFresh(context)),
          ),
        Pad(
          top: s.live ? 16 : 0,
          child: Text(
            '${s.live ? '' : 'This is a preview. People, clinics and prices are samples, payments are simulated, and what you enter stays on this device. '}'
            'Bridgr gives general information and does not replace a doctor. In an emergency call 108.',
            textAlign: TextAlign.center,
            style: T.small.copyWith(fontSize: T.least, color: c.faint),
          ),
        ),
      ],
    );
    final size = MediaQuery.sizeOf(context),
        safe = MediaQuery.paddingOf(context);
    Widget page(Widget w) => Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: deskWidth),
        child: w,
      ),
    );
    // The water under the bridge runs on behind the card, down to the page.
    const water = ToneName.child;
    final Widget hero;
    if (wide) {
      const scene = 420.0;
      final w = size.width;
      hero = SizedBox(
        height: (size.height * .66).clamp(560.0, 640.0).roundToDouble(),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: scene,
              child: BridgeScene(
                people: .5 + 230 / w,
                sun: math.min(.5 + 440 / w, 1 - 100 / w),
              ),
            ),
            page(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  gap(8),
                  top,
                  gap(24),
                  Pad(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            words,
                            gap(20),
                            SizedBox(
                              width: 300,
                              child: OnColour(ToneName.mother, child: main),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else {
      hero = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          gap(safe.top),
          top,
          gap(8),
          Pad(child: words),
          SizedBox(
            height: (size.height * .3).clamp(190.0, 260.0).roundToDouble(),
            child: const BridgeScene(),
          ),
        ],
      );
    }
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.only(bottom: 24 + safe.bottom),
        children: [
          WhiteClock(
            child: ColoredBox(color: c.mother.solid, child: hero),
          ),
          Seam(water, card),
          page(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                gap(16),
                if (!wide) ...[Pad(child: main), gap(12)],
                ways,
                gap(8),
                small,
              ],
            ),
          ),
        ],
      ),
    );
  }

  static void _peek(
    BuildContext context,
    List<
      (String, List<(String, String, Look?, IconData, ToneName, VoidCallback)>)
    >
    all,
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
          for (final (name, what, look, icon, tone, go) in list)
            InkWell(
              borderRadius: BorderRadius.circular(R.md),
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
                      tone: ctx.c.tone(tone),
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
