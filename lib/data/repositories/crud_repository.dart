import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

class SyncSnapshot<T> {
  final List<T> items;
  final bool fromCache, hasPendingWrites;
  const SyncSnapshot(this.items, this.fromCache, this.hasPendingWrites);
}

/// Generic repository over users/{uid}/{collection}. Only this layer touches Firestore.
class CrudRepository<T extends Entity> {
  CrudRepository(this._db, this.collection, this._fromMap);
  final FirebaseFirestore _db;
  final String collection;
  final T Function(String id, Map<String, dynamic> data) _fromMap;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection(collection);

  /// Real-time listener. Metadata changes are included so the UI can show
  /// "cached" / "pending write" states accurately.
  Stream<SyncSnapshot<T>> watch(String uid) =>
      _col(uid).snapshots(includeMetadataChanges: true).map((s) => SyncSnapshot(
          s.docs.map((d) => _fromMap(d.id, d.data())).toList(),
          s.metadata.isFromCache,
          s.metadata.hasPendingWrites));

  Future<void> add(String uid, T item) => _local(_col(uid).doc().set({
        ...item.toMap(uid),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }));

  Future<void> update(String uid, T item) => _local(_col(uid).doc(item.id).update({
        ...item.toMap(uid),
        'updatedAt': FieldValue.serverTimestamp(),
      }));

  Future<void> delete(String uid, String id) => _local(_col(uid).doc(id).delete());

  /// Firestore write futures only complete once the SERVER acknowledges.
  /// Offline, they stay pending (the write is queued locally and the snapshot
  /// listener already shows it). Errors such as permission-denied arrive fast
  /// when online, so a short timeout lets the UI continue while offline.
  Future<void> _local(Future<void> write) =>
      write.timeout(const Duration(seconds: 3), onTimeout: () {});
}
