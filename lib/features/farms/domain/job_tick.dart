import 'package:equatable/equatable.dart';

import 'package:nff_farmer_app/features/farms/domain/farm_care.dart';

/// A job that the farmer ticked on [day] without writing a record.
class JobTick extends Equatable {
  const JobTick({required this.farmId, required this.need, required this.day});

  final String farmId;
  final FarmNeed need;
  final DateTime day;

  @override
  List<Object?> get props => <Object?>[farmId, need, day];
}
