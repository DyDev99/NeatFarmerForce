import 'package:nff_farmer_app/core/core.dart';

/// A label above a control, with an optional mark for fields that may stay
/// empty. Required fields are the norm and carry no mark.
class FieldLabel extends StatelessWidget {
  const FieldLabel({required this.label, required this.child, super.key, this.optional = false});

  final String label;
  final bool optional;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      ExcludeSemantics(
        child: Text.rich(
          TextSpan(
            text: label,
            children: <InlineSpan>[
              if (optional) TextSpan(text: '  Optional', style: context.text.bodySmall),
            ],
          ),
          style: context.text.titleLarge,
        ),
      ),
      const Gap.xs(),
      Semantics(label: optional ? '$label, optional' : label, child: child),
    ],
  );
}
