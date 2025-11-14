import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/stop_point.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _stopsCol(String uid) {
    return _db.collection('users').doc(uid).collection('stops');
  }

  Stream<List<StopPoint>> listenStops(String uid) {
    return _stopsCol(uid)
        .orderBy('name')
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => StopPoint.fromMap(d.id, d.data()))
            .toList());
  }

  Future<void> addStop(String uid, StopPoint stop) async {
    await _stopsCol(uid).add(stop.toMap());
  }

  Future<void> toggleDone(String uid, StopPoint stop) async {
    await _stopsCol(uid).doc(stop.id).update({'isDone': !stop.isDone});
  }

  Future<void> deleteStop(String uid, StopPoint stop) async {
    await _stopsCol(uid).doc(stop.id).delete();
  }
}
