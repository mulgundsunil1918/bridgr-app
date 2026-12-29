import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' show ReadContext;

import '../cloud/cloud.dart';
import '../cloud/live.dart';
import '../design/kit.dart';
import '../domain/store.dart';
import 'privacy.dart';
import 'scope.dart';
import 'session.dart';
import 'welcome.dart';

String tabOf(Role r) => switch (r) {
  Role.provider => '/p/today',
  Role.ops => '/o/overview',
  _ => '/f/today',
};

/// The start page of a build with a server.
class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  bool going = false;

  void _to(Role r) {
    if (going) return;
    going = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      going = false;
      if (!mounted) return;
      final s = context.act as LiveStore, p = s.wanted;
      if (s.role != r) return;
      s.wanted = null;
      context.go(
        p != null && p.startsWith(tabOf(r).substring(0, 3)) ? p : tabOf(r),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store as LiveStore;
    if (s.uid == '') return const Welcome();
    if (s.role != Role.none) {
      _to(s.role);
      return const _Opening();
    }
    if (!s.ready || s.opening) return const _Opening();
    final f = s.ownFamily, c = context.c;
    if (s.autoOpen) {
      final only = [
        if (f != null) Role.family,
        if (s.ownPractice) Role.provider,
        if (s.onTeam) Role.ops,
      ];
      s.autoOpen = false;
      if (only.length == 1) {
        WidgetsBinding.instance.addPostFrameCallback((_) => s.go(only.single));
        return const _Opening();
      }
    }
    return Screen(
      width: 560,
      back: false,
      header: const Padding(
        padding: EdgeInsets.fromLTRB(gutter, 20, gutter, 16),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Wordmark(size: 26, color: Colors.white),
        ),
      ),
      tone: ToneName.mother,
      doodles: const [Dood.heart, Dood.star, Dood.spark],
      title: f == null && !s.ownPractice && !s.onTeam
          ? 'What brings you here?'
          : 'Where to?',
      children: [
        Rows([
          if (f != null)
            Item(
              lead: const Glyph(Ph.usersThree),
              title: 'My family',
              sub: 'Plan, bookings and records',
              go: true,
              onTap: () => s.go(Role.family),
            ),
          if (s.ownPractice)
            Item(
              lead: const Glyph(Ph.firstAidKit, tone: ToneName.plain),
              title: 'My practice',
              sub: 'Bookings, families and earnings',
              go: true,
              onTap: () => s.go(Role.provider),
            ),
          if (s.onTeam)
            Item(
              lead: const Glyph(Ph.compassTool, tone: ToneName.plain),
              title: 'Bridgr team',
              sub: 'Onboarding, bookings, payments and support',
              go: true,
              onTap: () => s.go(Role.ops),
            ),
          if (f == null) ...[
            Item(
              lead: const Glyph(Ph.usersThree),
              title: 'Set up my family',
              sub: 'For a pregnancy, a baby or an older child',
              go: true,
              onTap: () => context.push('/start/family'),
            ),
            Item(
              lead: const Glyph(Ph.shareNetwork, tone: ToneName.plain),
              title: 'Join my family with a code',
              sub: 'If your partner already uses Bridgr',
              go: true,
              onTap: () => _join(context, s),
            ),
          ],
          if (!s.ownPractice)
            Item(
              lead: const Glyph(Ph.firstAidKit, tone: ToneName.plain),
              title: 'List my practice',
              sub: s.config.joining
                  ? 'Doctors, therapists, nurses, labs, clinics and sellers'
                  : (s.config.note.isEmpty
                        ? 'We are not adding new listings for now'
                        : s.config.note),
              go: s.config.joining,
              onTap: s.config.joining
                  ? () => context.push('/start/provider')
                  : null,
            ),
          if (!s.onTeam)
            Item(
              lead: const Glyph(Ph.compassTool, tone: ToneName.plain),
              title: 'Join the Bridgr team',
              sub: 'With a code from the person who runs it',
              go: true,
              onTap: () => _join(context, s, team: true),
            ),
        ], indent: 78),
        gap(24),
        Pad(
          child: Text(
            'Signed in as ${s.cloud.email ?? ''}',
            style: T.small.copyWith(color: c.faint),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: gutter - 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              children: [
                Quiet('Sign out', s.signOut),
                Quiet('Delete my account', () => eraseSheet(context)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _join(BuildContext context, LiveStore s, {bool team = false}) {
    final code = TextEditingController(), name = TextEditingController();
    var busy = false;
    sheet(
      context,
      title: team ? 'Join the Bridgr team' : 'Join my family',
      body: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Labelled(
            'Code',
            Input(
              code,
              label: 'Code',
              hint: 'ABCD-EFGH-JKMN',
              focus: true,
              onChanged: (_) => set(() {}),
            ),
            help: team
                ? 'The owner makes it under Team, Invite. It works once.'
                : 'The other adult finds it under Family, Adults, Invite.',
          ),
          Labelled(
            'Your name',
            Input(name, label: 'Your name', onChanged: (_) => set(() {})),
          ),
          Btn(
            busy ? 'Joining' : 'Join',
            busy || code.text.trim().length < 10 || name.text.trim().isEmpty
                ? null
                : () async {
                    set(() => busy = true);
                    final ok = team
                        ? await s.joinStaff(code.text, name.text)
                        : await s.join(code.text, name.text);
                    if (!ctx.mounted) return;
                    if (ok) return Navigator.pop(ctx);
                    set(() => busy = false);
                  },
          ),
        ],
      ),
    );
  }
}

class _Opening extends StatefulWidget {
  const _Opening();
  @override
  State<_Opening> createState() => _OpeningState();
}

class _OpeningState extends State<_Opening> {
  bool slow = false;
  Timer? _wait;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _wait?.cancel();
    slow = false;
    _wait = Timer(const Duration(seconds: 8), () {
      if (mounted) setState(() => slow = true);
    });
  }

  @override
  void dispose() {
    _wait?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c, s = context.act as LiveStore;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(16),
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Wordmark(size: 24),
                ),
                gap(16),
                const Bones(),
                gap(20),
                Text(
                  slow
                      ? 'Bridgr cannot be reached. Check that you are connected to the internet. Nothing you saved is lost.'
                      : 'Opening your account',
                  style: T.body.copyWith(color: c.soft),
                ),
                gap(16),
                if (slow)
                  Btn('Try again', () {
                    setState(_start);
                    s.retry();
                  }, icon: Ph.arrowClockwise),
                Quiet('Sign out', s.signOut),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Create an account, or sign in to one.
class AccountPage extends StatefulWidget {
  const AccountPage({super.key, this.isNew = false, this.next});
  final bool isNew;

  /// Where a new account goes first: `family` or `provider`.
  final String? next;
  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  late bool isNew = widget.isNew;
  final email = TextEditingController(), password = TextEditingController();
  String? problem, told;
  bool busy = false, show = false;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  bool get ok =>
      RegExp(r'^\S+@\S+\.\S+$').hasMatch(email.text.trim()) &&
      password.text.length >= (isNew ? 8 : 1);

  Future<void> _go() async {
    if (!ok || busy) return;
    final net = (context.act as LiveStore).cloud, router = GoRouter.of(context);
    setState(() {
      busy = true;
      problem = told = null;
    });
    try {
      await (isNew ? net.signUp : net.signIn)(email.text.trim(), password.text);
      TextInput.finishAutofillContext();
      router.go('/');
      if (isNew && widget.next != null) router.push('/start/${widget.next}');
    } on Trouble catch (e) {
      if (mounted) setState(() => problem = e.words);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _forgot() async {
    final to = email.text.trim();
    if (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(to)) {
      setState(() => problem = 'Type your email first, then tap this again.');
      return;
    }
    try {
      await (context.act as LiveStore).cloud.sendReset(to);
    } on Trouble catch (e) {
      // Whether an account exists stays private; only say what helps.
      if (e.words.startsWith('No connection')) {
        if (mounted) setState(() => problem = e.words);
        return;
      }
    }
    if (mounted) {
      setState(() {
        problem = null;
        told =
            'If $to has an account, a link to set a new password is on its way.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Screen(
      width: 480,
      tone: ToneName.mother,
      doodles: const [Dood.star, Dood.heart, Dood.spark],
      title: isNew ? 'Create your account' : 'Sign in',
      lead: isNew
          ? (widget.next == 'provider'
                ? 'One account for your practice. You add your details next.'
                : 'One account keeps your family’s plan and records together on every phone you use.')
          : null,
      children: [
        Pad(
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Labelled(
                  'Email',
                  Input(
                    email,
                    label: 'Email',
                    type: TextInputType.emailAddress,
                    autofill: const [AutofillHints.email],
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                Labelled(
                  'Password',
                  Input(
                    password,
                    label: 'Password',
                    hidden: !show,
                    autofill: [
                      isNew
                          ? AutofillHints.newPassword
                          : AutofillHints.password,
                    ],
                    onChanged: (_) => setState(() {}),
                    onDone: (_) => _go(),
                  ),
                  help: isNew ? 'At least 8 characters.' : null,
                ),
                Container(
                  alignment: Alignment.centerLeft,
                  transform: Matrix4.translationValues(-8, 0, 0),
                  child: Wrap(
                    children: [
                      Quiet(
                        show ? 'Hide password' : 'Show password',
                        () => setState(() => show = !show),
                      ),
                      if (!isNew) Quiet('I forgot it', _forgot),
                    ],
                  ),
                ),
                if (problem ?? told case final String x) ...[
                  gap(8),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      x,
                      style: T.body.copyWith(
                        color: problem != null ? c.danger : c.soft,
                      ),
                    ),
                  ),
                ],
                gap(16),
                if (isNew) ...[
                  const PolicyFolds(),
                  gap(8),
                  Text(
                    'By creating an account you say that you are 18 or older and agree to both.',
                    style: T.small.copyWith(color: c.soft),
                  ),
                  gap(16),
                ],
                Btn(
                  busy ? 'One moment' : (isNew ? 'Create account' : 'Sign in'),
                  ok && !busy ? _go : null,
                ),
                gap(8),
                Container(
                  alignment: Alignment.centerLeft,
                  transform: Matrix4.translationValues(-8, 0, 0),
                  child: Quiet(
                    isNew ? 'I already have an account' : 'I am new here',
                    () => setState(() {
                      isNew = !isNew;
                      problem = told = null;
                    }),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Deleting an account asks for the password, so a phone left on a table is
/// not enough.
void eraseSheet(BuildContext context) {
  final s = context.act as LiveStore, router = GoRouter.of(context);
  final p = TextEditingController();
  var busy = false;
  String? problem;
  sheet(
    context,
    title: 'Delete my account?',
    body: (ctx, set) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          [
            if (s.ownFamily != null)
              'If you set up this family, everyone in it, their records, diary, messages and sharing are deleted for all adults, and open bookings are cancelled. If you joined it, only your access ends.',
            if (s.ownPractice)
              'Your listing closes and open visits are cancelled.',
            'Providers keep their own notes of visits that took place. This cannot be undone.',
          ].join(' '),
          style: T.body.copyWith(color: ctx.c.soft),
        ),
        gap(16),
        Labelled(
          'Your password',
          Input(
            p,
            label: 'Your password',
            hidden: true,
            error: problem,
            onChanged: (_) => set(() {}),
          ),
        ),
        Btn(
          busy ? 'Deleting' : 'Delete everything',
          p.text.isEmpty || busy
              ? null
              : () async {
                  set(() => (busy = true, problem = null));
                  final ok = await s.eraseAccount(p.text);
                  if (ok) router.go('/');
                  if (!ctx.mounted) return;
                  if (ok) return Navigator.pop(ctx);
                  set(() {
                    busy = false;
                    problem = s.problem == ''
                        ? 'That did not work.'
                        : s.problem;
                  });
                },
          danger: true,
        ),
        gap(8),
        Btn('Keep my account', () => Navigator.pop(ctx), second: true),
      ],
    ),
  );
}

/// Adults who can open this family. Only for real accounts.
class Adults extends StatelessWidget {
  const Adults({super.key, this.top = 18});
  final double top;
  @override
  Widget build(BuildContext context) {
    final s = context.store as LiveStore, c = context.c;
    return Section(
      'Adults',
      top: top,
      action: 'Invite',
      onAction: () => _invite(context, s),
      children: [
        Rows([
          for (final a in s.adults.entries)
            Item(
              lead: ArchPortrait(
                name: a.value,
                tone: c.tone(ToneName.plain),
                size: 48,
              ),
              title: a.key == s.uid ? '${a.value} (you)' : a.value,
              sub: a.key == s.adults.keys.first
                  ? 'Set up this family'
                  : 'Can see everything and book',
              trail: s.isFirstAdult == (a.key == s.uid)
                  ? null
                  : Quiet(a.key == s.uid ? 'Leave' : 'Remove', () async {
                      final me = a.key == s.uid;
                      if (await confirm(
                        context,
                        title: me ? 'Leave this family?' : 'Remove ${a.value}?',
                        text: me
                            ? 'You will no longer see its plan, bookings or records.'
                            : 'They lose access to everything here straight away.',
                        yes: me ? 'Leave' : 'Remove',
                        danger: true,
                      )) {
                        await s.removeAdult(a.key);
                      }
                    }),
            ),
        ], indent: 76),
      ],
    );
  }

  Future<void> _invite(BuildContext context, LiveStore s) async {
    final code = await s.invite();
    if (code == null || !context.mounted) return;
    sheet(
      context,
      title: 'Invite another adult',
      body: (ctx, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'They create their own account, choose “Join my family with a code” and type this. It works once, for 7 days, and gives them full access.',
            style: T.body.copyWith(color: ctx.c.soft),
          ),
          gap(16),
          SelectableText(
            code,
            textAlign: TextAlign.center,
            style: T.title.copyWith(color: ctx.c.ink, letterSpacing: 1.5),
          ),
          gap(16),
          Btn('Copy the code', () {
            Clipboard.setData(ClipboardData(text: code));
            Navigator.pop(ctx);
            say(context, 'Copied. Send it only to them.');
          }, icon: Ph.copy),
        ],
      ),
    );
  }
}

/// Shown in the sample world when this build also has real accounts.
class LeavePreview extends StatelessWidget {
  const LeavePreview({super.key});
  @override
  Widget build(BuildContext context) => context.read<Session>().account == null
      ? const SizedBox.shrink()
      : Quiet('Leave the preview', () => context.read<Session>().look(false));
}
