import 'package:nff_farmer_app/core/flutter_ui.dart';

/// The meaning of a color. Components take a tone, never a [Color], so a
/// "warning" looks the same in a badge, a card and a toast.
enum AppTone { neutral, brand, success, warning, danger, info }

/// The four colors that belong to one [AppTone].
@immutable
class ToneColors {
  const ToneColors({
    required this.solid,
    required this.onSolid,
    required this.soft,
    required this.onSoft,
  });

  final Color solid;
  final Color onSolid;
  final Color soft;
  final Color onSoft;

  static ToneColors lerp(ToneColors a, ToneColors b, double t) => ToneColors(
    solid: Color.lerp(a.solid, b.solid, t)!,
    onSolid: Color.lerp(a.onSolid, b.onSolid, t)!,
    soft: Color.lerp(a.soft, b.soft, t)!,
    onSoft: Color.lerp(a.onSoft, b.onSoft, t)!,
  );
}
