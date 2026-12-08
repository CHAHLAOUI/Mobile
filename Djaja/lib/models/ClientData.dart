// import 'package:cloud_firestore/cloud_firestore.dart';

// class ClientData {
//   final String id;
//   final String name;
//   final String phone;
//   final String city;
//   final DateTime lastVisit;
//   final int totalOrders;
//   final String? profileImage;

//   ClientData({
//     required this.id,
//     required this.name,
//     required this.phone,
//     required this.city,
//     required this.lastVisit,
//     required this.totalOrders,
//     this.profileImage,
//   });

//   // Convert to Map for Firestore
//   Map<String, dynamic> toFirestore() {
//     return {
//       'id': id,
//       'name': name,
//       'phone': phone,
//       'city': city,
//       'lastVisit': Timestamp.fromDate(lastVisit),
//       'totalOrders': totalOrders,
//       'profileImage': profileImage,
//     };
//   }

//   // Create from Firestore document
//   factory ClientData.fromFirestore(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
//     Map<String, dynamic> data = doc.data();
    
//     return ClientData(
//       id: data['id'] ?? doc.id,
//       name: data['name'] ?? 'عميل غير محدد',
//       phone: data['phone'] ?? '',
//       city: data['city'] ?? '',
//       lastVisit: data['lastVisit'] != null 
//           ? (data['lastVisit'] as Timestamp).toDate()
//           : DateTime.now(),
//       totalOrders: data['totalOrders'] ?? 0,
//       profileImage: data['profileImage'],
//     );
//   }

//   // Copy with method for updates
//   ClientData copyWith({
//     String? id,
//     String? name,
//     String? phone,
//     String? city,
//     DateTime? lastVisit,
//     int? totalOrders,
//     String? profileImage,
//   }) {
//     return ClientData(
//       id: id ?? this.id,
//       name: name ?? this.name,
//       phone: phone ?? this.phone,
//       city: city ?? this.city,
//       lastVisit: lastVisit ?? this.lastVisit,
//       totalOrders: totalOrders ?? this.totalOrders,
//       profileImage: profileImage ?? this.profileImage,
//     );
//   }

//   @override
//   String toString() {
//     return 'ClientData(id: $id, name: $name, phone: $phone, city: $city)';
//   }

//   @override
//   bool operator ==(Object other) {
//     if (identical(this, other)) return true;
//     return other is ClientData && other.id == id;
//   }

//   @override
//   int get hashCode => id.hashCode;
// }
