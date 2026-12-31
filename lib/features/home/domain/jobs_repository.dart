import 'package:nff_farmer_app/features/home/domain/farm_job.dart';

abstract interface class JobsRepository {
  Stream<List<FarmJob>> watchToday();
  Future<void> setDone(String id, {required bool done});
}
