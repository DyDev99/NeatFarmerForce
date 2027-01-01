import 'package:connectivity_plus/connectivity_plus.dart';

import 'package:nff_farmer_app/features/sync/domain/network.dart';

class PhoneNetwork implements Network {
  final Connectivity _phone = Connectivity();

  static NetworkKind _kind(List<ConnectivityResult> found) =>
      found.contains(ConnectivityResult.wifi) || found.contains(ConnectivityResult.ethernet)
      ? NetworkKind.wifi
      : found.every((ConnectivityResult r) => r == ConnectivityResult.none)
      ? NetworkKind.none
      : NetworkKind.mobile;

  @override
  Future<NetworkKind> now() async => _kind(await _phone.checkConnectivity());

  @override
  Stream<NetworkKind> get changes => _phone.onConnectivityChanged.map(_kind).distinct();
}
