import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/dependency_injection/feature_module.dart';
import 'package:nff_farmer_app/core/dependency_injection/injector.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// Opens the page that listens. It only plays one invented sentence so far, so
/// it stays closed when the diary is real.
void openSpeaking(BuildContext context) {
  if (locator<DataMode>() == DataMode.mock) {
    context.open(AppRoute.speak);
  } else {
    AppToast.show(context, context.tr('Speaking comes in the next step'));
  }
}
