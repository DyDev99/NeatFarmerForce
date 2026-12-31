import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/utilities/app_clock.dart';
import 'package:nff_farmer_app/features/records/domain/records_repository.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';

class RecordFormState extends Equatable {
  const RecordFormState({
    required this.kind,
    required this.amount,
    required this.money,
    this.farmId,
    this.saved = false,
  });

  final WorkKind kind;
  final String? farmId;
  final int amount;

  /// A cost, or an income when the kind earns.
  final int money;
  final bool saved;

  RecordFormState copyWith({String? farmId, int? amount, int? money, bool? saved}) =>
      RecordFormState(
        kind: kind,
        farmId: farmId ?? this.farmId,
        amount: amount ?? this.amount,
        money: money ?? this.money,
        saved: saved ?? this.saved,
      );

  @override
  List<Object?> get props => <Object?>[kind, farmId, amount, money, saved];
}

class RecordFormCubit extends Cubit<RecordFormState> {
  RecordFormCubit(this._repository, {required WorkKind kind, String? farmId})
    : super(
        RecordFormState(
          kind: kind,
          farmId: farmId,
          amount: kind.usualAmount,
          money: kind.usualCost,
        ),
      );

  final RecordsRepository _repository;
  bool _saving = false;

  void chooseFarm(String id) => emit(state.copyWith(farmId: id));
  void less() => emit(state.copyWith(amount: state.amount > 1 ? state.amount - 1 : 1));
  void more() => emit(state.copyWith(amount: state.amount + 1));

  /// Reads "120,000" and "120000" the same way.
  void setMoney(String text) =>
      emit(state.copyWith(money: int.tryParse(text.replaceAll(RegExp('[^0-9]'), '')) ?? 0));

  Future<void> save() async {
    final String? farmId = state.farmId;
    if (farmId == null || _saving) {
      return;
    }
    _saving = true;
    final DateTime now = AppClock.now();
    final bool earns = state.kind.earns;
    await _repository.add(
      WorkRecord(
        id: 'record-${DateTime.now().microsecondsSinceEpoch}',
        farmId: farmId,
        kind: state.kind,
        amount: state.amount,
        at: now,
        cost: earns ? 0 : state.money,
        income: earns ? state.money : 0,
      ),
    );
    emit(state.copyWith(saved: true));
  }
}
