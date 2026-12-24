import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/models.dart';
import '../domain/pregnancy.dart';
import 'keeps.dart';

/// The newest firsts of a child, or the letters to a baby not born yet, laid
/// out like small prints. The last one is always the next to be made.
class FirstsStrip extends StatelessWidget {
  const FirstsStrip(this.m, {super.key});
  final Member m;
  bool get letters => !m.isChild;

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final kind = letters ? KeepKind.letter : KeepKind.moment;
    final list = keepsOf(s, kind, m.id).toList()
      ..sort((a, b) => b.at.compareTo(a.at));
    final t = c.tone(letters ? ToneName.mother : ToneName.child);
    final all = '/f/${letters ? 'letters' : 'firsts'}/${m.id}';
    final big = math.max(1.0, MediaQuery.textScalerOf(context).scale(16) / 16);
    void add() => addMoment(context, m, kind: kind);

    Widget print(Widget top, String title, String sub, VoidCallback go) =>
        Padding(
          padding: const EdgeInsets.only(right: 10),
          child: SizedBox(
            width: 134 * math.min(big, 1.5),
            child: Tile(
              margin: EdgeInsets.zero,
              pad: 7,
              onTap: go,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(height: 88, child: top),
                  ),
                  gap(8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: T.strong.copyWith(
                        fontSize: 14,
                        height: 1.25,
                        color: c.ink,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(5, 2, 5, 4),
                    child: Text(
                      sub,
                      style: T.small.copyWith(
                        fontSize: 12,
                        height: 1.25,
                        color: c.soft,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

    String when(Keep x) {
      if (letters && m.edd != null) {
        final w = Pregnancy.weeksAt(m.edd!, x.at);
        if (w > 0 && w < 43) return 'Week $w';
      }
      return !letters && m.dob != null && !x.at.isBefore(m.dob!)
          ? 'At ${ageInWords(m.dob!, x.at)}'
          : When.date(x.at);
    }

    const drawn = [Dood.feet, Dood.star, Dood.balloon, Dood.kite, Dood.heart];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(gutter, 14, 12, 0),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        letters ? 'Dear baby' : '${m.name}’s firsts',
                        style: T.head.copyWith(color: c.ink),
                      ),
                    ),
                    Text(
                      letters
                          ? 'A line or a photo, to read one day'
                          : 'The days you will want back',
                      style: T.small.copyWith(color: c.soft),
                    ),
                  ],
                ),
              ),
              Quiet(list.isEmpty ? 'Open' : 'See all', () => context.push(all)),
            ],
          ),
        ),
        gap(8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(14, 0, 4, 0),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                print(
                  ColoredBox(
                    color: t.solid,
                    child: Center(
                      child: Icon(Ph.plus, size: 30, color: Colors.white),
                    ),
                  ),
                  letters ? 'Write a page' : 'Keep a first',
                  list.isEmpty
                      ? (letters
                            ? 'Or a bump photo'
                            : 'A smile, a word, a step')
                      : 'With a photo',
                  add,
                ),
                for (final (i, x) in list.take(8).indexed)
                  print(
                    x.image != null
                        ? Image.memory(
                            base64Decode(x.image!),
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                            semanticLabel: 'Photo: ${x.text}',
                          )
                        : ColoredBox(
                            color: t.bold,
                            child: Center(
                              child: Doodle(
                                drawn[(x.text.length + i) % drawn.length],
                                size: 52,
                                color: t.deep,
                              ),
                            ),
                          ),
                    x.text,
                    when(x),
                    () => context.push(all),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
