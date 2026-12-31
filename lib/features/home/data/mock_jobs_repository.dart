import 'package:nff_farmer_app/core/constants/app_constants.dart';
import 'package:nff_farmer_app/core/utilities/mock_store.dart';
import 'package:nff_farmer_app/features/home/domain/farm_job.dart';
import 'package:nff_farmer_app/features/home/domain/jobs_repository.dart';

class MockJobsRepository implements JobsRepository {
  MockJobsRepository({List<FarmJob>? seed, Duration latency = AppConstants.mockLatency})
    : _store = MockStore<FarmJob>(seed ?? sampleJobs, latency: latency);

  static const List<FarmJob> sampleJobs = <FarmJob>[
    FarmJob(id: 'water', title: 'Let water in', farmName: 'Canal field', when: 'by 9:00'),
    FarmJob(id: 'feed', title: 'Fertilizer, 1 bag', farmName: 'Road field', when: 'morning'),
    FarmJob(
      id: 'sell',
      title: 'Sell 2 banana bunches',
      farmName: 'Banana garden',
      when: '6:10',
      done: true,
    ),
  ];

  final MockStore<FarmJob> _store;

  @override
  Stream<List<FarmJob>> watchToday() => _store.watch();

  @override
  Future<void> setDone(String id, {required bool done}) async => _store.update(
    (List<FarmJob> all) => <FarmJob>[
      for (final FarmJob j in all) j.id == id ? j.copyWith(done: done) : j,
    ],
  );
}
