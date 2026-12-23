import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';

/// A Tuesday morning, so clinics are open today and tomorrow.
final noon = DateTime(2026, 11, 3, 9, 5);

Store fresh([DateTime? at]) {
  var t = at ?? noon;
  final s = Store(clock: () => t)..start();
  return s;
}

class Clock {
  Clock([DateTime? t]) : t = t ?? noon;
  DateTime t;
  DateTime call() => t;
}

Future<Booking> bookFirst(
  Store s,
  String provider, {
  PayWith pay = PayWith.upi,
  bool share = false,
  String? plan,
  int from = 1,
}) async {
  final p = s.provider(provider)!, sv = p.services.first;
  for (var i = from; i < 20; i++) {
    final x = s.slots(p, addDays(day(s.now), i), sv.minutes);
    if (x.isNotEmpty) {
      return (await s.book(
        p: p,
        services: [sv],
        start: x.first,
        forMember: s.memberId,
        pay: pay,
        planItem: plan,
        share: share,
      ))!;
    }
  }
  throw StateError('no slot');
}
