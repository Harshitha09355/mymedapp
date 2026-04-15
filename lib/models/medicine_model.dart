import 'package:cloud_firestore/cloud_firestore.dart';

class Medicine {
  final String id;
  final String uid;
  final String name;
  final String dosage;
  final String time; // "HH:mm" 24h format
  final String frequency;
  final bool taken;
  final DateTime? createdAt;

  Medicine({
    required this.id,
    required this.uid,
    required this.name,
    required this.dosage,
    required this.time,
    required this.frequency,
    required this.taken,
    this.createdAt,
  });

  factory Medicine.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Medicine(
      id: doc.id,
      uid: data['uid'] ?? '',
      name: data['name'] ?? '',
      dosage: data['dosage'] ?? '',
      time: data['time'] ?? '',
      frequency: data['frequency'] ?? 'Daily',
      taken: data['taken'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'dosage': dosage,
        'time': time,
        'frequency': frequency,
        'taken': taken,
        'createdAt': FieldValue.serverTimestamp(),
      };

  Medicine copyWith({bool? taken}) => Medicine(
        id: id,
        uid: uid,
        name: name,
        dosage: dosage,
        time: time,
        frequency: frequency,
        taken: taken ?? this.taken,
        createdAt: createdAt,
      );
}
