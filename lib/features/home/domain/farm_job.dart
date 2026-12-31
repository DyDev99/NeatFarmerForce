import 'package:equatable/equatable.dart';

/// Something to do today.
class FarmJob extends Equatable {
  const FarmJob({
    required this.id,
    required this.title,
    required this.farmName,
    required this.when,
    this.done = false,
  });

  final String id;
  final String title;
  final String farmName;
  final String when;
  final bool done;

  FarmJob copyWith({bool? done}) =>
      FarmJob(id: id, title: title, farmName: farmName, when: when, done: done ?? this.done);

  @override
  List<Object?> get props => <Object?>[id, title, farmName, when, done];
}
