import 'models.dart';
import 'store.dart';
import 'team.dart';

/// What the Bridgr team can do. Every change here writes a line in the log, so
/// it is always clear who did what. The server checks the same limits again.
extension Desk on Store {
  Staff get self =>
      staff.where((x) => x.id == staffId).firstOrNull ??
      Staff(id: staffId, name: 'You', role: TeamRole.viewer);
  bool can(Area a) => self.can(a);
  bool sees(Area a) => self.sees(a);
  Staff? colleague(String id) => staff.where((x) => x.id == id).firstOrNull;
  Squad? squad(String id) => squads.where((x) => x.id == id).firstOrNull;
  Contact? contact(String id) => contacts.where((x) => x.id == id).firstOrNull;
  Report? report(String id) => reports.where((x) => x.id == id).firstOrNull;
  Lead? lead(String id) => leads.where((x) => x.id == id).firstOrNull;
  Bill? bill(String id) => bills.where((x) => x.id == id).firstOrNull;
  Ticket? ticket(String id) => tickets.where((x) => x.id == id).firstOrNull;
  Notice? get noticeNow {
    final side = role == Role.provider ? 'providers' : 'families';
    final at = role == Role.provider ? me.state : family.state;
    return notices
        .where(
          (n) =>
              (n.to == 'all' || n.to == side) &&
              (n.state == '' || n.state == at) &&
              !n.at.isAfter(now) &&
              !n.until.isBefore(day(now)) &&
              !closed.contains(n.id),
        )
        .firstOrNull;
  }

  /// A family's name for the team, or for anyone it was shared with.
  String familyName(String id) =>
      contact(id)?.name ?? familyBy(id)?.name ?? 'A family';

  void _note(Area a, String what, [String route = '']) => log.insert(
    0,
    LogLine(newId('l'), staffId, self.name, a, what, now, route),
  );

  void logged(Area a, String what, String route) =>
      change(() => _note(a, what, route));

  // ── Who is on what ───────────────────────────────────────────────────────
  static String caseId(Area a, String ref) => '${a.name}_$ref';
  Case? caseOf(Area a, String ref) =>
      cases.where((x) => x.id == caseId(a, ref)).firstOrNull;

  /// Changes the case about one thing, making it first if there is none.
  void work(
    Area a,
    String ref, {
    required String title,
    required String route,
    required void Function(Case) edit,
  }) => change(() {
    var c = caseOf(a, ref);
    final was = c?.who ?? '';
    if (c == null) {
      c = Case(
        id: caseId(a, ref),
        area: a,
        title: title,
        route: route,
        at: now,
        squad: squads.where((x) => x.area == a).firstOrNull?.id ?? '',
      );
      cases.add(c);
    }
    edit(c);
    if (c.who != was && c.who != '' && c.who != staffId) {
      tell('s:${c.who}', 'Given to you', c.title, c.route);
    }
  });

  void addTask(
    Area a,
    String title, {
    String who = '',
    String squad = '',
    DateTime? due,
    bool urgent = false,
  }) => change(() {
    final id = 'task_${newId('k')}';
    cases.add(
      Case(
        id: id,
        area: a,
        title: title.trim(),
        route: '/o/task/$id',
        at: now,
        who: who,
        squad: squad,
        due: due,
        urgent: urgent,
      ),
    );
    if (who != '' && who != staffId) {
      tell('s:$who', 'Given to you', title.trim(), '/o/task/$id');
    }
  });

  void _close(Area a, String ref) {
    final c = caseOf(a, ref);
    if (c != null) c.state = CaseState.done;
  }

  // ── Bringing providers in ────────────────────────────────────────────────
  void saveLead(Lead x, {bool isNew = false}) => change(() {
    if (isNew) {
      leads.add(x);
      _note(Area.onboard, 'Added ${x.name} to contact', '/o/lead/${x.id}');
    }
  });

  void moveLead(Lead x, LeadStage to) => change(() {
    x.stage = to;
    _note(Area.onboard, '${x.name}: ${to.label}', '/o/lead/${x.id}');
  });

  void check(Provider p, Verification to, [String note = '']) {
    verify(p, to, note);
    change(() {
      if (to == Verification.live) _close(Area.onboard, p.id);
      _note(Area.onboard, switch (to) {
        Verification.live => 'Approved ${p.name}',
        Verification.changes => 'Asked ${p.name} for changes',
        _ => 'Paused ${p.name}',
      }, '/o/provider/${p.id}');
    });
  }

  /// The team has seen this year's police check.
  void recheck(Provider p) => change(() {
    p.checkedOn = day(now);
    _note(Area.onboard, 'Checked ${p.name} again', '/o/provider/${p.id}');
    tell(
      'p:${p.id}',
      'Your papers are checked',
      'Thank you. The next check is in a year.',
      '/p/practice',
    );
  });

  // ── Appointments ─────────────────────────────────────────────────────────
  void _both(Booking b, String title, String text) {
    tell('f:${b.familyId}', title, text, '/f/booking/${b.id}');
    tell('p:${b.providerId}', title, text, '/p/booking/${b.id}');
  }

  void deskConfirm(Booking b) {
    if (b.status != BookingStatus.requested) return;
    change(() {
      b.status = BookingStatus.confirmed;
      _both(b, 'Booking confirmed', 'Bridgr confirmed ${b.what}.');
      _note(Area.bookings, 'Confirmed ${b.what}', '/o/booking/${b.id}');
    });
  }

  Future<bool> deskMove(Booking b, DateTime to) async {
    if (!await move(b, to, byFamily: false)) return false;
    change(() {
      tell(
        'p:${b.providerId}',
        'A booking has a new time',
        'Bridgr moved ${b.what} for you.',
        '/p/booking/${b.id}',
      );
      _note(Area.bookings, 'Moved ${b.what}', '/o/booking/${b.id}');
    });
    return true;
  }

  void deskCancel(Booking b, String why, {String? instead}) {
    if (b.status != BookingStatus.requested &&
        b.status != BookingStatus.confirmed) {
      return;
    }
    change(() {
      b
        ..status = BookingStatus.cancelled
        ..owed = b.pay == PayWith.atVisit && (b.paid || b.told)
        ..refunded = b.pay != PayWith.atVisit && b.paid;
      _both(
        b,
        'Booking cancelled',
        'Bridgr cancelled ${b.what}. $why'
            '${b.owed || b.refunded ? ' The payment goes back in full.' : ''}',
      );
      if (instead != null) {
        tell(
          'f:${b.familyId}',
          'Another choice for you',
          '${provider(instead)?.name} can see you instead.',
          '/f/provider/$instead',
        );
      }
      _close(Area.bookings, b.id);
      _note(Area.bookings, 'Cancelled ${b.what}: $why', '/o/booking/${b.id}');
    });
  }

  void deskMissed(Booking b) {
    if (b.status != BookingStatus.confirmed || b.start.isAfter(now)) return;
    change(() {
      b.status = BookingStatus.missed;
      _both(b, 'Marked as missed', '${b.what} did not take place.');
      _note(Area.bookings, 'Marked ${b.what} as missed', '/o/booking/${b.id}');
    });
  }

  // ── Money ────────────────────────────────────────────────────────────────
  /// Money that has to go back to a family, longest wait first.
  List<Booking> get refundsDue =>
      bookings.where((b) => b.owed).toList()
        ..sort((a, b) => a.start.compareTo(b.start));

  bool canRefund(Booking b) => b.paid && !b.refunded && !b.owed;

  /// Decides that [amount] goes back. The provider took the money, so the
  /// provider sends it.
  void approveRefund(Booking b, int amount, String why) {
    if (!canRefund(b) || amount < 1 || amount > b.total) return;
    change(() {
      b.back = amount == b.total ? null : amount;
      if (b.pay == PayWith.atVisit) {
        b.owed = true;
      } else {
        b.refunded = true;
      }
      tell(
        'p:${b.providerId}',
        'Please send ₹$amount back',
        'For ${b.what}. $why',
        '/p/booking/${b.id}',
      );
      tell(
        'f:${b.familyId}',
        'Your refund is agreed',
        '₹$amount for ${b.what}. ${provider(b.providerId)?.name} sends it to you.',
        '/f/booking/${b.id}',
      );
      _note(
        Area.money,
        'Agreed a refund of ₹$amount for ${b.what}',
        '/o/booking/${b.id}',
      );
    });
  }

  void remindRefund(Booking b) => change(() {
    tell(
      'p:${b.providerId}',
      'A refund is still waiting',
      'Please send ₹${b.refund} back for ${b.what}, then mark it as sent.',
      '/p/booking/${b.id}',
    );
    _note(Area.money, 'Reminded about a refund', '/o/booking/${b.id}');
  });

  /// The team has seen proof that the money arrived.
  void settleRefund(Booking b, String proof) {
    if (!b.owed) return;
    change(() {
      b
        ..owed = false
        ..refunded = true;
      tell(
        'f:${b.familyId}',
        'Your refund is settled',
        '₹${b.refund} for ${b.what}. Write to us if it has not reached you.',
        '/f/booking/${b.id}',
      );
      _close(Area.money, b.id);
      _note(Area.money, 'Refund settled. $proof', '/o/booking/${b.id}');
    });
  }

  /// Taken back before anything was sent.
  void dropRefund(Booking b, String why) {
    if (!b.owed) return;
    change(() {
      b
        ..owed = false
        ..back = null;
      _both(b, 'Refund withdrawn', why);
      _note(Area.money, 'Withdrew a refund: $why', '/o/booking/${b.id}');
    });
  }

  static String billId(String p, DateTime month) =>
      '${p}_${dayKey(month).substring(0, 7)}';

  /// What a month comes to for one provider, or null when nothing was sold.
  Bill? workOut(Provider p, DateTime month) {
    final a = DateTime(month.year, month.month),
        z = DateTime(month.year, month.month + 1);
    bool within(DateTime d) => !d.isBefore(a) && d.isBefore(z);
    final v = earned(p.id).where((b) => within(b.start)).toList();
    final o = sold(p.id).where((x) => within(x.createdAt)).toList();
    if (v.isEmpty && o.isEmpty) return null;
    int sum(Iterable<int> x) => x.fold(0, (a, b) => a + b);
    return Bill(
      id: billId(p.id, a),
      providerId: p.id,
      month: a,
      sales: sum(v.map((b) => b.kept)) + sum(o.map((x) => x.total)),
      fee: sum(v.map((b) => b.commission)) + sum(o.map((x) => x.commission)),
      held:
          sum(v.where((b) => b.pay != PayWith.atVisit).map((b) => b.kept)) +
          sum(o.where((x) => x.pay != PayWith.atVisit).map((x) => x.total)),
      due: DateTime(z.year, z.month, 10),
    );
  }

  /// Bills for a finished month that do not exist yet.
  List<Bill> billsToMake(DateTime month) {
    final out = <Bill>[];
    for (final p in providers) {
      if (bill(Desk.billId(p.id, month)) != null) continue;
      final b = workOut(p, month);
      if (b != null && b.owes != 0) out.add(b);
    }
    return out;
  }

  void makeBills(DateTime month) {
    final made = billsToMake(month);
    if (made.isEmpty) return;
    change(() {
      for (final b in made) {
        bills.add(b);
        tell(
          'p:${b.providerId}',
          b.owes > 0 ? 'Your Bridgr bill is ready' : 'Bridgr owes you money',
          b.owes > 0
              ? '₹${b.owes} for the month, by the 10th.'
              : '₹${-b.owes} for the month. We will send it by the 10th.',
          '/p/bill/${b.id}',
        );
      }
      _note(Area.money, 'Made ${made.length} bills', '/o/money');
    });
  }

  void setBill(Bill b, BillState to, [String ref = '']) => change(() {
    b
      ..state = to
      ..ref = ref.isEmpty ? b.ref : ref
      ..paidOn = to == BillState.paid ? now : b.paidOn;
    tell(
      'p:${b.providerId}',
      switch (to) {
        BillState.paid => 'Your bill is settled',
        BillState.waived => 'Your bill was waived',
        _ => 'We could not find your payment',
      },
      to == BillState.due
          ? 'Please check the reference and tell us again.'
          : 'Thank you. There is nothing more to pay.',
      '/p/bill/${b.id}',
    );
    _note(
      Area.money,
      '${provider(b.providerId)?.name}: bill ${to.label.toLowerCase()}',
      '/o/bill/${b.id}',
    );
  });

  void remindBill(Bill b) => change(() {
    tell(
      'p:${b.providerId}',
      'A bill is waiting',
      '₹${b.owes} was due by the 10th.',
      '/p/bill/${b.id}',
    );
    _note(Area.money, 'Reminded about a bill', '/o/bill/${b.id}');
  });

  /// The provider says the fee was paid, with a reference to look for.
  void sayBillPaid(Bill b, String ref) => change(() {
    b
      ..state = BillState.said
      ..ref = ref.trim();
    tell('ops', 'A bill was paid', '${me.name}, ${b.ref}', '/o/bill/${b.id}');
  });

  void setRate(String kind, int to) => change(() {
    final was = rates[kind]!;
    rates[kind] = to;
    _note(Area.money, 'Changed a rate from $was% to $to%', '/o/rates');
  });

  // ── Things that went wrong ───────────────────────────────────────────────
  void tellUs({
    required String about,
    required String aboutName,
    required String why,
    String text = '',
    Area area = Area.safety,
  }) => change(() {
    final id = newId('g');
    reports.insert(
      0,
      Report(
        id: id,
        area: area,
        from: who,
        fromName: role == Role.provider ? me.name : family.name,
        about: about,
        aboutName: aboutName,
        why: why,
        text: text.trim(),
        at: now,
      ),
    );
    tell(
      'ops',
      area == Area.money ? 'Refund asked for' : 'Something was reported',
      '$aboutName: $why',
      '/o/report/$id',
    );
  });

  void closeReport(Report r, String answer) => change(() {
    r
      ..open = false
      ..answer = answer.trim();
    tell(
      r.from,
      'We looked at what you told us',
      r.answer,
      r.from.startsWith('f') ? '/f/support' : '/p/support',
    );
    _close(r.area, r.id);
    _note(r.area, 'Closed a report about ${r.aboutName}', '/o/report/${r.id}');
  });

  void hideReview(Review r, bool on) => change(() {
    r.hidden = on;
    _note(
      Area.safety,
      on ? 'Hid a review' : 'Showed a review again',
      '/o/safety',
    );
  });

  Stop? stopped(String family) =>
      stops.where((x) => x.id == family).firstOrNull;
  void stopFamily(String id, String why) => change(() {
    stops.add(Stop(id, why, now));
    tell('f:$id', 'Your account is on hold', why, '/f/support');
    _note(Area.safety, 'Put ${familyName(id)} on hold: $why', '/o/family/$id');
  });
  void restartFamily(String id) => change(() {
    stops.removeWhere((x) => x.id == id);
    tell(
      'f:$id',
      'You can book again',
      'Your account is no longer on hold.',
      '/f/care',
    );
    _note(Area.safety, 'Let ${familyName(id)} book again', '/o/family/$id');
  });

  bool blockedBy(String f, String p, {required bool family}) =>
      blocks.contains('${f}_${p}_${family ? 'f' : 'p'}');
  bool quiet(String f, String p) =>
      blockedBy(f, p, family: true) || blockedBy(f, p, family: false);
  void setBlock(String f, String p, bool on, {required bool family}) =>
      change(() {
        final k = '${f}_${p}_${family ? 'f' : 'p'}';
        on ? blocks.add(k) : blocks.remove(k);
      });

  // ── The team itself ──────────────────────────────────────────────────────
  /// Whether this person may change that colleague at all.
  bool mayManage(Staff x) =>
      can(Area.team) &&
      x.id != staffId &&
      (x.role != TeamRole.owner || self.isOwner);

  /// Nobody can hand out more than they have.
  bool mayGive(TeamRole role, Set<Area> areas) =>
      self.isOwner ||
      (can(Area.team) &&
          role != TeamRole.owner &&
          (role != TeamRole.viewer || self.role == TeamRole.manager) &&
          self.areas.containsAll(areas));

  void setRole(Staff x, TeamRole role, Set<Area> areas) {
    if (!mayManage(x) || !mayGive(role, areas)) return;
    change(() {
      x
        ..role = role
        ..areas = {...areas};
      tell('s:${x.id}', 'Your role changed', role.label, '/o/me');
      _note(Area.team, 'Made ${x.name} ${role.label}', '/o/staff/${x.id}');
    });
  }

  void setActive(Staff x, bool on) {
    if (!mayManage(x)) return;
    change(() {
      x.active = on;
      if (!on) {
        for (final c in cases) {
          if (c.who == x.id && c.state != CaseState.done) c.who = '';
        }
      }
      _note(
        Area.team,
        on ? 'Let ${x.name} back in' : 'Closed ${x.name}’s access',
        '/o/staff/${x.id}',
      );
    });
  }

  void setSquads(Staff x, Set<String> to) => change(() => x.squads = {...to});

  void saveSquad(Squad x, {bool isNew = false}) => change(() {
    if (isNew) squads.add(x);
    _note(
      Area.team,
      '${isNew ? 'Made' : 'Changed'} the team ${x.name}',
      '/o/squad/${x.id}',
    );
  });

  void dropSquad(Squad x) => change(() {
    squads.remove(x);
    for (final p in staff) {
      p.squads = {...p.squads}..remove(x.id);
    }
    for (final c in cases) {
      if (c.squad == x.id) c.squad = '';
    }
    _note(Area.team, 'Removed the team ${x.name}');
  });

  // ── Telling everyone ─────────────────────────────────────────────────────
  void post(Notice n) => change(() {
    notices.insert(0, n);
    _note(Area.notices, 'Posted “${n.title}”', '/o/notices');
  });
  void unpost(Notice n) => change(() {
    notices.remove(n);
    _note(Area.notices, 'Took down “${n.title}”', '/o/notices');
  });
  void configure(void Function(AppConfig) f, String what) => change(() {
    f(config);
    _note(Area.notices, what, '/o/app');
  });
}
