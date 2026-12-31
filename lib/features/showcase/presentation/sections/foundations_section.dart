import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/showcase/presentation/widgets/demo_block.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class FoundationsSection extends StatelessWidget {
  const FoundationsSection({super.key});

  @override
  Widget build(BuildContext context) => const DemoList(
    children: <Widget>[
      DemoBlock(
        title: 'Tones',
        note: 'Components take a meaning, not a color. Each tone has a strong and a soft pair.',
        child: _Tones(),
      ),
      DemoBlock(title: 'Type scale', child: _TypeScale()),
      DemoBlock(title: 'Spacing', note: 'Seven steps on a 4-point grid.', child: _SpacingScale()),
      DemoBlock(
        title: 'Corners and height',
        note: 'The brand decides the corners. Most surfaces are flat.',
        child: _Surfaces(),
      ),
      DemoBlock(title: 'Icons', note: 'Outlined at rest, filled when selected.', child: _Icons()),
    ],
  );
}

class _Tones extends StatelessWidget {
  const _Tones();

  @override
  Widget build(BuildContext context) => ResponsiveGrid(
    minItemWidth: 150,
    maxColumns: 3,
    children: <Widget>[
      for (final AppTone tone in AppTone.values)
        ClipRRect(
          borderRadius: context.shape.card,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _swatch(context, context.tone(tone).solid, context.tone(tone).onSolid, tone.name),
              _swatch(context, context.tone(tone).soft, context.tone(tone).onSoft, 'soft'),
            ],
          ),
        ),
    ],
  );

  Widget _swatch(BuildContext context, Color fill, Color ink, String label) => Container(
    color: fill,
    padding: const EdgeInsets.all(AppSpacing.sm),
    child: Text(
      '${label[0].toUpperCase()}${label.substring(1)}',
      style: context.text.titleSmall!.copyWith(color: ink),
    ),
  );
}

class _TypeScale extends StatelessWidget {
  const _TypeScale();

  @override
  Widget build(BuildContext context) {
    final TextTheme t = context.text;
    final List<(String, String, TextStyle)> styles = <(String, String, TextStyle)>[
      ('1,284', 'displaySmall 34', t.displaySmall!),
      ('Page title', 'headlineMedium 26', t.headlineMedium!),
      ('Section title', 'titleLarge 20', t.titleLarge!),
      ('Card title', 'titleMedium 17', t.titleMedium!),
      ('Reading text', 'bodyLarge 16', t.bodyLarge!),
      ('Secondary text', 'bodyMedium 15', t.bodyMedium!),
      ('Caption', 'bodySmall 13', t.bodySmall!),
      ('អក្សរខ្មែរ', 'Khmer, same font', t.titleLarge!),
    ];
    return AppCard(
      child: AppListGroup(
        children: <Widget>[
          for (final (String sample, String name, TextStyle style) in styles)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                children: <Widget>[
                  Expanded(child: Text(sample, style: style)),
                  Text(name, style: t.bodySmall),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SpacingScale extends StatelessWidget {
  const _SpacingScale();

  static const List<(String, double)> _steps = <(String, double)>[
    ('xxs', AppSpacing.xxs),
    ('xs', AppSpacing.xs),
    ('sm', AppSpacing.sm),
    ('md', AppSpacing.md),
    ('lg', AppSpacing.lg),
    ('xl', AppSpacing.xl),
    ('xxl', AppSpacing.xxl),
  ];

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      children: <Widget>[
        for (final (String name, double size) in _steps)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: <Widget>[
                SizedBox(width: 48, child: Text(name, style: context.text.labelMedium)),
                SizedBox(
                  width: 32,
                  child: Text(AppFormat.number(size), style: context.text.bodySmall),
                ),
                Container(width: size * 3, height: 12, color: context.scheme.primary),
              ],
            ),
          ),
      ],
    ),
  );
}

class _Surfaces extends StatelessWidget {
  const _Surfaces();

  @override
  Widget build(BuildContext context) {
    Widget box(String label, BorderRadius radius, [List<BoxShadow>? shadow]) => Container(
      height: 76,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.scheme.surface,
        borderRadius: radius,
        border: Border.all(color: context.colors.border),
        boxShadow: shadow,
      ),
      child: Text(label, style: context.text.labelMedium),
    );
    return ResponsiveGrid(
      minItemWidth: 100,
      maxColumns: 5,
      gap: AppSpacing.md,
      children: <Widget>[
        box('Control', context.shape.control),
        box('Small', context.shape.small),
        box('Card', context.shape.card),
        box('Raised', context.shape.card, AppElevation.raised(context)),
        box('Floating', context.shape.card, AppElevation.floating(context)),
      ],
    );
  }
}

class _Icons extends StatelessWidget {
  const _Icons();

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: <Widget>[
      IconTile(icon: AppIcons.dashboard),
      IconTile(icon: AppIcons.approvals),
      IconTile(icon: AppIcons.field),
      IconTile(icon: AppIcons.truck),
      IconTile(icon: AppIcons.money),
      IconTile(icon: AppIcons.calendar),
      IconTile(icon: AppIcons.people),
      IconTile(icon: AppIcons.success, tone: AppTone.success),
      IconTile(icon: AppIcons.warning, tone: AppTone.warning),
      IconTile(icon: AppIcons.danger, tone: AppTone.danger),
      IconTile(icon: AppIcons.info, tone: AppTone.info),
    ],
  );
}
