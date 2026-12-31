import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';

/// How a farm reads and looks on a page.
extension FarmWords on Farm {
  /// `Rice, day 36` or `40 plants`.
  String line(BuildContext context) {
    if (plants != null) {
      return context.tr('{n} plants', <String, Object>{'n': plants!});
    }
    final int? day = dayOf(AppClock.now());
    final String cropName = context.tr(crop.label);
    return day == null
        ? cropName
        : context.tr('{crop}, day {n}', <String, Object>{'crop': cropName, 'n': day});
  }

  String size(BuildContext context) =>
      context.tr('{n} hectares', <String, Object>{'n': AppFormat.hectares(hectares)});

  String statusText(BuildContext context) => status == FarmStatus.readySoon
      ? context.tr('{n} bunches ready soon', <String, Object>{'n': 2})
      : context.tr(status.label);

  AppTone get tone => status.isGood ? AppTone.success : AppTone.warning;

  /// Names of the sample farms are translated. Names a farmer wrote are not.
  String title(BuildContext context) => context.tr(name);
}
