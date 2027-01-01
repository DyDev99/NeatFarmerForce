import 'package:equatable/equatable.dart';

import 'package:nff_farmer_app/core/core.dart';

enum LetterSize {
  small('Small', .9),
  normal('Normal', 1),
  large('Large', 1.2);

  const LetterSize(this.label, this.scale);

  final String label;
  final double scale;
}

enum ReminderKind {
  water('Water', 'When a farm needs water'),
  weather('Rain and wind', 'Before you spray or harvest'),
  jobs('Jobs for today', 'A list each morning'),
  diary('Record your work', 'If you wrote nothing for 3 days');

  const ReminderKind(this.label, this.description);

  final String label;
  final String description;
}

enum ReminderTime {
  early('Early', 6),
  noon('Noon', 12),
  evening('Evening', 18);

  const ReminderTime(this.label, this.hour);

  final String label;

  /// On a clock in Cambodia.
  final int hour;
}

/// What a farmer can choose about the app.
class AppSettings extends Equatable {
  const AppSettings({
    this.look = AppLook.light,
    this.letterSize = LetterSize.normal,
    this.language = AppLanguage.english,
    this.voice = AppLanguage.khmer,
    this.reminders = const <ReminderKind>{
      ReminderKind.water,
      ReminderKind.weather,
      ReminderKind.jobs,
    },
    this.reminderTime = ReminderTime.early,
    this.photosOnWifiOnly = true,
  });

  final AppLook look;
  final LetterSize letterSize;
  final AppLanguage language;

  /// Reading aloud and listening can use another language than the letters.
  final AppLanguage voice;
  final Set<ReminderKind> reminders;
  final ReminderTime reminderTime;

  /// Photos are big, and mobile internet costs money.
  final bool photosOnWifiOnly;

  AppSettings copyWith({
    AppLook? look,
    LetterSize? letterSize,
    AppLanguage? language,
    AppLanguage? voice,
    Set<ReminderKind>? reminders,
    ReminderTime? reminderTime,
    bool? photosOnWifiOnly,
  }) => AppSettings(
    look: look ?? this.look,
    letterSize: letterSize ?? this.letterSize,
    language: language ?? this.language,
    voice: voice ?? this.voice,
    reminders: reminders ?? this.reminders,
    reminderTime: reminderTime ?? this.reminderTime,
    photosOnWifiOnly: photosOnWifiOnly ?? this.photosOnWifiOnly,
  );

  @override
  List<Object?> get props => <Object?>[
    look,
    letterSize,
    language,
    voice,
    reminders,
    reminderTime,
    photosOnWifiOnly,
  ];
}
