import 'package:flutter/material.dart';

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
  const MemberFace(this.m, this.now, {super.key, this.size = 52});
  final Member m;
  final DateTime now;
  final double size;
  @override
  Widget build(BuildContext context) => ArchPortrait(
    name: m.name,
    tone: context.c.tone(toneOf(m, now)),
    size: size,
    look: lookOf(m, now),
  );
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
      tone: context.c.tone(n.tone),
      size: size,
      look: look(p),
      icon: p.kind == ProviderKind.person ? null : n.icon,
    );
  }
}
