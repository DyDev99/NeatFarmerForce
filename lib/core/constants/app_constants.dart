/// Values shared by more than one module.
abstract final class AppConstants {
  static const String databaseName = 'nff_farmer';

  /// Wait after typing before a search runs.
  static const Duration searchDebounce = Duration(milliseconds: 250);

  /// How long mock repositories pretend to work, so loading states are seen.
  static const Duration mockLatency = Duration(milliseconds: 500);
}
