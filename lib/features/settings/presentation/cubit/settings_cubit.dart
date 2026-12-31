import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';
import 'package:nff_farmer_app/features/settings/domain/settings_repository.dart';

/// Theme, language and letter size: the only state the whole app shares.
class SettingsCubit extends Cubit<AppSettings> {
  SettingsCubit(this._repository) : super(const AppSettings());

  final SettingsRepository _repository;

  Future<void> load() async => emit(await _repository.load());

  /// Shows the change at once, then stores it.
  Future<void> update(AppSettings settings) async {
    emit(settings);
    await _repository.save(settings);
  }

  Future<void> toggleReminder(ReminderKind kind) => update(
    state.copyWith(
      reminders: state.reminders.contains(kind)
          ? (<ReminderKind>{...state.reminders}..remove(kind))
          : <ReminderKind>{...state.reminders, kind},
    ),
  );
}
