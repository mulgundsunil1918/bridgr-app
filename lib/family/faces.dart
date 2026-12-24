import 'package:flutter/material.dart';

import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/content.dart';
import '../domain/models.dart';

/// A woman whose days turn around her own cycle: not pregnant, and past the
/// first three months after a birth.
bool cyclic(Member m, DateTime now) =>
    !m.isChild &&
    !m.isPregnant &&
    (m.birthDate == null || daysBetween(m.birthDate!, now) > 84);

ToneName stageTone(Stage s) => switch (s) {
  Stage.pregnancy => ToneName.coral,
  Stage.birth => ToneName.teal,
  Stage.newborn => ToneName.amber,
  Stage.childhood => ToneName.blue,
  Stage.development => ToneName.teal,
};

/// The colour a person carries through the app.
ToneName toneOf(Member m, DateTime now) =>
    cyclic(m, now) ? ToneName.amber : stageTone(CarePlan.stageOf(m, now));

const _tops = [
  Color(0xFF1E9C8B),
  Color(0xFF4A86D8),
  Color(0xFFE76A52),
  Color(0xFFF7F9FF),
  Color(0xFFFFCB5C),
];

/// A drawn face for a family member. It follows role and age, nothing else.
Look lookOf(Member m, DateTime now) {
  final n = Look.pick(m.id, 97);
  final skin = 1 + n % 2;
  if (!m.isChild) {
    return Look(
      skin: skin,
      hair: const [Hair.long, Hair.bun, Hair.bob][n % 3],
      top: _tops[n % 3],
      baby: m.birthDate != null && daysBetween(m.birthDate!, now) < 200,
    );
  }
  final years = m.dob == null ? 4 : daysBetween(m.dob!, now) ~/ 365.25;
  return Look(
    skin: skin,
    age: years,
    hair: years < 3
        ? Hair.tuft
        : (m.sex == Sex.girl
              ? Hair.bob
              : (m.sex == Sex.boy ? Hair.side : Hair.curls)),
    top: _tops[(n + 2) % 5],
  );
}

/// Faces for the made-up providers of the preview. A real provider shows
/// their initials: we do not guess what somebody looks like.
const _sample = <String, Look>{
  'd1': Look(hair: Hair.bun, coat: true, top: Color(0xFF1E9C8B)),
  'd2': Look(
    hair: Hair.short,
    skin: 2,
    coat: true,
    top: Color(0xFF4A86D8),
    glasses: true,
  ),
  'd3': Look(hair: Hair.scarf, skin: 0, top: Color(0xFF4A86D8)),
  'd4': Look(
    hair: Hair.bob,
    skin: 2,
    coat: true,
    glasses: true,
    top: Color(0xFFE76A52),
  ),
  'd5': Look(
    hair: Hair.short,
    skin: 0,
    coat: true,
    beard: true,
    top: Color(0xFF1E9C8B),
  ),
  'd6': Look(hair: Hair.long, skin: 1, coat: true, top: Color(0xFFFFCB5C)),
  'd7': Look(
    hair: Hair.side,
    skin: 1,
    coat: true,
    grey: true,
    top: Color(0xFF4A86D8),
  ),
  'd8': Look(hair: Hair.bun, skin: 3, coat: true, top: Color(0xFFE76A52)),
  'd9': Look(hair: Hair.short, skin: 1, coat: true, top: Color(0xFFFFCB5C)),
  'a1': Look(hair: Hair.curls, skin: 1, top: Color(0xFFE76A52)),
  'a2': Look(hair: Hair.bun, skin: 2, grey: true, top: Color(0xFFF7F9FF)),
  'a3': Look(hair: Hair.side, skin: 2, beard: true, top: Color(0xFF1E9C8B)),
  'a4': Look(hair: Hair.bob, skin: 0, top: Color(0xFFFFCB5C)),
  'a5': Look(hair: Hair.long, skin: 2, glasses: true, top: Color(0xFF4A86D8)),
  'q1': Look(
    hair: Hair.side,
    skin: 1,
    coat: true,
    glasses: true,
    top: Color(0xFFE76A52),
  ),
  'q2': Look(hair: Hair.bun, skin: 1, top: Color(0xFF1E9C8B)),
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
  static Look? look(Provider p) => p.sample ? _sample[p.id] : null;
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
