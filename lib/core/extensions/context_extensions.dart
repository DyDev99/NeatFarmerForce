import 'package:nff_farmer_app/core/design_system/design_system.dart';
import 'package:nff_farmer_app/core/flutter_ui.dart';

/// Short, typed access to the design system from any [BuildContext].
extension AppContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get scheme => theme.colorScheme;
  TextTheme get text => theme.textTheme;

  AppColors get colors => theme.extension<AppColors>()!;
  AppShape get shape => theme.extension<AppShape>()!;

  ToneColors tone(AppTone tone) => colors.tone(tone);

  /// Width class of the whole window. Inside a component prefer
  /// `ResponsiveBuilder`, which measures the space it really has.
  AppWidth get windowWidth => AppBreakpoints.of(MediaQuery.sizeOf(this).width);
}
