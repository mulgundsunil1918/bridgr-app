import 'package:flutter/material.dart';

import '../design/kit.dart';

/// What each colour in the app stands for, by name.
const colourNames = <(ToneName, String, String)>[
  (ToneName.child, 'Child blue', 'Babies, children and teenagers'),
  (ToneName.mother, 'Pregnancy teal', 'Pregnancy, birth and the weeks after'),
  (
    ToneName.cycle,
    'Women’s magenta',
    'Periods, infertility and women’s health',
  ),
  (ToneName.care, 'Navy', 'Buttons, settings and what everyone shares'),
  (ToneName.alert, 'Alert red', 'Something to act on now'),
];

String colourName(ToneName t) => colourNames
    .firstWhere((x) => x.$1 == (t == ToneName.plain ? ToneName.care : t))
    .$2;

/// The colour itself, as a dot.
class ColourDot extends StatelessWidget {
  const ColourDot(this.tone, {super.key, this.size = 22});
  final ToneName tone;
  final double size;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.base.tone(tone).solid,
        shape: BoxShape.circle,
        border: Border.all(color: context.c.surface, width: 1.5),
      ),
    ),
  );
}

/// The key to the colours. The same on the first pages and in Settings.
class ColourGuide extends StatelessWidget {
  const ColourGuide({super.key, this.margin = EdgeInsets.zero});
  final EdgeInsets margin;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Tile(
      margin: margin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Colour guide', style: T.strong.copyWith(color: c.ink)),
          Text(
            'One colour, one meaning, on every page.',
            style: T.small.copyWith(color: c.soft),
          ),
          for (final (tone, name, what) in colourNames)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: MergeSemantics(
                child: Row(
                  children: [
                    ColourDot(tone, size: 28),
                    gap(12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: T.strong.copyWith(
                              color: c.ink,
                              fontSize: 14,
                            ),
                          ),
                          Text(what, style: T.small.copyWith(color: c.soft)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
