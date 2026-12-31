import 'package:nff_farmer_app/core/core.dart';

/// The standard icon of each tone, so color is never the only signal.
extension ToneIcon on AppTone {
  IconData get icon => switch (this) {
    AppTone.success => AppIcons.success,
    AppTone.warning => AppIcons.warning,
    AppTone.danger => AppIcons.danger,
    AppTone.info || AppTone.brand || AppTone.neutral => AppIcons.info,
  };
}
