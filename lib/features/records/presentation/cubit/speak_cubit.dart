import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/features/records/domain/work_record.dart';

/// What the app understood.
class HeardWork extends Equatable {
  const HeardWork({
    required this.sentence,
    required this.kind,
    required this.amount,
    required this.farmId,
    required this.cost,
  });

  final String sentence;
  final WorkKind kind;
  final int amount;
  final String farmId;
  final int cost;

  @override
  List<Object?> get props => <Object?>[sentence, kind, amount, farmId, cost];
}

/// Listening, then a sentence to check. The mockup always hears the same
/// sentence. A speech service replaces [_sample].
class SpeakCubit extends Cubit<HeardWork?> {
  SpeakCubit({this.listenFor = const Duration(milliseconds: 1600)}) : super(null);

  final Duration listenFor;

  static const HeardWork _sample = HeardWork(
    sentence: 'One bag of fertilizer in the road field, one hundred and twenty thousand riel',
    kind: WorkKind.feed,
    amount: 1,
    farmId: 'road',
    cost: 120000,
  );

  Future<void> listen() async {
    emit(null);
    await Future<void>.delayed(listenFor);
    if (!isClosed) {
      emit(_sample);
    }
  }
}
