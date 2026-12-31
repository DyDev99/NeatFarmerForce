import 'package:nff_farmer_app/core/core.dart';

/// A short question with an underlined answer to tap.
class LinkLine extends StatelessWidget {
  const LinkLine({required this.question, required this.link, required this.onTap, super.key});

  final String question;
  final String link;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: <Widget>[
      Text(question, style: context.text.bodyLarge),
      TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          foregroundColor: context.colors.heading,
          textStyle: context.text.titleMedium!.copyWith(decoration: TextDecoration.underline),
        ),
        child: Text(link),
      ),
    ],
  );
}
