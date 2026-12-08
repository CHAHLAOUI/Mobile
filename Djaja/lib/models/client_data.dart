import 'package:cloud_firestore/cloud_firestore.dart';

class ClientData {
  final String id;
  final String name;
  final String phone;
  final String city;
  final String? email;
  final DateTime lastVisit;
  final int totalOrders;
  final DateTime createdAt;
  final DateTime updatedAt;

  ClientData({
    required this.id,
    required this.name,
    required this.phone,
    required this.city,
    this.email,
    required this.lastVisit,
    this.totalOrders = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'phone': phone,
      'city': city,
      'email': email,
      'lastVisit': Timestamp.fromDate(lastVisit),
      'totalOrders': totalOrders,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Create from Firestore document
  factory ClientData.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ClientData(
      id: doc.id,
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      city: data['city'] ?? '',
      email: data['email'],
      lastVisit: (data['lastVisit'] as Timestamp?)?.toDate() ?? DateTime.now(),
      totalOrders: data['totalOrders'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Create a copy with updated fields
  ClientData copyWith({
    String? id,
    String? name,
    String? phone,
    String? city,
    String? email,
    DateTime? lastVisit,
    int? totalOrders,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ClientData(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      email: email ?? this.email,
      lastVisit: lastVisit ?? this.lastVisit,
      totalOrders: totalOrders ?? this.totalOrders,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'ClientData(id: $id, name: $name, phone: $phone, city: $city)';
  }
}
