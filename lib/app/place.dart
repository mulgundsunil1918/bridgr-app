import 'package:flutter/material.dart';

import '../design/kit.dart';
import '../domain/places.dart';

/// State, then city. Either can be chosen first, and a town that is not in
/// the list can be typed.
class PlaceFields extends StatelessWidget {
  const PlaceFields({
    super.key,
    required this.state,
    required this.city,
    required this.onPick,
  });
  final String state, city;
  final void Function(String state, String city) onPick;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Labelled(
        'State',
        _Field(state, 'Choose your state', () async {
          final x = await pickState(context, on: state);
          if (x == null || !context.mounted) return;
          final keep = places[x]!.contains(city) || x == state;
          onPick(x, keep ? city : '');
          if (keep && city != '') return;
          final p = await pickCity(context, state: x);
          if (p != null) onPick(p.state, p.city);
        }),
      ),
      Labelled(
        'City or town',
        _Field(city, 'Choose or type your city', () async {
          final p = await pickCity(context, state: state, on: city);
          if (p != null) onPick(p.state, p.city);
        }),
      ),
    ],
  );
}

class _Field extends StatelessWidget {
  const _Field(this.value, this.hint, this.onTap);
  final String value, hint;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: c.line, width: 1.4),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Icon(Ph.mapPin, size: 20, color: c.soft),
                gap(10),
                Expanded(
                  child: Text(
                    value == '' ? hint : value,
                    style: T.body.copyWith(
                      color: value == '' ? c.faint : c.ink,
                    ),
                  ),
                ),
                Icon(Ph.caretDown, size: 18, color: c.soft),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Keeps the sheet one height, so the search box stays put while the list
/// under it gets shorter.
Widget _steady(BuildContext context, List<Widget> children) => ConstrainedBox(
  constraints: BoxConstraints(
    minHeight: MediaQuery.sizeOf(context).height * .6,
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: children,
  ),
);

Future<String?> pickState(BuildContext context, {String on = ''}) {
  final q = TextEditingController();
  return sheet<String>(
    context,
    title: 'Which state?',
    body: (ctx, set) {
      final t = q.text.trim().toLowerCase();
      final list = states.where((x) => x.toLowerCase().contains(t)).toList();
      return _steady(ctx, [
        Input(
          q,
          label: 'Search states',
          hint: 'Search',
          onChanged: (_) => set(() {}),
        ),
        gap(8),
        for (final x in list)
          Item(
            title: x,
            trail: x == on ? Icon(Ph.check, color: ctx.c.action) : null,
            onTap: () => Navigator.pop(ctx, x),
          ),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Text(
              'No state has that name. Check the spelling.',
              style: T.body.copyWith(color: ctx.c.soft),
            ),
          ),
      ]);
    },
  );
}

Future<Place?> pickCity(
  BuildContext context, {
  String state = '',
  String on = '',
}) async {
  final q = TextEditingController();
  final p = await sheet<Place>(
    context,
    title: 'Which city or town?',
    body: (ctx, set) {
      final typed = tidyPlace(q.text, state), any = state == '';
      final list = any && typed == ''
          ? const <Place>[]
          : findPlaces(q.text, state: state).take(60).toList();
      return _steady(ctx, [
        Input(
          q,
          label: 'Search cities and towns',
          hint: 'Search, or type any town or village',
          focus: any,
          max: 40,
          onChanged: (_) => set(() {}),
        ),
        gap(8),
        for (final x in list)
          Item(
            title: x.city,
            sub: any ? x.state : null,
            trail: x.city == on ? Icon(Ph.check, color: ctx.c.action) : null,
            onTap: () => Navigator.pop(ctx, x),
          ),
        if (typed.length > 1 && !list.any((x) => x.city == typed))
          Item(
            title: 'Use “$typed”',
            sub: any ? 'You choose the state next' : 'In $state',
            trail: Icon(Ph.plus, color: ctx.c.action),
            onTap: () => Navigator.pop(ctx, (city: typed, state: state)),
          ),
      ]);
    },
  );
  if (p == null || p.state != '' || !context.mounted) return p;
  final st = await pickState(context);
  return st == null ? null : (city: tidyPlace(p.city, st), state: st);
}
