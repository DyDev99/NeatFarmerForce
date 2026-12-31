import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:nff_farmer_app/features/showcase/presentation/showcase_category.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// Every component in one place, with its sizes and states.
class ShowcasePage extends StatefulWidget {
  const ShowcasePage({super.key, this.initial = ShowcaseCategory.foundations});

  final ShowcaseCategory initial;

  @override
  State<ShowcasePage> createState() => _ShowcasePageState();
}

class _ShowcasePageState extends State<ShowcasePage> {
  late ShowcaseCategory _category = widget.initial;

  void _choose(ShowcaseCategory category) => setState(() => _category = category);

  /// Light, dark, strong sun, and round again.
  void _nextLook() {
    final SettingsCubit cubit = context.read<SettingsCubit>();
    final AppLook next = AppLook.values[(cubit.state.look.index + 1) % AppLook.values.length];
    cubit.update(cubit.state.copyWith(look: next));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppTopBar(
      title: 'UI kit',
      subtitle: _category.label,
      actions: <Widget>[
        AppIconButton(icon: AppIcons.theme, label: 'Next theme', onPressed: _nextLook),
      ],
    ),
    body: ResponsiveBuilder(
      builder: (BuildContext context, AppWidth width) {
        final Widget body = PageBody(
          key: ValueKey<ShowcaseCategory>(_category),
          children: <Widget>[_category.section],
        );
        if (width.isExpanded) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(
                width: 220,
                child: _CategoryMenu(selected: _category, onChosen: _choose),
              ),
              Expanded(child: body),
            ],
          );
        }
        return Column(
          children: <Widget>[
            _CategoryChips(selected: _category, onChosen: _choose),
            Expanded(child: body),
          ],
        );
      },
    ),
  );
}

class _CategoryChips extends StatefulWidget {
  const _CategoryChips({required this.selected, required this.onChosen});

  final ShowcaseCategory selected;
  final ValueChanged<ShowcaseCategory> onChosen;

  @override
  State<_CategoryChips> createState() => _CategoryChipsState();
}

class _CategoryChipsState extends State<_CategoryChips> {
  final Map<ShowcaseCategory, GlobalKey> _keys = <ShowcaseCategory, GlobalKey>{
    for (final ShowcaseCategory c in ShowcaseCategory.values) c: GlobalKey(),
  };

  @override
  void initState() {
    super.initState();
    _showSelected();
  }

  @override
  void didUpdateWidget(_CategoryChips old) {
    super.didUpdateWidget(old);
    _showSelected();
  }

  /// Scrolls the chosen chapter into view.
  void _showSelected() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final BuildContext? chip = _keys[widget.selected]?.currentContext;
    if (chip != null) {
      Scrollable.ensureVisible(
        chip,
        alignment: .5,
        duration: AppMotion.of(context, AppMotion.normal),
      );
    }
  });

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
    child: Row(
      children: <Widget>[
        for (final ShowcaseCategory c in ShowcaseCategory.values)
          Padding(
            key: _keys[c],
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: AppChoiceChip(
              label: c.label,
              icon: c.icon,
              selected: c == widget.selected,
              onSelected: (_) => widget.onChosen(c),
            ),
          ),
      ],
    ),
  );
}

class _CategoryMenu extends StatelessWidget {
  const _CategoryMenu({required this.selected, required this.onChosen});

  final ShowcaseCategory selected;
  final ValueChanged<ShowcaseCategory> onChosen;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, 0, AppSpacing.lg),
    children: <Widget>[
      for (final ShowcaseCategory c in ShowcaseCategory.values)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
          child: Material(
            color: c == selected ? context.scheme.primaryContainer : Colors.transparent,
            borderRadius: context.shape.small,
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              selected: c == selected,
              selectedColor: context.scheme.onPrimaryContainer,
              leading: Icon(c.icon),
              title: Text(c.label),
              titleTextStyle: context.text.titleSmall,
              onTap: () => onChosen(c),
            ),
          ),
        ),
    ],
  );
}
