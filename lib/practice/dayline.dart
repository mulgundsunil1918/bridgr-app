import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import '../family/shared.dart';

Member? personOf(Store s, Booking b) =>
    s.familyBy(b.familyId)?.member(b.memberId);

String patient(Store s, Booking b) => personOf(s, b)?.name ?? 'Removed';

/// The face of whoever the booking is for.
class BookedFace extends StatelessWidget {
  const BookedFace(this.b, {super.key, this.size = 50});
  final Booking b;
  final double size;
  @override
  Widget build(BuildContext context) {
    final s = context.store, m = personOf(s, b);
    return m == null
        ? ArchPortrait(
            name: '',
            tone: context.c.tone(ToneName.plain),
            size: size,
            icon: Ph.user,
          )
        : MemberFace(m, s.now, size: size, photo: s.canSee(s.me.id, m.id));
  }
}

/// A day drawn as a line, with visits hanging on it and a mark for now.
class DayLine extends StatelessWidget {
  const DayLine(this.list, {super.key, this.who = false, this.on});
  final List<Booking> list;

  /// Name the provider too, for a clinic with a team.
  final bool who;

  /// The day shown, when it is today the line carries a mark for now.
  final DateTime? on;

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final today = on != null && daysBetween(on!, s.now) == 0;
    var mark = today ? list.indexWhere((b) => b.start.isAfter(s.now)) : -1;
    if (today && mark < 0) mark = list.length;
    final now = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 72,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: c.plain.bold,
              borderRadius: BorderRadius.circular(R.md),
            ),
            child: Text(
              When.time(s.now),
              textScaler: TextScaler.noScaling,
              style: T.label.copyWith(fontSize: T.least, color: c.ink),
            ),
          ),
          Expanded(child: Container(height: 2.5, color: c.plain.mark)),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, b) in list.indexed) ...[
            if (i == mark) now,
            _Slot(b, who: who),
            // A long gap is worth knowing about.
            if (today &&
                i + 1 < list.length &&
                b.end.isAfter(s.now) &&
                list[i + 1].start.difference(b.end).inMinutes >= 90)
              _Gap(list[i + 1].start),
          ],
          if (mark == list.length) now,
        ],
      ),
    );
  }
}

class _Gap extends StatelessWidget {
  const _Gap(this.until);
  final DateTime until;
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned(
        left: 34,
        top: 0,
        bottom: 0,
        child: Container(width: 3, color: context.c.plain.bold),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(80, 8, 0, 8),
        child: Text(
          'Free until ${When.time(until)}',
          style: T.small.copyWith(color: context.c.soft),
        ),
      ),
    ],
  );
}

class _Slot extends StatelessWidget {
  const _Slot(this.b, {required this.who});
  final Booking b;
  final bool who;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final (label, tone) = bookingTag(b.status);
    final past = !b.status.isOpen;
    final note = [
      if (who) s.provider(b.providerId)?.name ?? '',
      if (b.mode != Mode.clinic) b.mode.label,
      b.reason,
    ].where((x) => x.isNotEmpty).join('. ');
    return Stack(
      children: [
        Positioned(
          left: 34,
          top: 0,
          bottom: 0,
          child: Container(width: 3, color: c.plain.bold),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Container(
                width: 72,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  color: c.ground,
                  borderRadius: BorderRadius.circular(R.md),
                ),
                child: Text(
                  When.time(b.start),
                  textScaler: TextScaler.noScaling,
                  style: T.strong.copyWith(
                    fontSize: T.least,
                    color: past ? c.faint : c.ink,
                  ),
                ),
              ),
              gap(8),
              Expanded(
                child: Tile(
                  margin: EdgeInsets.zero,
                  pad: 12,
                  onTap: () => context.push('/p/booking/${b.id}'),
                  child: Row(
                    children: [
                      BookedFace(b, size: 54),
                      gap(12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              patient(s, b),
                              style: T.strong.copyWith(color: c.ink),
                            ),
                            Text(
                              b.what,
                              style: T.small.copyWith(
                                height: 1.3,
                                color: c.soft,
                              ),
                            ),
                            if (note.isNotEmpty)
                              Text(
                                note,
                                style: T.small.copyWith(
                                  height: 1.3,
                                  color: c.soft,
                                ),
                              ),
                            if (b.status != BookingStatus.confirmed) ...[
                              gap(8),
                              Tag(label, tone: tone),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
