import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Only a hint: network availability does not guarantee Firebase is reachable.
/// Real sync state comes from Firestore snapshot metadata.
class ConnectivityProvider extends ChangeNotifier {
  ConnectivityProvider() {
    Connectivity().checkConnectivity().then(_update);
    _sub = Connectivity().onConnectivityChanged.listen(_update);
  }
  late final StreamSubscription<List<ConnectivityResult>> _sub;
  bool online = true;

  void _update(List<ConnectivityResult> r) {
    final now = !r.contains(ConnectivityResult.none);
    if (now != online) {
      online = now;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
