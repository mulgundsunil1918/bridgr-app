import '../domain/models.dart';
import '../domain/store.dart';
import 'scope.dart';

/// Everything kept about the open family, in words. Photos are only named.
String dataCopy(Store s) {
  final f = s.family, b = StringBuffer();
  String on(DateTime d) => When.full(d);
  String at(DateTime d) => '${When.full(d)}, ${When.time(d)}';
  String who(String id) => f.member(id)?.name ?? f.name;
  String prov(String id) => s.provider(id)?.name ?? 'A provider';
  void part(String title, Iterable<String> lines) {
    if (lines.isEmpty) return;
    b.writeln('\n$title');
    for (final l in lines) {
      b.writeln('- $l');
    }
  }

  String join(Iterable<String?> x) =>
      x.whereType<String>().where((t) => t.trim().isNotEmpty).join(', ');

  b.writeln('Bridgr: a copy of my data, ${at(s.now)}');
  part('Family', [
    'Name: ${f.name}',
    if (f.phone.isNotEmpty) 'Phone: ${f.phone}',
    'Place: ${join([f.city, f.state])}',
    if (f.address.isNotEmpty) 'Address: ${f.address}',
    'Vaccine schedule: ${f.governmentSchedule ? 'Government (NIS)' : 'IAP'}',
  ]);
  for (final m in f.members) {
    final plan = {for (final i in s.planFor(m)) i.id: i.title};
    part(m.name, [
      m.isChild ? 'Child' : 'Mother',
      if (m.dob != null) 'Born: ${on(m.dob!)}',
      if (m.sex != Sex.unset) m.sex == Sex.girl ? 'Girl' : 'Boy',
      if (m.edd != null) 'Due: ${on(m.edd!)}',
      if (m.birthDate != null) 'Gave birth: ${on(m.birthDate!)}',
      if (m.blood.isNotEmpty) 'Blood group: ${m.blood}',
      if (m.allergies.isNotEmpty) 'Allergies: ${m.allergies}',
      if (m.conditions.isNotEmpty) 'Conditions: ${m.conditions}',
      for (final e in m.done.entries)
        'Done: ${plan[e.key] ?? e.key}, ${on(e.value)}',
      for (final e in m.skipped.entries)
        'Skipped: ${plan[e.key] ?? e.key}, ${on(e.value)}',
    ]);
  }
  part('Carers', [
    for (final c in f.caregivers) join([c.name, c.relation, c.phone]),
  ]);
  final ids = {for (final m in f.members) m.id};
  part('Records', [
    for (final r in s.records.where((r) => ids.contains(r.memberId)))
      '${on(r.date)}, ${who(r.memberId)}, ${join([r.type.label, r.title, r.note, r.from, if (r.image != null) 'with a photo'])}',
  ]);
  part('Measurements and answers', [
    for (final x in s.measures.where((x) => ids.contains(x.memberId)))
      '${on(x.at)}, ${who(x.memberId)}, ${x.kind}: ${x.value}${x.value2 == null ? '' : ' / ${x.value2}'}',
  ]);
  part('Diary', [
    for (final d in s.diary.where((d) => ids.contains(d.memberId)))
      '${at(d.start)}, ${who(d.memberId)}, ${join([d.kind.name, d.detail, if (d.end != null) 'until ${When.time(d.end!)}'])}',
  ]);
  part('Lists, moments and medicines', [
    for (final k in s.keeps.where((k) => k.familyId == f.id))
      '${at(k.at)}, ${who(k.memberId)}, ${join([k.kind.name, k.text, k.who, if (k.done) 'done', if (k.image != null) 'with a photo'])}',
  ]);
  part('Reminders', [
    for (final r in s.reminders.where((r) => r.familyId == f.id))
      '${r.title}, ${who(r.memberId)}${r.on ? '' : ', off'}',
  ]);
  part('Bookings', [
    for (final x in s.bookings.where((x) => x.familyId == f.id))
      '${at(x.start)}, ${who(x.memberId)}, ${join([prov(x.providerId), x.what, '₹${x.total}', x.status.name, x.reason, x.address, x.visitNote])}',
  ]);
  part('Orders', [
    for (final x in s.orders.where((x) => x.familyId == f.id))
      '${on(x.createdAt)}, ${join([prov(x.sellerId), for (final l in x.lines) l.name, '₹${x.total}', x.status.name, x.address])}',
  ]);
  part('Messages', [
    for (final x in s.messages.where((x) => x.familyId == f.id))
      '${at(x.at)}, ${x.fromFamily ? 'to' : 'from'} ${prov(x.providerId)}: ${x.text}',
  ]);
  part('Shared with', [
    for (final g in s.grants.where((g) => g.familyId == f.id))
      '${prov(g.providerId)}, ${who(g.memberId)}, until ${on(g.until)}',
  ]);
  return b.toString();
}
