import 'package:nff_farmer_app/core/core.dart';

/// One answer of a question, as a big outlined button that fills when chosen.
class OptionButton extends StatelessWidget {
  const OptionButton({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
    this.centered = true,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool centered;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Material(
      color: selected ? context.scheme.primary : context.scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: context.shape.control,
        side: BorderSide(color: context.scheme.primary, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 54),
          child: Align(
            heightFactor: 1,
            alignment: centered ? Alignment.center : Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: centered ? 8 : 20, vertical: 8),
              child: Text(
                label,
                textAlign: centered ? TextAlign.center : TextAlign.start,
                style: context.text.titleMedium!.copyWith(
                  color: selected ? context.scheme.onPrimary : context.colors.heading,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A tile with a picture and a word.
class PictureTile extends StatelessWidget {
  const PictureTile({
    required this.picture,
    required this.label,
    required this.onTap,
    super.key,
    this.selected = false,
    this.showCheck = false,
    this.height = 124,
    this.small = false,
  });

  final Widget picture;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  /// Adds a check mark, where more than one tile can be chosen.
  final bool showCheck;
  final double height;
  final bool small;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: selected ? context.scheme.primaryContainer : context.colors.surfaceMuted,
      shape: RoundedRectangleBorder(
        borderRadius: context.shape.card,
        side: selected ? BorderSide(color: context.scheme.primary, width: 3) : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: <Widget>[
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: height),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xxs),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      picture,
                      const Gap(6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          style: (small ? context.text.labelSmall! : context.text.titleSmall!)
                              .copyWith(
                                fontWeight: AppFontWeight.semibold,
                                color: selected
                                    ? context.scheme.onPrimaryContainer
                                    : context.scheme.onSurface,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (showCheck && selected)
              Positioned(
                right: 8,
                top: 8,
                child: CircleAvatar(
                  radius: 12,
                  backgroundColor: context.scheme.primary,
                  child: Icon(AppIcons.check, size: 18, color: context.scheme.onPrimary),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
