import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';

/// Wednesday morning, as in the sample data.
final DateTime weatherNow = DateTime(2027, 1, 6, 6, 30);

HourForecast _same(HourForecast h) => h;

/// Calm, dry, mild hours that are good for all work, unless [change] says
/// otherwise. Hour 0 is midnight of the first day.
WeatherReport weather({
  DateTime? loadedAt,
  DateTime? from,
  int days = 16,
  HourForecast Function(HourForecast h) change = _same,
  DayForecast Function(DayForecast d)? day,
  Map<DateTime, RainOutlook> weeks = const <DateTime, RainOutlook>{},
}) {
  final DateTime start = from ?? DateTime(2027, 1, 6);
  return WeatherReport(
    loadedAt: loadedAt ?? weatherNow,
    weeks: weeks,
    days: <DayForecast>[
      for (int i = 0; i < days; i++)
        () {
          final DateTime date = WeatherReport.dayAfter(start, i);
          final List<HourForecast> hours = <HourForecast>[
            for (int h = 0; h < 24; h++) change(hour(DateTime(date.year, date.month, date.day, h))),
          ];
          final DayForecast d = DayForecast(
            date: date,
            high: 32,
            low: 23,
            rainChance: hours.fold<int>(
              0,
              (int a, HourForecast h) => (h.rainChance ?? 0) > a ? h.rainChance! : a,
            ),
            rainMm: hours.fold<double>(0, (double a, HourForecast h) => a + (h.rainMm ?? 0)),
            code: 1,
            windKmh: 9,
            gustKmh: 15,
            uv: 8,
            et0Mm: 5,
            hours: hours,
          );
          return day == null ? d : day(d);
        }(),
    ],
  );
}

/// 28° and 65% give a Delta T of about 5.
HourForecast hour(
  DateTime at, {
  double? degrees = 28,
  double? feelsLike = 30,
  double? humidity = 65,
  int? rainChance = 0,
  double? rainMm = 0,
  int? code = 1,
  double? windKmh = 8,
  double? gustKmh = 12,
}) => HourForecast(
  at: at,
  degrees: degrees,
  feelsLike: feelsLike,
  humidity: humidity,
  rainChance: rainChance,
  rainMm: rainMm,
  code: code,
  windKmh: windKmh,
  gustKmh: gustKmh,
  et0Mm: .2,
  soilMoisture: .2,
);

/// Rain of [mm] in each hour that [test] picks.
HourForecast Function(HourForecast h) rainWhen(
  bool Function(DateTime at) test, {
  double mm = 3,
  int chance = 80,
}) =>
    (HourForecast h) => test(h.at) ? hour(h.at, rainChance: chance, rainMm: mm) : h;

/// Gives what a test says, and counts the questions.
class FakeWeather implements WeatherRepository {
  FakeWeather({this.answer, this.kept, this.chosen});

  /// Null fails, as without internet.
  WeatherReport? answer;
  WeatherReport? kept;
  MapPoint? chosen;
  int asked = 0;

  /// Never answers while this is true.
  bool hangs = false;

  @override
  Future<WeatherReport> load(MapPoint place) async {
    asked++;
    if (hangs) {
      await Future<void>.delayed(const Duration(days: 1));
    }
    return answer ?? (throw StateError('no internet'));
  }

  @override
  Future<WeatherReport?> saved(MapPoint place) async => kept;

  @override
  Future<MapPoint?> chosenPlace() async => chosen;

  @override
  Future<void> choosePlace(MapPoint place) async => chosen = place;
}
