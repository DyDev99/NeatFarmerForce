import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';

/// The one job a farm page puts first, and what it says when it is done.
class FarmCare {
  const FarmCare({
    required this.job,
    required this.note,
    required this.doneJob,
    required this.doneNote,
  });

  final String job;
  final String note;
  final String doneJob;
  final String doneNote;

  /// Sample advice for the mockup.
  static FarmCare of(Farm farm) => switch (farm.crop) {
    Crop.rice => const FarmCare(
      job: 'Let water in today',
      note: 'Last watered 6 days ago',
      doneJob: 'Watered today',
      doneNote: 'We remind you when it is time',
    ),
    Crop.corn => const FarmCare(
      job: 'Look for worms today',
      note: 'Open the top leaves of 10 plants',
      doneJob: 'Checked today',
      doneNote: 'Look again in 3 days',
    ),
    Crop.banana => const FarmCare(
      job: 'Cut extra shoots',
      note: 'Keep one strong shoot by each plant',
      doneJob: 'Shoots cut today',
      doneNote: 'Look again in 4 weeks',
    ),
    _ => const FarmCare(
      job: 'Walk through this farm',
      note: 'Look at the leaves and the soil',
      doneJob: 'Checked today',
      doneNote: 'Look again in 3 days',
    ),
  };
}
