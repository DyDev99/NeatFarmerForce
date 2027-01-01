import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/utilities/app_clock.dart';
import 'package:nff_farmer_app/core/utilities/new_id.dart';
import 'package:nff_farmer_app/features/photos/domain/photos_repository.dart';
import 'package:nff_farmer_app/features/records/domain/records_repository.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';

class RecordFormState extends Equatable {
  const RecordFormState({
    required this.kind,
    required this.amount,
    required this.money,
    this.farmId,
    this.photos = const <Uint8List>[],
    this.cameraProblem = false,
    this.saved = false,
  });

  final WorkKind kind;
  final String? farmId;
  final int amount;

  /// A cost, or an income when the kind earns.
  final int money;

  /// Taken now, and kept with the record when it is saved.
  final List<Uint8List> photos;

  /// The camera did not open, mostly because it is not allowed.
  final bool cameraProblem;
  final bool saved;

  RecordFormState copyWith({
    String? farmId,
    int? amount,
    int? money,
    List<Uint8List>? photos,
    bool cameraProblem = false,
    bool? saved,
  }) => RecordFormState(
    kind: kind,
    farmId: farmId ?? this.farmId,
    amount: amount ?? this.amount,
    money: money ?? this.money,
    photos: photos ?? this.photos,
    cameraProblem: cameraProblem,
    saved: saved ?? this.saved,
  );

  @override
  List<Object?> get props => <Object?>[kind, farmId, amount, money, photos, cameraProblem, saved];
}

class RecordFormCubit extends Cubit<RecordFormState> {
  RecordFormCubit(
    this._repository,
    this._photos,
    this._camera, {
    required WorkKind kind,
    String? farmId,
  }) : super(
         RecordFormState(
           kind: kind,
           farmId: farmId,
           amount: kind.usualAmount,
           money: kind.usualCost,
         ),
       );

  final RecordsRepository _repository;
  final PhotosRepository _photos;
  final PhotoCamera _camera;
  bool _saving = false;

  void chooseFarm(String id) => emit(state.copyWith(farmId: id));
  void less() => emit(state.copyWith(amount: state.amount > 1 ? state.amount - 1 : 1));
  void more() => emit(state.copyWith(amount: state.amount + 1));

  /// Reads "120,000" and "120000" the same way.
  void setMoney(String text) =>
      emit(state.copyWith(money: int.tryParse(text.replaceAll(RegExp('[^0-9]'), '')) ?? 0));

  Future<void> takePhoto() async {
    try {
      final Uint8List? photo = await _camera.take();
      if (photo != null && !isClosed) {
        emit(state.copyWith(photos: <Uint8List>[...state.photos, photo]));
      }
    } on Object {
      if (!isClosed) {
        emit(state.copyWith());
        emit(state.copyWith(cameraProblem: true));
      }
    }
  }

  void removePhoto(Uint8List photo) => emit(
    state.copyWith(photos: state.photos.where((Uint8List p) => !identical(p, photo)).toList()),
  );

  Future<void> save() async {
    final String? farmId = state.farmId;
    if (farmId == null || _saving) {
      return;
    }
    _saving = true;
    final DateTime now = AppClock.now();
    final bool earns = state.kind.earns;
    final String id = newId();
    await _repository.add(
      WorkRecord(
        id: id,
        farmId: farmId,
        kind: state.kind,
        amount: state.amount,
        at: now,
        cost: earns ? 0 : state.money,
        income: earns ? state.money : 0,
      ),
    );
    for (final Uint8List photo in state.photos) {
      try {
        await _photos.add(farmId: farmId, recordId: id, photo: photo);
      } on Object {
        // The record itself is safe. A full phone must not take it away.
        continue;
      }
    }
    if (!isClosed) {
      emit(state.copyWith(saved: true));
    }
  }
}
