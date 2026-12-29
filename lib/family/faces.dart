import 'package:flutter/material.dart';

import '../app/portrait.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/content.dart';
import '../domain/cycle.dart';
import '../domain/models.dart';

ToneName stageTone(Stage s) => switch (s) {
  Stage.pregnancy => ToneName.mother,
  Stage.birth => ToneName.mother,
  Stage.newborn => ToneName.child,
  Stage.childhood => ToneName.child,
  Stage.development => ToneName.child,
};

/// The colour a person carries through the app.
ToneName toneOf(Member m, DateTime now) =>
    cyclic(m, now) ? ToneName.cycle : stageTone(CarePlan.stageOf(m, now));

/// A drawn face for a family member. It follows role and age, nothing else.
Look lookOf(Member m, DateTime now) {
  final n = Look.pick(m.id, 97);
  if (!m.isChild) {
    return Look(
      hair: const [Hair.long, Hair.bun, Hair.bob][n % 3],
      baby: m.birthDate != null && daysBetween(m.birthDate!, now) < 200,
    );
  }
  final years = m.dob == null ? 4 : daysBetween(m.dob!, now) ~/ 365.25;
  return Look(
    age: years,
    hair: years < 3
        ? Hair.tuft
        : (m.sex == Sex.girl
              ? Hair.bob
              : (m.sex == Sex.boy ? Hair.side : Hair.curls)),
  );
}

/// Faces for the made-up providers of the preview. A real provider shows
/// their initials: we do not guess what somebody looks like.
const _sample = <String, Look>{
  'd1': Look(hair: Hair.bun, coat: true),
  'd2': Look(hair: Hair.short, coat: true, glasses: true),
  'd3': Look(hair: Hair.scarf),
  'd4': Look(hair: Hair.bob, coat: true, glasses: true),
  'd5': Look(hair: Hair.short, coat: true, beard: true),
  'd6': Look(hair: Hair.long, coat: true),
  'd7': Look(hair: Hair.side, coat: true, grey: true),
  'd8': Look(hair: Hair.bun, coat: true),
  'd9': Look(hair: Hair.short, coat: true),
  'a1': Look(hair: Hair.curls),
  'a2': Look(hair: Hair.bun, grey: true),
  'a3': Look(hair: Hair.side, beard: true),
  'a4': Look(hair: Hair.bob),
  'a5': Look(hair: Hair.long, glasses: true),
  'e1': Look(hair: Hair.bun),
  'e2': Look(hair: Hair.short),
  'e3': Look(hair: Hair.curls, glasses: true),
  'q1': Look(hair: Hair.side, coat: true, glasses: true),
  'q2': Look(hair: Hair.bun),
};

class MemberFace extends StatelessWidget {
  const MemberFace(
    this.m,
    this.now, {
    super.key,
    this.size = 52,
    this.photo = true,
  });
  final Member m;

  /// False for somebody who may not see this person’s photo.
  final bool photo;
  final DateTime now;
  final double size;
  @override
  Widget build(BuildContext context) => ArchPortrait(
    name: m.name,
    tone: context.c.tone(toneOf(m, now)),
    size: size,
    look: lookOf(m, now),
    photo: photo && m.photo != '' ? photoBytes(m.photo) : null,
  );
}

/// This person at the edge of a page: the photo, or the drawn figure.
class MemberArt extends StatelessWidget {
  const MemberArt(
    this.m,
    this.now, {
    super.key,
    this.width = 116,
    this.photo = true,
  });
  final Member m;
  final DateTime now;
  final double width;
  final bool photo;
  @override
  Widget build(BuildContext context) => !photo || m.photo == ''
      ? Person(lookOf(m, now), width: width, tone: toneOf(m, now))
      : Padding(
          padding: EdgeInsets.only(bottom: width * .12, right: width * .06),
          child: RoundPhoto(m.photo, size: width),
        );
}

/// This person inside a small circle that the parent has already drawn.
class MemberDot extends StatelessWidget {
  const MemberDot(
    this.m,
    this.now, {
    super.key,
    required this.size,
    this.twins = const [],
  });

  /// Born together, these look alike when drawn, so each gets a letter.
  final List<Member> twins;
  final Member m;
  final DateTime now;
  final double size;
  @override
  Widget build(BuildContext context) {
    if (m.photo != '') return RoundPhoto(m.photo, size: size);
    final tone = toneOf(m, now), t = context.base.tone(tone);
    return Container(
      width: size,
      height: size,
      color: t.bold,
      alignment: twins.isEmpty ? Alignment.bottomCenter : Alignment.center,
      child: twins.isEmpty
          ? Person(lookOf(m, now), width: size * .82, tone: tone)
          : Text(
              _short(m, twins),
              textScaler: TextScaler.noScaling,
              style: T.head.copyWith(color: t.deep),
            ),
    );
  }
}

class ProviderFace extends StatelessWidget {
  const ProviderFace(this.p, {super.key, this.size = 62});
  final Provider p;
  final double size;
  static Look? look(Provider p) {
    if (!p.sample) return null;
    if (_sample[p.id] case final x?) return x;
    // The larger crowd of samples: `zw…` are women and `zm…` are men.
    if (!p.id.startsWith('z') ||
        p.kind != ProviderKind.person ||
        p.specialty == 'scan') {
      return null;
    }
    final n = Look.pick(p.id, 97);
    final coat = p.name.startsWith('Dr. ');
    return p.id[1] == 'w'
        ? Look(
            hair: const [
              Hair.bun,
              Hair.bob,
              Hair.long,
              Hair.curls,
            ][p.name.length % 4],
            coat: coat,
            glasses: n % 3 == 0,
          )
        : Look(
            hair: n.isEven ? Hair.short : Hair.side,
            coat: coat,
            beard: n % 3 == 0,
            glasses: n % 4 == 0,
          );
  }

  @override
  Widget build(BuildContext context) {
    final n = needOf(p.specialty);
    return ArchPortrait(
      name: p.name,
      tone: context.base.tone(Wearing.or(context, n.tone)),
      cloth: Wearing.or(context, n.tone),
      size: size,
      look: look(p),
      // A centre is a place, even when one person signed up for it.
      icon:
          p.kind == ProviderKind.person &&
              !const {'scan', 'lab', 'hearing', 'vaccine'}.contains(p.specialty)
          ? null
          : n.icon,
    );
  }
}

/// One letter, or two when twins share the first.
String _short(Member m, List<Member> with_) {
  final a = m.name.characters;
  // “Baby 1” and “Baby 2” differ only at the end.
  if (RegExp(r'^Baby \d$').hasMatch(m.name)) return a.last;
  return with_.any((x) => x.name.characters.first == a.first)
      ? a.take(2).toString()
      : a.first;
}
