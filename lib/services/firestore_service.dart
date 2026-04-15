import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/medicine_model.dart';
import '../models/history_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── MEDICINES ──
  Stream<List<Medicine>> getMedicinesStream(String uid) {
    return _db
        .collection('medicines')
        .where('uid', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map((d) => Medicine.fromFirestore(d)).toList();
      list.sort((a, b) =>
          (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
      return list;
    });
  }

  Future<String> addMedicine(Medicine medicine) async {
    final doc = await _db.collection('medicines').add(medicine.toMap());
    await _logHistory(
      uid: medicine.uid,
      medId: doc.id,
      name: medicine.name,
      dosage: medicine.dosage,
      time: medicine.time,
      status: 'added',
    );
    return doc.id;
  }

  Future<void> updateMedicineTaken(String id, bool taken, Medicine med) async {
    await _db.collection('medicines').doc(id).update({'taken': taken});
    await _logHistory(
      uid: med.uid,
      medId: id,
      name: med.name,
      dosage: med.dosage,
      time: med.time,
      status: taken ? 'taken' : 'pending',
    );
  }

  Future<void> deleteMedicine(String id, Medicine med) async {
    await _db.collection('medicines').doc(id).delete();
    await _logHistory(
      uid: med.uid,
      medId: id,
      name: med.name,
      dosage: med.dosage,
      time: med.time,
      status: 'deleted',
    );
  }

  // ── HISTORY ──
  Stream<List<MedHistory>> getHistoryStream(String uid) {
    return _db
        .collection('history')
        .where('uid', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map((d) => MedHistory.fromFirestore(d)).toList();
      list.sort((a, b) =>
          (b.timestamp ?? DateTime(0)).compareTo(a.timestamp ?? DateTime(0)));
      return list;
    });
  }

  Future<void> _logHistory({
    required String uid,
    required String medId,
    required String name,
    required String dosage,
    required String time,
    required String status,
  }) async {
    await _db.collection('history').add({
      'uid': uid,
      'medId': medId,
      'name': name,
      'dosage': dosage,
      'time': time,
      'status': status,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}
