import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/core/utilities/app_clock.dart';
import 'package:nff_farmer_app/features/records/domain/records_repository.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';
import 'package:nff_farmer_app/features/records/presentation/cubit/record_form_cubit.dart';

class _Records implements RecordsRepository {
  final List<WorkRecord> added = <WorkRecord>[];

  @override
  Future<void> add(WorkRecord record) async => added.add(record);

  @override
  Stream<List<WorkRecord>> watchAll() => Stream<List<WorkRecord>>.value(added);
}

void main() {
  setUp(() => AppClock.stopAt(AppClock.sampleNow));
  tearDown(() => AppClock.stopAt(null));

  test('a cost is written as a cost', () async {
    final _Records records = _Records();
    final RecordFormCubit form = RecordFormCubit(records, kind: WorkKind.feed, farmId: 'road');
    addTearDown(form.close);
    form
      ..more()
      ..setMoney('240,000');
    await form.save();

    expect(form.state.saved, isTrue);
    expect(records.added.single.amount, 2);
    expect(records.added.single.cost, 240000);
    expect(records.added.single.income, 0);
  });

  test('a harvest is written as income', () async {
    final _Records records = _Records();
    final RecordFormCubit form = RecordFormCubit(records, kind: WorkKind.harvest, farmId: 'canal');
    addTearDown(form.close);
    form.setMoney('900000');
    await form.save();

    expect(records.added.single.income, 900000);
    expect(records.added.single.cost, 0);
  });

  test('pressing save twice, or without a farm, writes nothing more', () async {
    final _Records records = _Records();
    final RecordFormCubit form = RecordFormCubit(records, kind: WorkKind.water);
    addTearDown(form.close);
    await form.save();
    expect(records.added, isEmpty);

    form.chooseFarm('canal');
    await Future.wait(<Future<void>>[form.save(), form.save()]);
    expect(records.added, hasLength(1));
  });
}
