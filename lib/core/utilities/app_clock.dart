/// The current time. The mockup stops the clock at the day the sample data
/// was made for, so its pages always make sense.
abstract final class AppClock {
  static DateTime? _fixed;

  /// Wednesday, 6 January 2027, early morning.
  static final DateTime sampleNow = DateTime(2027, 1, 6, 6, 30);

  static DateTime now() => _fixed ?? DateTime.now();

  /// What a clock on a wall in Cambodia shows, also when the phone is set to
  /// another time zone. The weather comes in this time.
  static DateTime cambodia() => _fixed ?? inCambodia(DateTime.now());

  /// Cambodia is seven hours ahead of UTC all year.
  static const Duration _ahead = Duration(hours: 7);

  static DateTime inCambodia(DateTime moment) {
    final DateTime t = moment.toUtc().add(_ahead);
    return DateTime(t.year, t.month, t.day, t.hour, t.minute, t.second);
  }

  /// The moment at which a clock in Cambodia shows [wall].
  static DateTime momentOf(DateTime wall) => DateTime.utc(
    wall.year,
    wall.month,
    wall.day,
    wall.hour,
    wall.minute,
    wall.second,
  ).subtract(_ahead);

  /// Null lets the real time run again.
  static void stopAt(DateTime? time) => _fixed = time;
}
