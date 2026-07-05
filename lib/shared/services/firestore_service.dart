import 'package:cloud_firestore/cloud_firestore.dart';

import '../networks/network_failure.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> collection(String path) {
    return _firestore.collection(path);
  }

  Stream<List<Map<String, dynamic>>> streamCollection(
    String path, {
    Query<Map<String, dynamic>> Function(Query<Map<String, dynamic>> query)?
    queryBuilder,
  }) {
    Query<Map<String, dynamic>> query = _firestore.collection(path);
    if (queryBuilder != null) query = queryBuilder(query);

    return query.snapshots().map(
      (snapshot) =>
          snapshot.docs
              .map((doc) => {...doc.data(), '_docId': doc.id})
              .toList(),
    );
  }

  Future<Map<String, dynamic>?> getDocument(String path, String docId) async {
    try {
      final snapshot = await _firestore.collection(path).doc(docId).get();
      if (!snapshot.exists) return null;
      return {...snapshot.data()!, '_docId': snapshot.id};
    } catch (e) {
      throw NetworkFailure.fromException(e);
    }
  }

  Future<String> addDocument(String path, Map<String, dynamic> data) async {
    try {
      final docRef = await _firestore.collection(path).add(data);
      return docRef.id;
    } catch (e) {
      throw NetworkFailure.fromException(e);
    }
  }

  Future<void> setDocument(
    String path,
    String docId,
    Map<String, dynamic> data, {
    bool merge = false,
  }) async {
    try {
      await _firestore
          .collection(path)
          .doc(docId)
          .set(data, SetOptions(merge: merge));
    } catch (e) {
      throw NetworkFailure.fromException(e);
    }
  }

  Future<void> updateDocument(
    String path,
    String docId,
    Map<String, dynamic> data,
  ) async {
    try {
      await _firestore.collection(path).doc(docId).update(data);
    } catch (e) {
      throw NetworkFailure.fromException(e);
    }
  }

  Future<void> deleteDocument(String path, String docId) async {
    try {
      await _firestore.collection(path).doc(docId).delete();
    } catch (e) {
      throw NetworkFailure.fromException(e);
    }
  }
}
