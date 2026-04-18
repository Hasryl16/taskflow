import 'package:connectivity_plus/connectivity_plus.dart';

abstract class ConnectivityInfo {
  Future<bool> get isConnected;
  Stream<bool> get onStatusChange;
}

class ConnectivityInfoImpl implements ConnectivityInfo {
  final Connectivity connectivity;
  ConnectivityInfoImpl(this.connectivity);

  @override
  Future<bool> get isConnected async {
    final result = await connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }

  @override
  Stream<bool> get onStatusChange =>
      connectivity.onConnectivityChanged.map((r) => r != ConnectivityResult.none);
}
