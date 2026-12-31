import 'package:nff_farmer_app/core/core.dart';

/// The leaf shaped box of the design, for agreeing and for jobs.
class LeafCheck extends StatelessWidget {
  const LeafCheck({required this.checked, super.key, this.error = false});

  final bool checked;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final ToneColors good = context.tone(AppTone.success);
    return AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.fast),
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: checked ? good.solid : context.scheme.surface,
        border: Border.all(color: error ? context.scheme.error : good.solid, width: error ? 3 : 2),
        borderRadius: context.shape.small,
      ),
      child: checked ? Icon(AppIcons.check, size: 26, color: good.onSolid) : null,
    );
  }
}

/// A sentence to agree with.
class AgreeBox extends StatelessWidget {
  const AgreeBox({
    required this.value,
    required this.label,
    required this.onChanged,
    super.key,
    this.errorText,
  });

  final bool value;
  final String label;
  final String? errorText;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Semantics(
        checked: value,
        child: InkWell(
          borderRadius: context.shape.small,
          onTap: () => onChanged(!value),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Row(
              children: <Widget>[
                LeafCheck(checked: value, error: errorText != null),
                const Gap(14),
                Expanded(
                  child: Text(
                    label,
                    style: context.text.bodyMedium!.copyWith(color: context.scheme.onSurface),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      if (errorText != null)
        Semantics(
          liveRegion: true,
          child: Text(
            errorText!,
            style: context.text.titleSmall!.copyWith(color: context.scheme.error),
          ),
        ),
    ],
  );
}
