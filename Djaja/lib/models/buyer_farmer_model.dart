

import 'package:cloud_firestore/cloud_firestore.dart';

class Purchase {
  final String id;
  final double weight;
  final int chickenCount;
  final DateTime timestamp;

  Purchase({
    required this.id,
    required this.weight,
    required this.chickenCount,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'weight': weight,
      'chickenCount': chickenCount,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  factory Purchase.fromMap(Map<String, dynamic> map) {
    return Purchase(
      id: map['id'] ?? '',
      weight: (map['weight'] ?? 0.0).toDouble(),
      chickenCount: map['chickenCount'] ?? 0,
      timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Purchase copyWith({
    String? id,
    double? weight,
    int? chickenCount,
    DateTime? timestamp,
  }) {
    return Purchase(
      id: id ?? this.id,
      weight: weight ?? this.weight,
      chickenCount: chickenCount ?? this.chickenCount,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  String toString() {
    return 'Purchase(id: $id, weight: $weight, chickenCount: $chickenCount, timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Purchase &&
        other.id == id &&
        other.weight == weight &&
        other.chickenCount == chickenCount &&
        other.timestamp == timestamp;
  }

  @override
  int get hashCode {
    return id.hashCode ^ weight.hashCode ^ chickenCount.hashCode ^ timestamp.hashCode;
  }
}

class Buyer {
  final String id;
  final String name;
  final String phone;
  final List<Purchase> purchases;
  final DateTime? createdAt;

  Buyer({
    required this.id,
    required this.name,
    required this.phone,
    required this.purchases,
    this.createdAt,
  });

  // Calculated properties
  double get totalWeight {
    return purchases.fold(0.0, (sum, purchase) => sum + purchase.weight);
  }

  int get totalChickens {
    return purchases.fold(0, (sum, purchase) => sum + purchase.chickenCount);
  }

  int get totalPurchases {
    return purchases.length;
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'purchases': purchases.map((purchase) => purchase.toMap()).toList(),
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
    };
  }

  factory Buyer.fromMap(Map<String, dynamic> map, String documentId) {
    return Buyer(
      id: documentId,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      purchases: (map['purchases'] as List<dynamic>?)
              ?.map((purchaseMap) => Purchase.fromMap(purchaseMap as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Buyer copyWith({
    String? id,
    String? name,
    String? phone,
    List<Purchase>? purchases,
    DateTime? createdAt,
  }) {
    return Buyer(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      purchases: purchases ?? this.purchases,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'Buyer(id: $id, name: $name, phone: $phone, totalWeight: $totalWeight, totalChickens: $totalChickens, purchases: ${purchases.length})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Buyer &&
        other.id == id &&
        other.name == name &&
        other.phone == phone &&
        _listEquals(other.purchases, purchases) &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        phone.hashCode ^
        purchases.hashCode ^
        createdAt.hashCode;
  }

  // Helper method for list comparison
  bool _listEquals<T>(List<T>? a, List<T>? b) {
    if (a == null) return b == null;
    if (b == null || a.length != b.length) return false;
    if (identical(a, b)) return true;
    for (int index = 0; index < a.length; index += 1) {
      if (a[index] != b[index]) return false;
    }
    return true;
  }
}
// import 'package:cloud_firestore/cloud_firestore.dart';

// class Buyer {
//   final String id;
//   final String name;
//   final String phone;
//   final double totalWeight;
//   final int totalChickens;
//   final List<Purchase> purchases;
//   final DateTime createdAt;
//   final DateTime updatedAt;

//   Buyer({
//     required this.id,
//     required this.name,
//     this.phone = '',
//     required this.totalWeight,
//     required this.totalChickens,
//     required this.purchases,
//     required this.createdAt,
//     required this.updatedAt, String? farmId,
//   });

//   // Factory constructor pour créer un Buyer depuis Firestore
//   factory Buyer.fromFirestore(DocumentSnapshot doc) {
//     final data = doc.data() as Map<String, dynamic>;
//     return Buyer(
//       id: doc.id,
//       name: data['name'] ?? '',
//       phone: data['phone'] ?? '',
//       totalWeight: (data['totalWeight'] ?? 0.0).toDouble(),
//       totalChickens: data['totalChickens'] ?? 0,
//       purchases: (data['purchases'] as List<dynamic>?)
//               ?.map((p) => Purchase.fromMap(p))
//               .toList() ??
//           [],
//       createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
//       updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
//     );
//   }

//   // Convertir en Map pour Firestore
//   Map<String, dynamic> toFirestore() {
//     return {
//       'name': name,
//       'phone': phone,
//       'totalWeight': totalWeight,
//       'totalChickens': totalChickens,
//       'purchases': purchases.map((p) => p.toMap()).toList(),
//       'createdAt': Timestamp.fromDate(createdAt),
//       'updatedAt': Timestamp.fromDate(updatedAt),
//     };
//   }

//   // CopyWith pour créer une nouvelle instance modifiée
//   Buyer copyWith({
//     String? id,
//     String? name,
//     String? phone,
//     double? totalWeight,
//     int? totalChickens,
//     List<Purchase>? purchases,
//     DateTime? createdAt,
//     DateTime? updatedAt,
//   }) {
//     return Buyer(
//       id: id ?? this.id,
//       name: name ?? this.name,
//       phone: phone ?? this.phone,
//       totalWeight: totalWeight ?? this.totalWeight,
//       totalChickens: totalChickens ?? this.totalChickens,
//       purchases: purchases ?? this.purchases,
//       createdAt: createdAt ?? this.createdAt,
//       updatedAt: updatedAt ?? this.updatedAt,
//     );
//   }

//   // Calculer les totaux basés sur les purchases
//   Buyer calculateTotals() {
//     final newTotalWeight = purchases.fold(0.0, (sum, p) => sum + p.weight);
//     final newTotalChickens = purchases.fold(0, (sum, p) => sum + p.chickenCount);
    
//     return copyWith(
//       totalWeight: newTotalWeight,
//       totalChickens: newTotalChickens,
//       updatedAt: DateTime.now(),
//     );
//   }
// }


// // models/purchase.dart
// // import 'package:cloud_firestore/cloud_firestore.dart';

// class Purchase {
//   final String id;
//   final double weight;
//   final int chickenCount;
//   final DateTime purchaseDate;

//   Purchase({
//     required this.id,
//     required this.weight,
//     required this.chickenCount,
//     required this.purchaseDate,
//   });

//   factory Purchase.fromMap(Map<String, dynamic> map) {
//     return Purchase(
//       id: map['id'] ?? '',
//       weight: (map['weight'] ?? 0.0).toDouble(),
//       chickenCount: map['chickenCount'] ?? 0,
//       purchaseDate: (map['purchaseDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
//     );
//   }

//   Map<String, dynamic> toMap() {
//     return {
//       'id': id,
//       'weight': weight,
//       'chickenCount': chickenCount,
//       'purchaseDate': Timestamp.fromDate(purchaseDate),
//     };
//   }

//   Purchase copyWith({
//     String? id,
//     double? weight,
//     int? chickenCount,
//     DateTime? purchaseDate,
//   }) {
//     return Purchase(
//       id: id ?? this.id,
//       weight: weight ?? this.weight,
//       chickenCount: chickenCount ?? this.chickenCount,
//       purchaseDate: purchaseDate ?? this.purchaseDate,
//     );
//   }
// }
