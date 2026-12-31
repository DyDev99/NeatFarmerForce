import 'package:nff_farmer_app/core/constants/app_constants.dart';
import 'package:nff_farmer_app/core/utilities/mock_store.dart';
import 'package:nff_farmer_app/features/records/data/sample_records.dart';
import 'package:nff_farmer_app/features/records/domain/records_repository.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';

class MockRecordsRepository implements RecordsRepository {
  MockRecordsRepository({List<WorkRecord>? seed, Duration latency = AppConstants.mockLatency})
    : _store = MockStore<WorkRecord>(seed ?? sampleRecords(), latency: latency);

  final MockStore<WorkRecord> _store;

  @override
  Stream<List<WorkRecord>> watchAll() => _store.watch();

  @override
  Future<void> add(WorkRecord record) async =>
      _store.update((List<WorkRecord> all) => all..insert(0, record));
}
