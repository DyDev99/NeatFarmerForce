/// The four moments every loading screen has.
enum LoadStatus {
  initial,
  loading,
  ready,
  failed;

  bool get isBusy => this == initial || this == loading;
}
