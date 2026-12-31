import 'package:equatable/equatable.dart';

enum Sky { sun, rain }

class DayForecast extends Equatable {
  const DayForecast({
    required this.day,
    required this.sky,
    required this.words,
    required this.degrees,
  });

  final String day;
  final Sky sky;
  final String words;
  final int degrees;

  @override
  List<Object?> get props => <Object?>[day, sky, words, degrees];
}

class WeatherReport extends Equatable {
  const WeatherReport({
    required this.updated,
    required this.short,
    required this.degrees,
    required this.rainChance,
    required this.windKmh,
    required this.sprayTitle,
    required this.sprayNote,
    required this.goodHours,
    required this.days,
  });

  final String updated;

  /// One line for the home page.
  final String short;
  final int degrees;
  final int rainChance;
  final int windKmh;
  final String sprayTitle;
  final String sprayNote;

  /// From 6:00, hour by hour: is the wind low enough to spray?
  final List<bool> goodHours;
  final List<DayForecast> days;

  @override
  List<Object?> get props => <Object?>[
    updated,
    short,
    degrees,
    rainChance,
    windKmh,
    sprayTitle,
    sprayNote,
    goodHours,
    days,
  ];
}

abstract interface class WeatherRepository {
  Future<WeatherReport> load();
}
