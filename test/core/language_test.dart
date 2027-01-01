import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/localization/strings_km.dart';
import 'package:nff_farmer_app/core/localization/strings_zh.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/farm_care.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';
import 'package:nff_farmer_app/features/farms/domain/phone_location.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';
import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';

void main() {
  test('every name in the farm model has a Khmer and a Chinese text', () {
    final List<String> english = <String>[
      for (final Crop c in Crop.values) ...<String>[c.label, c.suggestedFarmName],
      for (final LandKind l in LandKind.values) l.label,
      for (final FarmNeed n in FarmNeed.values) ...<String>[n.status, n.job],
      'Let water in today',
      FarmCare.notPlanted,
      FarmCare.harvestedStatus,
      FarmCare.growingWell,
      FarmCare.rainComing,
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
    expect(stringsZh.keys.toSet(), stringsKm.keys.toSet());
  });

  test('every text of the weather has a Khmer and a Chinese text', () {
    // Most of these texts are chosen by a rule, so no page test sees them all.
    final RegExp texts = RegExp(r"'([A-Z{][^'\\$\n]*)'");
    final Set<String> missing = <String>{
      for (final FileSystemEntity f in Directory('lib/features/weather').listSync(recursive: true))
        if (f is File && f.path.endsWith('.dart') && !f.path.contains('/data/'))
          for (final RegExpMatch m in texts.allMatches(f.readAsStringSync()))
            if (!stringsKm.containsKey(m[1])) m[1]!,
    };
    expect(missing, isEmpty);
  });

  test('Khmer and Chinese keep the same places for values', () {
    Set<String> places(String s) =>
        RegExp(r'\{\w+\}').allMatches(s).map((RegExpMatch m) => m[0]!).toSet();
    for (final MapEntry<String, String> e in <MapEntry<String, String>>[
      ...stringsKm.entries,
      ...stringsZh.entries,
    ]) {
      expect(places(e.value), places(e.key), reason: e.key);
    }
  });

  test('a missing text falls back to English', () {
    expect(translate(AppLanguage.khmer, 'Not in the list'), 'Not in the list');
    expect(translate(AppLanguage.chinese, 'Not in the list'), 'Not in the list');
    expect(translate(AppLanguage.chinese, 'Weather'), '天气');
    expect(translate(AppLanguage.english, '{n} farms', <String, Object>{'n': 3}), '3 farms');
  });
}
