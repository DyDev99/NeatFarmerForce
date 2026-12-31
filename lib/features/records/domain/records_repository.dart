import 'package:nff_farmer_app/features/records/domain/work_record.dart';

abstract interface class RecordsRepository {
  /// Newest first. Emits again after every change.
  Stream<List<WorkRecord>> watchAll();

  Future<void> add(WorkRecord record);
}
