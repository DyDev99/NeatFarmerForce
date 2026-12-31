import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/loading/app_spinner.dart';

/// A centered spinner with one line that says what is happening.
class AppLoadingState extends StatelessWidget {
  const AppLoadingState({super.key, this.message = 'Loading'});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppSpinner(size: 36, color: context.scheme.primary),
          const Gap.md(),
          Text(message, style: context.text.bodyMedium, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}
