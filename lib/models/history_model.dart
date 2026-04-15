import 'package:cloud_firestore/cloud_firestore.dart';

class MedHistory {
  final String id;
  final String uid;
  final String medId;
  final String name;
  final String dosage;
  final String time;
  final String status; // 'taken', 'missed', 'added', 'deleted'
  final DateTime? timestamp;

  MedHistory({
    required this.id,
    required this.uid,
    required this.medId,
    required this.name,
    required this.dosage,
    required this.time,
    required this.status,
    this.timestamp,
  });

  factory MedHistory.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MedHistory(
      id: doc.id,
      uid: data['uid'] ?? '',
      medId: data['medId'] ?? '',
      name: data['name'] ?? '',
      dosage: data['dosage'] ?? '',
      time: data['time'] ?? '',
      status: data['status'] ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'medId': medId,
        'name': name,
        'dosage': dosage,
        'time': time,
        'status': status,
        'timestamp': FieldValue.serverTimestamp(),
      };
}
