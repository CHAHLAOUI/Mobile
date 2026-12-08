// import 'package:cloud_firestore/cloud_firestore.dart';

// class GestionTableModel {
//   final String id;
//   final DateTime date;
//   final int age;
//   final double foodKg;
//   final int dead;
//   final String medicine;
//   final String farmId; // Référence vers Farms
//   final DateTime createdAt;

//   GestionTableModel({
//     required this.id,
//     required this.date,
//     required this.age,
//     required this.foodKg,
//     required this.dead,
//     required this.medicine,
//     required this.farmId,
//     required this.createdAt,
//   });

//   Map<String, dynamic> toFirestore() {
//     return {
//       'date': Timestamp.fromDate(date),
//       'age': age,
//       'foodKg': foodKg,
//       'dead': dead,
//       'medicine': medicine,
//       'farmId': farmId,
//       'createdAt': Timestamp.fromDate(createdAt),
//     };
//   }

//   factory GestionTableModel.fromFirestore(DocumentSnapshot doc) {
//     final data = doc.data() as Map<String, dynamic>;
//     return GestionTableModel(
//       id: doc.id,
//       date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
//       age: data['age'] ?? 0,
//       foodKg: (data['foodKg'] ?? 0).toDouble(),
//       dead: data['dead'] ?? 0,
//       medicine: data['medicine'] ?? '',
//       farmId: data['farmId'] ?? '',
//       createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
//     );
//   }

//   GestionTableModel copyWith({
//     String? id,
//     DateTime? date,
//     int? age,
//     double? foodKg,
//     int? dead,
//     String? medicine,
//     String? farmId,
//     DateTime? createdAt,
//   }) {
//     return GestionTableModel(
//       id: id ?? this.id,
//       date: date ?? this.date,
//       age: age ?? this.age,
//       foodKg: foodKg ?? this.foodKg,
//       dead: dead ?? this.dead,
//       medicine: medicine ?? this.medicine,
//       farmId: farmId ?? this.farmId,
//       createdAt: createdAt ?? this.createdAt,
//     );
//   }
// }
