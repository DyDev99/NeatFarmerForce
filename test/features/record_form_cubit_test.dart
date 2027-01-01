import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/core/utilities/app_clock.dart';
import 'package:nff_farmer_app/features/photos/data/mock_photos.dart';
import 'package:nff_farmer_app/features/photos/domain/photos_repository.dart';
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
    final RecordFormCubit form = RecordFormCubit(
      records,
      MockPhotosRepository(),
      const NoCamera(),
      kind: WorkKind.feed,
      farmId: 'road',
    );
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
    final RecordFormCubit form = RecordFormCubit(
      records,
      MockPhotosRepository(),
      const NoCamera(),
      kind: WorkKind.harvest,
      farmId: 'canal',
    );
    addTearDown(form.close);
    form.setMoney('900000');
    await form.save();

    expect(records.added.single.income, 900000);
    expect(records.added.single.cost, 0);
  });

  test('pressing save twice, or without a farm, writes nothing more', () async {
    final _Records records = _Records();
    final RecordFormCubit form = RecordFormCubit(
      records,
      MockPhotosRepository(),
      const NoCamera(),
      kind: WorkKind.water,
    );
    addTearDown(form.close);
    await form.save();
    expect(records.added, isEmpty);

    form.chooseFarm('canal');
    await Future.wait(<Future<void>>[form.save(), form.save()]);
    expect(records.added, hasLength(1));
  });

  test('photos are saved with the record, and a broken one does not lose the work', () async {
    final _Records records = _Records();
    final MockPhotosRepository photos = MockPhotosRepository();
    final RecordFormCubit form = RecordFormCubit(
      records,
      photos,
      _Camera(),
      kind: WorkKind.water,
      farmId: 'canal',
    );
    addTearDown(form.close);
    await form.takePhoto();
    await form.takePhoto();
    form.removePhoto(form.state.photos.first);
    await form.save();
    expect(photos.photos.single.recordId, records.added.single.id);
    expect(photos.photos.single.farmId, 'canal');

    final RecordFormCubit full = RecordFormCubit(
      records,
      _FullPhone(),
      _Camera(),
      kind: WorkKind.water,
      farmId: 'canal',
    );
    addTearDown(full.close);
    await full.takePhoto();
    await full.save();
    expect(full.state.saved, isTrue);
    expect(records.added, hasLength(2));
  });
}

class _Camera implements PhotoCamera {
  @override
  Future<Uint8List?> take({bool self = false}) async => Uint8List.fromList(<int>[0xFF, 0xD8]);

  @override
  Future<Uint8List?> choose() async => null;
}

class _FullPhone extends MockPhotosRepository {
  @override
  Future<void> add({
    required String farmId,
    required String recordId,
    required Uint8List photo,
  }) async => throw StateError('no room');
}
