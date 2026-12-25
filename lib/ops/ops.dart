import '../domain/models.dart';
import '../domain/store.dart';

/// The measures the business must prove, over the last [days], or over the
/// same length of time before that when [skip] is given.
class Pulse {
  Pulse(Store s, [int days = 56, int skip = 0]) {
    final to = skip == 0 ? s.now : addDays(day(s.now), 1 - skip);
    final from = addDays(day(s.now), 1 - skip - days);
    bool within(DateTime d) => !d.isBefore(from) && d.isBefore(to);
    all = s.bookings.where((b) => within(b.start)).toList();
    done = all.where((x) => x.status == BookingStatus.completed).toList();
    final settled = all.where((x) => !x.status.isOpen).length;
    completion = settled == 0 ? 0 : done.length / settled;
    final orders = s.orders
        .where((o) => within(o.createdAt) && o.status != OrderStatus.cancelled)
        .toList();
    final by = <String, int>{};
    for (final x in done) {
      by[x.familyId] = (by[x.familyId] ?? 0) + 1;
    }
    active = {...by.keys, ...orders.map((o) => o.familyId)}.length;
    repeat = by.isEmpty ? 0 : by.values.where((v) => v > 1).length / by.length;
    buyers = active == 0
        ? 0
        : orders.map((o) => o.familyId).toSet().length / active;
    care = done.fold(0, (a, x) => a + x.kept);
    goods = orders.fold(0, (a, o) => a + o.goods);
    share =
        done.fold(0, (a, x) => a + x.commission) +
        orders.fold(0, (a, o) => a + o.commission);
  }
  late final List<Booking> all, done;
  late final double completion, repeat, buyers;
  late final int active, care, goods, share;
}

String pct(double v) => '${(v * 100).round()}%';
