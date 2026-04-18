import 'dart:async';
import 'connectivity_info.dart';

class SyncManager {
  final ConnectivityInfo connectivityInfo;
  StreamSubscription<bool>? _sub;

  SyncManager(this.connectivityInfo);

  void startListening(Future<void> Function() onReconnect) {
    _sub = connectivityInfo.onStatusChange.listen((isOnline) {
      if (isOnline) onReconnect();
    });
  }

  void dispose() => _sub?.cancel();
}
