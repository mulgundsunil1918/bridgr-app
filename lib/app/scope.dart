import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart' show ReadContext, WatchContext;

import '../domain/models.dart';
import '../domain/store.dart';

export 'l10n.dart' show tr;

extension StoreX on BuildContext {
  /// Rebuilds when anything changes.
  Store get store => watch<Store>();

  /// For callbacks.
  Store get act => read<Store>();
}

final _rupee = NumberFormat.decimalPattern('en_IN');
String money(int v) => '₹${_rupee.format(v)}';

abstract final class When {
  static String time(DateTime d) =>
      DateFormat('h:mm a').format(d).toLowerCase();
  static String minutes(int m) => time(DateTime(2020, 1, 1, m ~/ 60, m % 60));
  static String date(DateTime d) => DateFormat('d MMM').format(d);
  static String full(DateTime d) => DateFormat('d MMM yyyy').format(d);
  static String weekday(DateTime d) => DateFormat('EEE').format(d);

  /// Today, Tomorrow, Sat 27 Dec, 3 Jan 2028
  static String near(DateTime d, DateTime now) {
    final n = daysBetween(now, d);
    if (n == 0) return 'Today';
    if (n == 1) return 'Tomorrow';
    if (n == -1) return 'Yesterday';
    if (d.year != now.year && n.abs() > 90) return full(d);
    return DateFormat('EEE d MMM').format(d);
  }

  /// The same words inside a sentence: "next today", not "next Today".
  static String nearIn(DateTime d, DateTime now) =>
      daysBetween(now, d).abs() < 2 ? near(d, now).toLowerCase() : near(d, now);
  static String bothIn(DateTime d, DateTime now) =>
      '${nearIn(d, now)}, ${time(d)}';

  static String both(DateTime d, DateTime now) => '${near(d, now)}, ${time(d)}';

  static String ago(DateTime d, DateTime now) {
    final m = now.difference(d).inMinutes;
    if (m < 1) return 'just now';
    if (m < 60) return '$m min ago';
    if (m < 24 * 60) {
      final h = m ~/ 60, r = m % 60;
      return r == 0 || h > 5 ? '$h h ago' : '$h h $r min ago';
    }
    return near(d, now);
  }
}

String count(int n, String one, [String? many]) =>
    '$n ${n == 1 ? one : (many ?? '${one}s')}';

/// Sample families have words where the number would be.
String phoneText(String x) =>
    RegExp(r'^\d{10}$').hasMatch(x.replaceAll(' ', '')) ? '+91 $x' : x;
