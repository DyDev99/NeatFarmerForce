import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/utilities/app_clock.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/settings/data/local/settings_dao.dart';
import 'package:nff_farmer_app/features/weather/data/local/weather_dao.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_advice.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';

/// The forecast of open-meteo.com. It needs no key.
///
/// The free service is only for apps that earn nothing: no advertising, no
/// subscription, no commercial product. Read https://open-meteo.com/en/terms
/// before release. The credit on the weather page has to stay.
class OpenMeteoWeatherRepository implements WeatherRepository {
  OpenMeteoWeatherRepository(
    this._settings,
    this._weather, {
    http.Client? client,
    DateTime Function()? now,
  }) : _client = client ?? http.Client(),
       _now = now ?? DateTime.now;

  static const String _place = 'weather.place';
  static const Duration _patience = Duration(seconds: 15);

  /// The outlook changes once a day, and the forecast much more often.
  static const Duration _outlookFresh = Duration(hours: 24);

  // Names checked with https://open-meteo.com/en/docs and real answers.
  static const List<String> hourly = <String>[
    'temperature_2m',
    'apparent_temperature',
    'relative_humidity_2m',
    'precipitation_probability',
    'precipitation',
    'weather_code',
    'wind_speed_10m',
    'wind_gusts_10m',
    'et0_fao_evapotranspiration',
    'soil_moisture_3_to_9cm',
  ];
  static const List<String> daily = <String>[
    'weather_code',
    'temperature_2m_max',
    'temperature_2m_min',
    'precipitation_sum',
    'precipitation_probability_max',
    'wind_speed_10m_max',
    'wind_gusts_10m_max',
    'uv_index_max',
    'et0_fao_evapotranspiration',
    'sunrise',
    'sunset',
  ];

  // Names checked with https://open-meteo.com/en/docs/seasonal-forecast-api.
  // The weekly values come from the EC46 model. Two of them give the usual
  // rain: mean minus anomaly.
  static const List<String> weekly = <String>['precipitation_mean', 'precipitation_anomaly'];

  final SettingsDao _settings;
  final WeatherDao _weather;
  final http.Client _client;
  final DateTime Function() _now;

  /// About one kilometre: enough for the weather, and not the exact field.
  static String about(MapPoint p) =>
      '${p.latitude.toStringAsFixed(2)},${p.longitude.toStringAsFixed(2)}';

  static Map<String, String> _where(MapPoint p) => <String, String>{
    'latitude': p.latitude.toStringAsFixed(2),
    'longitude': p.longitude.toStringAsFixed(2),
    'timezone': 'Asia/Phnom_Penh',
  };

  @override
  Future<WeatherReport?> saved(MapPoint place) async {
    final WeatherRow? row = await _weather.find(about(place));
    return row == null ? null : _read(row);
  }

  static WeatherReport? _read(WeatherRow row) {
    try {
      return parse(
        jsonDecode(row.answer),
        outlook: row.outlook == null ? null : jsonDecode(row.outlook!),
        loadedAt: AppClock.inCambodia(row.loadedAt),
      );
    } on Object {
      return null;
    }
  }

  @override
  Future<WeatherReport> load(MapPoint place) async {
    final DateTime? outlookAt = (await _weather.find(about(place)))?.outlookAt;
    final Duration? age = outlookAt == null ? null : _now().difference(outlookAt);
    final bool keepsOutlook = age != null && !age.isNegative && age < _outlookFresh;
    // Both at once. The outlook never fails, so nothing is left behind when
    // the forecast does.
    final Future<String?> month = keepsOutlook ? Future<String?>.value() : _askOutlook(place);
    final String forecast = await _ask(
      Uri.https('api.open-meteo.com', '/v1/forecast', <String, String>{
        ..._where(place),
        'forecast_days': '${WeatherAdvice.forecastDays}',
        // For the rain of the last week.
        'past_days': '7',
        'hourly': hourly.join(','),
        'daily': daily.join(','),
      }),
    );
    final String? outlook = await month;
    // An answer that cannot be read must not replace a saved one.
    parse(jsonDecode(forecast), loadedAt: _now());
    await _weather.keep(about(place), forecast, _now(), outlook: outlook);
    return _read((await _weather.find(about(place)))!)!;
  }

  /// The month is an extra. Without it the forecast still counts.
  Future<String?> _askOutlook(MapPoint place) async {
    try {
      final String answer = await _ask(
        Uri.https('seasonal-api.open-meteo.com', '/v1/seasonal', <String, String>{
          ..._where(place),
          'weekly': weekly.join(','),
        }),
      );
      _weeks(jsonDecode(answer));
      return answer;
    } on Object {
      return null;
    }
  }

  Future<String> _ask(Uri address) async {
    final http.Response answer = await _client.get(address).timeout(_patience);
    if (answer.statusCode != 200) {
      throw WeatherProblem(answer.statusCode);
    }
    return utf8.decode(answer.bodyBytes);
  }

  @override
  Future<MapPoint?> chosenPlace() async {
    final List<double?> parts = ((await _settings.read(_place)) ?? '')
        .split(',')
        .map(double.tryParse)
        .toList();
    return switch (parts) {
      [final double latitude, final double longitude] => MapPoint(latitude, longitude),
      _ => null,
    };
  }

  @override
  Future<void> choosePlace(MapPoint place) =>
      _settings.writeAll(<String, String>{_place: '${place.latitude},${place.longitude}'});

  /// Reads an answer. Values that are missing stay null, and a day that is
  /// missing is left out. Throws only when there is no day at all.
  static WeatherReport parse(Object? json, {required DateTime loadedAt, Object? outlook}) {
    final _Table hours = _Table((json as Map<String, Object?>?)?['hourly']);
    final _Table days = _Table(json?['daily']);
    final Map<DateTime, List<HourForecast>> byDay = <DateTime, List<HourForecast>>{};
    for (int i = 0; i < hours.length; i++) {
      final DateTime? at = hours.time('time', i);
      if (at == null) {
        continue;
      }
      // Rain, its chance, gusts and ET0 are of the hour BEFORE the time they
      // stand at, so the hour that starts here finds them one place later.
      final DateTime? after = hours.time('time', i + 1);
      final int next = after != null && after.difference(at) == const Duration(hours: 1)
          ? i + 1
          : hours.length;
      (byDay[DateTime(at.year, at.month, at.day)] ??= <HourForecast>[]).add(
        HourForecast(
          at: at,
          degrees: hours.number('temperature_2m', i),
          feelsLike: hours.number('apparent_temperature', i),
          humidity: hours.number('relative_humidity_2m', i),
          rainChance: hours.number('precipitation_probability', next)?.round(),
          rainMm: hours.number('precipitation', next),
          code: hours.number('weather_code', i)?.round(),
          windKmh: hours.number('wind_speed_10m', i),
          gustKmh: hours.number('wind_gusts_10m', next),
          et0Mm: hours.number('et0_fao_evapotranspiration', next),
          soilMoisture: hours.number('soil_moisture_3_to_9cm', i),
        ),
      );
    }
    final List<DayForecast> read = <DayForecast>[
      for (int i = 0; i < days.length; i++)
        if (days.time('time', i) case final DateTime date)
          DayForecast(
            date: date,
            high: days.number('temperature_2m_max', i),
            low: days.number('temperature_2m_min', i),
            rainChance: days.number('precipitation_probability_max', i)?.round(),
            rainMm: days.number('precipitation_sum', i),
            code: days.number('weather_code', i)?.round(),
            windKmh: days.number('wind_speed_10m_max', i),
            gustKmh: days.number('wind_gusts_10m_max', i),
            uv: days.number('uv_index_max', i),
            et0Mm: days.number('et0_fao_evapotranspiration', i),
            sunrise: days.time('sunrise', i),
            sunset: days.time('sunset', i),
            hours: byDay[date] ?? const <HourForecast>[],
          ),
    ];
    if (read.isEmpty) {
      throw const FormatException('An answer without days');
    }
    return WeatherReport(loadedAt: loadedAt, days: read, weeks: _weeks(outlook));
  }

  static Map<DateTime, RainOutlook> _weeks(Object? json) {
    final _Table weeks = _Table((json as Map<String, Object?>?)?['weekly']);
    return <DateTime, RainOutlook>{
      for (int i = 0; i < weeks.length; i++)
        if (weeks.time('time', i) case final DateTime monday)
          monday: switch ((
            weeks.number('precipitation_mean', i),
            weeks.number('precipitation_anomaly', i),
          )) {
            (final double mean, final double change) => WeatherAdvice.outlook(
              usual: mean - change,
              change: change,
            ),
            _ => RainOutlook.unknown,
          },
    };
  }
}

/// Columns side by side, as Open-Meteo sends them.
class _Table {
  _Table(Object? json) : _columns = json is Map<String, Object?> ? json : const <String, Object?>{};

  final Map<String, Object?> _columns;

  Object? _at(String name, int i) => switch (_columns[name]) {
    final List<Object?> column when i < column.length => column[i],
    _ => null,
  };

  int get length => switch (_columns['time']) {
    final List<Object?> times => times.length,
    _ => 0,
  };

  double? number(String name, int i) => (_at(name, i) as num?)?.toDouble();

  /// Without a zone, which is how the service writes Cambodian time.
  DateTime? time(String name, int i) => DateTime.tryParse(_at(name, i) as String? ?? '');
}
