/// The current time. The mockup stops the clock at the day the sample data
/// was made for, so its pages always make sense.
abstract final class AppClock {
  static DateTime? _fixed;

  /// Wednesday, 6 January 2027, early morning.
  static final DateTime sampleNow = DateTime(2027, 1, 6, 6, 30);

  static DateTime now() => _fixed ?? DateTime.now();

  /// Null lets the real time run again.
  static void stopAt(DateTime? time) => _fixed = time;
}
