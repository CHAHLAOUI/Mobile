import 'package:cloud_firestore/cloud_firestore.dart';

class DayRecord {
  final String id;
  final String farmId;
  final DateTime date;
  final int age;
  final double foodKg;
  final int dead;
  final String medicine;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  DayRecord({
    required this.id,
    required this.farmId,
    required this.date,
    required this.age,
    required this.foodKg,
    required this.dead,
    required this.medicine,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DayRecord.fromDoc(DocumentSnapshot doc) {
    final map = doc.data() as Map<String, dynamic>;
    return DayRecord(
      id: doc.id,
      farmId: map['farmId'] as String,
      date: (map['date'] is Timestamp)
          ? (map['date'] as Timestamp).toDate()
          : DateTime.parse(map['date']),
      age: map['age'] as int,
      foodKg: (map['foodKg'] as num).toDouble(),
      dead: map['dead'] as int,
      medicine: map['medicine'] ?? '',
      notes: map['notes'] ?? '',
      createdAt: (map['createdAt'] is Timestamp)
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.parse(map['createdAt']),
      updatedAt: (map['updatedAt'] is Timestamp)
          ? (map['updatedAt'] as Timestamp).toDate()
          : DateTime.parse(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'farmId': farmId,
      'date': Timestamp.fromDate(date),
      'age': age,
      'foodKg': foodKg,
      'dead': dead,
      'medicine': medicine,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  DayRecord copyWith({
    String? id,
    String? farmId,
    DateTime? date,
    int? age,
    double? foodKg,
    int? dead,
    String? medicine,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DayRecord(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      date: date ?? this.date,
      age: age ?? this.age,
      foodKg: foodKg ?? this.foodKg,
      dead: dead ?? this.dead,
      medicine: medicine ?? this.medicine,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
