import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/models/models.dart';
import '../data/repositories/crud_repository.dart';

/// State for one Firestore collection. Listens in real time for the signed-in user.
class CollectionProvider<T extends Entity> extends ChangeNotifier {
  CollectionProvider(this._repo);
  final CrudRepository<T> _repo;

  List<T> items = [];
  bool loading = false, fromCache = false, hasPendingWrites = false, busy = false;
  String? error;
  String? _uid;
  StreamSubscription<SyncSnapshot<T>>? _sub;

  /// Called whenever auth changes. Cancels the old listener (no duplicates / leaks).
  void bind(String? uid) {
    if (uid == _uid) return;
    _sub?.cancel();
    _uid = uid;
    items = [];
    error = null;
    fromCache = hasPendingWrites = false;
    loading = uid != null;
    if (uid == null) return;
    _sub = _repo.watch(uid).listen((s) {
      items = s.items;
      fromCache = s.fromCache;
      hasPendingWrites = s.hasPendingWrites;
      loading = false;
      error = null;
      notifyListeners();
    }, onError: (Object e) {
      loading = false;
      error = e.toString().contains('permission-denied')
          ? 'You do not have permission to view this data.'
          : 'Could not load data. Please try again.';
      notifyListeners();
    });
  }

  Future<bool> save(T item, {required bool isNew}) =>
      _write(() => isNew ? _repo.add(_uid!, item) : _repo.update(_uid!, item));

  Future<bool> remove(String id) => _write(() => _repo.delete(_uid!, id));

  Future<bool> _write(Future<void> Function() op) async {
    if (busy || _uid == null) return false; // prevents duplicate submissions
    busy = true;
    error = null;
    notifyListeners();
    try {
      await op();
      return true;
    } catch (e) {
      error = e.toString().contains('permission-denied')
          ? 'Permission denied.'
          : 'The operation failed. Your input was kept - please retry.';
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
