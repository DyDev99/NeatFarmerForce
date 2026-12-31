import 'package:nff_farmer_app/core/core.dart';

extension LookWords on AppLook {
  String get label => switch (this) {
    AppLook.light => 'Light',
    AppLook.dark => 'Dark',
    AppLook.strongSun => 'Strong sun',
  };

  String get about => switch (this) {
    AppLook.light => 'For every day.',
    AppLook.dark => 'Easy on the eyes at night, and saves battery on some phones.',
    AppLook.strongSun => 'Black on white, with thick lines, for work at noon.',
  };
}
