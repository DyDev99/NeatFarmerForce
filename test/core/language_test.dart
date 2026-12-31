import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/localization/strings_km.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';
import 'package:nff_farmer_app/features/farms/domain/phone_location.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';
import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';

void main() {
  test('every name in the farm model has a Khmer text', () {
    final List<String> english = <String>[
      for (final Crop c in Crop.values) ...<String>[c.label, c.suggestedFarmName],
      for (final LandKind l in LandKind.values) l.label,
      for (final FarmStatus s in FarmStatus.values) s.label,
      for (final LocationProblem p in LocationProblem.values) p.message,
      for (final CostGroup g in CostGroup.values) g.label,
      for (final WorkKind k in WorkKind.values) ...<String>[
        k.label,
        k.question,
        k.unitOne,
        k.unitMany,
      ],
      for (final ReminderKind r in ReminderKind.values) ...<String>[r.label, r.description],
    ];
    expect(english.where((String t) => !stringsKm.containsKey(t)), isEmpty);
  });

  test('Khmer keeps the same places for values', () {
    Set<String> places(String s) =>
        RegExp(r'\{\w+\}').allMatches(s).map((RegExpMatch m) => m[0]!).toSet();
    for (final MapEntry<String, String> e in stringsKm.entries) {
      expect(places(e.value), places(e.key), reason: e.key);
    }
  });

  test('a missing text falls back to English', () {
    expect(translate(AppLanguage.khmer, 'Not in the list'), 'Not in the list');
    expect(translate(AppLanguage.chinese, 'Weather'), 'Weather');
    expect(translate(AppLanguage.english, '{n} farms', <String, Object>{'n': 3}), '3 farms');
  });
}
