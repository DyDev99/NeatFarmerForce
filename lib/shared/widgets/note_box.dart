import 'package:nff_farmer_app/core/core.dart';

/// A straw colored box for something worth knowing. [quiet] uses the card
/// color for plain help.
class NoteBox extends StatelessWidget {
  const NoteBox({super.key, this.title, this.text, this.quiet = false, this.trailing})
    : assert(title != null || text != null, 'Give a title, a text, or both');

  final String? title;
  final String? text;
  final bool quiet;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final ToneColors straw = context.tone(AppTone.warning);
    final Color ink = quiet ? context.scheme.onSurface : straw.onSoft;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: quiet ? context.colors.surfaceMuted : straw.soft,
        borderRadius: context.shape.control,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (title != null)
                  Text(title!, style: context.text.titleMedium!.copyWith(color: ink)),
                if (text != null) Text(text!, style: context.text.bodyMedium!.copyWith(color: ink)),
              ],
            ),
          ),
          if (trailing != null) ...<Widget>[const Gap.sm(), trailing!],
        ],
      ),
    );
  }
}
