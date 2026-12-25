import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../design/kit.dart';
import 'push.dart';

Future<void> _switch(BuildContext context, bool want) async {
  final done = await context.read<Push>().set(want);
  if (!context.mounted) return;
  if (!done) {
    say(
      context,
      want
          ? kIsWeb
                ? 'That did not work. Check the internet, and allow notifications for this site in your browser.'
                : 'That did not work. Check the internet, and allow notifications for Bridgr in your phone’s settings.'
          : 'That did not work. Please try again.',
    );
  } else if (want) {
    say(
      context,
      kIsWeb
          ? 'This browser will tell you when there is news'
          : 'This phone will tell you when there is news',
    );
  }
}

/// The switch in Settings. Not shown where a push cannot arrive, such as in the
/// sample preview.
class NewsSwitch extends StatelessWidget {
  const NewsSwitch({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<Push>(), c = context.c;
    if (!p.possible) {
      if (!Push.needsHomeScreen) return const SizedBox.shrink();
      return Pad(
        top: 12,
        child: Text(
          'To be told of news on an iPhone, add Bridgr to your Home Screen from Safari’s Share menu, and open it from there.',
          style: T.small.copyWith(color: c.soft),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Rows([
        SwitchListTile(
          contentPadding: const EdgeInsets.fromLTRB(18, 4, 14, 4),
          value: p.on,
          onChanged: p.busy ? null : (v) => _switch(context, v),
          title: Text(
            'Tell me when there is news',
            style: T.strong.copyWith(color: c.ink),
          ),
          subtitle: Text(
            kIsWeb
                ? 'Replies, messages and changes, even when this page is closed. It never says who or what.'
                : 'Replies, messages and changes, even when Bridgr is closed. The lock screen never says who or what.',
            style: T.small.copyWith(color: c.soft),
          ),
        ),
      ], indent: 18),
    );
  }
}

/// Offered where someone is waiting for an answer, until it is on.
class NewsOffer extends StatelessWidget {
  const NewsOffer({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<Push>();
    if (!p.possible || p.on) return const SizedBox.shrink();
    return Pad(
      top: 10,
      child: Btn(
        kIsWeb
            ? 'Tell me in this browser when there is news'
            : 'Tell me on this phone when there is news',
        p.busy ? null : () => _switch(context, true),
        second: true,
        icon: Ph.bellRinging,
      ),
    );
  }
}
