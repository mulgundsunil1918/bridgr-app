import 'package:flutter/material.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/models.dart';
import '../domain/store.dart';

/// Twins and triplets mostly do things together. One tick here saves writing
/// everything twice. Weight, height and doses stay apart: they differ.
class AlsoFor extends StatelessWidget {
  const AlsoFor(this.others, this.on, this.onPick, {super.key, this.top = 0});
  final List<Member> others;

  /// The ids that are ticked. Changed in place.
  final Set<String> on;
  final VoidCallback onPick;
  final double top;
  @override
  Widget build(BuildContext context) => others.isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: EdgeInsets.only(top: top, bottom: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final x in others)
                Pick(
                  'Also for ${x.name}',
                  on.contains(x.id),
                  () {
                    on.contains(x.id) ? on.remove(x.id) : on.add(x.id);
                    onPick();
                  },
                  icon: on.contains(x.id) ? Ph.check : Ph.plus,
                ),
            ],
          ),
        );
}

/// The same tick on a page used all day. It stays on until it is turned off,
/// and only this phone remembers it.
class AlsoBar extends StatelessWidget {
  const AlsoBar(this.m, this.what, {super.key});
  final Member m;
  final String what;

  static String _key(Member m, String what) => 'also.$what.${m.id}';

  static List<Member> of(Store s, Member m, String what) {
    final on = (s.picks[_key(m, what)] ?? '').split(',').toSet();
    return s.bornWith(m).where((x) => on.contains(x.id)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, all = s.bornWith(m);
    if (all.isEmpty) return const SizedBox.shrink();
    final on = {for (final x in of(s, m, what)) x.id};
    return Pad(
      child: AlsoFor(
        all,
        on,
        () => s.pickFor(_key(m, what), on.isEmpty ? null : on.join(',')),
      ),
    );
  }
}
