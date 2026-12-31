/// Small date helpers that need no locale data.
extension AppDate on DateTime {
  DateTime get dayOnly => DateTime(year, month, day);

  bool isSameDay(DateTime other) => dayOnly == other.dayOnly;
}
