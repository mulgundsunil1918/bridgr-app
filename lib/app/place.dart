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
          borderRadius: BorderRadius.circular(R.md),
          side: BorderSide(color: c.line, width: 1.4),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Ph.mapPin, size: 20, color: c.soft),
                gap(8),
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
            padding: const EdgeInsets.symmetric(vertical: 16),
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
        if (!any && typed == '') ...[
          Text(
            'Live in a small place? Pick the nearest big city.',
            style: T.small.copyWith(color: ctx.c.soft),
          ),
          gap(8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final x in bigCities(state))
                Pick(
                  'Near $x',
                  on == 'Near $x',
                  () => Navigator.pop(ctx, (city: 'Near $x', state: state)),
                ),
            ],
          ),
          gap(12),
        ],
        for (final x in list)
          Item(
            title: x.city,
            sub: switch (nearestCity(x.city, x.state)) {
              final n? => 'Near ${n.city}${any ? ', ${x.state}' : ''}',
              _ => any ? x.state : null,
            },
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
        if (list.length == 60)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'There are more. Type a few letters to find yours.',
              style: T.small.copyWith(color: ctx.c.soft),
            ),
          ),
      ]);
    },
  );
  if (p == null || !context.mounted) return p;
  var at = p;
  if (p.state == '') {
    final st = await pickState(context);
    if (st == null || !context.mounted) return null;
    at = (city: tidyPlace(p.city, st), state: st);
  }
  if (places[at.state]!.contains(at.city) ||
      nearestCity(at.city, at.state) != null) {
    return at;
  }
  final near = await _pickNear(context, at);
  return (
    city: near == null ? at.city : '${at.city}, near $near',
    state: at.state,
  );
}

/// Asked only for a place that is not listed.
Future<String?> _pickNear(BuildContext context, Place at) => sheet<String>(
  context,
  title: 'Which big city is ${at.city} near?',
  body: (ctx, _) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'Then we can also show you who works there.',
        style: T.body.copyWith(color: ctx.c.soft),
      ),
      gap(8),
      for (final x in bigCities(at.state))
        Item(title: 'Near $x', onTap: () => Navigator.pop(ctx, x)),
      Item(title: 'None of these', onTap: () => Navigator.pop(ctx)),
    ],
  ),
);
