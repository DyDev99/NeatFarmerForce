enum NetworkKind { none, mobile, wifi }

/// What the phone is connected to. That does not mean the internet works.
abstract interface class Network {
  Future<NetworkKind> now();
  Stream<NetworkKind> get changes;
}
