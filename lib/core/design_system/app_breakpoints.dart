/// Width classes. Design for [compact] first, then add.
enum AppWidth {
  /// Phones: below 600.
  compact,

  /// Large phones in landscape and tablets: 600 to 1023.
  medium,

  /// Desktops and large tablets: 1024 and up.
  expanded;

  bool get isCompact => this == compact;
  bool get isExpanded => this == expanded;
}

abstract final class AppBreakpoints {
  static const double medium = 600;
  static const double expanded = 1024;

  /// Reading width. Pages do not grow wider than this.
  static const double maxContent = 1120;

  /// Forms and settings.
  static const double maxForm = 640;

  static AppWidth of(double width) => switch (width) {
    < medium => AppWidth.compact,
    < expanded => AppWidth.medium,
    _ => AppWidth.expanded,
  };
}
