import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { buyer, farmer, admin }

class UserModel {
  final String id;
  final String firstName;
  final String lastName;
  final UserRole role;
  final String phoneNumber;
  final String? profileImageUrl;
  final String? fcmToken;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.role,
    required this.phoneNumber,
    this.profileImageUrl,
    this.fcmToken,
    required this.createdAt,
    required this.updatedAt,
  });

  String get fullName => '$firstName $lastName';
  bool get isBuyer => role == UserRole.buyer;
  bool get isFarmer => role == UserRole.farmer;
  bool get isAdmin => role == UserRole.admin;

  // تحويل إلى مستند Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'role': role.toString().split('.').last,
      'phoneNumber': phoneNumber,
      'profileImageUrl': profileImageUrl,
      'fcmToken': fcmToken,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // إنشاء من مستند Firestore
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      firstName: data['firstName'] ?? '',
      lastName: data['lastName'] ?? '',
      role: _parseRole(data['role']),
      phoneNumber: data['phoneNumber'] ?? '',
      profileImageUrl: data['profileImageUrl'],
      fcmToken: data['fcmToken'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // إنشاء من Map (للتوافقية)
  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      id: id,
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
      role: _parseRole(map['role']),
      phoneNumber: map['phoneNumber'] ?? '',
      profileImageUrl: map['profileImageUrl'],
      fcmToken: map['fcmToken'],
      createdAt: _timestampToDateTime(map['createdAt']),
      updatedAt: _timestampToDateTime(map['updatedAt']),
    );
  }

  // تحويل Timestamp إلى DateTime
  static DateTime _timestampToDateTime(dynamic timestamp) {
    if (timestamp is Timestamp) {
      return timestamp.toDate();
    }
    return DateTime.now();
  }

  static UserRole _parseRole(String? roleString) {
    switch (roleString) {
      case 'buyer':
        return UserRole.buyer;
      case 'farmer':
        return UserRole.farmer;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.buyer;
    }
  }

  // نسخة مع تعديلات (copyWith)
  UserModel copyWith({
    String? id,
    String? firstName,
    String? lastName,
    UserRole? role,
    String? phoneNumber,
    String? profileImageUrl,
    String? fcmToken,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      role: role ?? this.role,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      fcmToken: fcmToken ?? this.fcmToken,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // تحويل إلى Map (للتوافقية)
  Map<String, dynamic> toMap() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'role': role.toString().split('.').last,
      'phoneNumber': phoneNumber,
      'profileImageUrl': profileImageUrl,
      'fcmToken': fcmToken,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // تحويل إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'role': role.toString().split('.').last,
      'phoneNumber': phoneNumber,
      'profileImageUrl': profileImageUrl,
      'fcmToken': fcmToken,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}


// import 'package:cloud_firestore/cloud_firestore.dart';

// enum UserRole { buyer, farmer }

// class UserModel {
//   final String id;
//   final String firstName;
//   final String lastName;
//   final UserRole role;
//   final String phoneNumber;
//   final String? profileImageUrl;
//   final DateTime createdAt;
//   final DateTime updatedAt;

//   UserModel({
//     required this.id,
//     required this.firstName,
//     required this.lastName,
//     required this.role,
//     required this.phoneNumber,
//     this.profileImageUrl,
//     required this.createdAt,
//     required this.updatedAt,
//   });

//   String get fullName => '$firstName $lastName';
//   bool get isBuyer => role == UserRole.buyer;
//   bool get isFarmer => role == UserRole.farmer;

//   // Convert to Firestore document
//   Map<String, dynamic> toFirestore() {
//     return {
//       'firstName': firstName,
//       'lastName': lastName,
//       'role': role.toString().split('.').last,
//       'phoneNumber': phoneNumber,
//       'profileImageUrl': profileImageUrl,
//       'createdAt': Timestamp.fromDate(createdAt),
//       'updatedAt': Timestamp.fromDate(updatedAt),
//     };
//   }

//   // Create from Firestore document
//   factory UserModel.fromFirestore(DocumentSnapshot doc) {
//     final data = doc.data() as Map<String, dynamic>;
//     return UserModel(
//       id: doc.id,
//       firstName: data['firstName'] ?? '',
//       lastName: data['lastName'] ?? '',
//       role: _parseRole(data['role']),
//       phoneNumber: data['phoneNumber'] ?? '',
//       profileImageUrl: data['profileImageUrl'],
//       createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
//       updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
//     );
//   }

//   // Create from Map (for compatibility)
//   factory UserModel.fromMap(Map<String, dynamic> map, String id) {
//     return UserModel(
//       id: id,
//       firstName: map['firstName'] ?? '',
//       lastName: map['lastName'] ?? '',
//       role: _parseRole(map['role']),
//       phoneNumber: map['phoneNumber'] ?? '',
//       profileImageUrl: map['profileImageUrl'],
//       createdAt: _timestampToDateTime(map['createdAt']),
//       updatedAt: _timestampToDateTime(map['updatedAt']),
//     );
//   }

//   // Helper method to convert timestamp
//   static DateTime _timestampToDateTime(dynamic timestamp) {
//     if (timestamp is Timestamp) {
//       return timestamp.toDate();
//     }
//     return DateTime.now();
//   }

//   static UserRole _parseRole(String? roleString) {
//     switch (roleString) {
//       case 'buyer':
//         return UserRole.buyer;
//       case 'farmer':
//         return UserRole.farmer;
//       default:
//         return UserRole.buyer;
//     }
//   }

//   // Create a copy with updated fields
//   UserModel copyWith({
//     String? id,
//     String? firstName,
//     String? lastName,
//     UserRole? role,
//     String? phoneNumber,
//     String? profileImageUrl,
//     DateTime? createdAt,
//     DateTime? updatedAt,
//   }) {
//     return UserModel(
//       id: id ?? this.id,
//       firstName: firstName ?? this.firstName,
//       lastName: lastName ?? this.lastName,
//       role: role ?? this.role,
//       phoneNumber: phoneNumber ?? this.phoneNumber,
//       profileImageUrl: profileImageUrl ?? this.profileImageUrl,
//       createdAt: createdAt ?? this.createdAt,
//       updatedAt: updatedAt ?? this.updatedAt,
//     );
//   }

//   // Convert to Map (for compatibility)
//   Map<String, dynamic> toMap() {
//     return {
//       'firstName': firstName,
//       'lastName': lastName,
//       'role': role.toString().split('.').last,
//       'phoneNumber': phoneNumber,
//       'profileImageUrl': profileImageUrl,
//       'createdAt': Timestamp.fromDate(createdAt),
//       'updatedAt': Timestamp.fromDate(updatedAt),
//     };
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'firstName': firstName,
//       'lastName': lastName,
//       'role': role.toString().split('.').last,
//       'phoneNumber': phoneNumber,
//       'profileImageUrl': profileImageUrl,
//       'createdAt': createdAt.toIso8601String(),
//       'updatedAt': updatedAt.toIso8601String(),
//     };
//   }
// }


//     required this.phoneNumber,
//     this.profileImageUrl,
//     required this.createdAt,
//     required this.updatedAt,
//   });

//   String get fullName => '$firstName $lastName';
//   bool get isBuyer => role == UserRole.buyer;
//   bool get isFarmer => role == UserRole.farmer;

//   // Convert to Firestore document
//   Map<String, dynamic> toFirestore() {
//     return {
//       'firstName': firstName,
//       'lastName': lastName,
//       'role': role.toString().split('.').last,
//       'phoneNumber': phoneNumber,
//       'profileImageUrl': profileImageUrl,
//       'createdAt': Timestamp.fromDate(createdAt),
//       'updatedAt': Timestamp.fromDate(updatedAt),
//     };
//   }

//   // Create from Firestore document
//   factory UserModel.fromFirestore(DocumentSnapshot doc) {
//     final data = doc.data() as Map<String, dynamic>;
//     return UserModel(
//       id: doc.id,
//       firstName: data['firstName'] ?? '',
//       lastName: data['lastName'] ?? '',
//       role: _parseRole(data['role']),
//       phoneNumber: data['phoneNumber'] ?? '',
//       profileImageUrl: data['profileImageUrl'],
//       createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
//       updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
//     );
//   }

//   static UserRole _parseRole(String? roleString) {
//     switch (roleString) {
//       case 'buyer':
//         return UserRole.buyer;
//       case 'farmer':
//         return UserRole.farmer;
//       default:
//         return UserRole.buyer;
//     }
//   }

//   // Create a copy with updated fields
//   UserModel copyWith({
//     String? id,
//     String? firstName,
//     String? lastName,
//     UserRole? role,
//     String? phoneNumber,
//     String? profileImageUrl,
//     DateTime? createdAt,
//     DateTime? updatedAt,
//   }) {
//     return UserModel(
//       id: id ?? this.id,
//       firstName: firstName ?? this.firstName,
//       lastName: lastName ?? this.lastName,
//       role: role ?? this.role,
//       phoneNumber: phoneNumber ?? this.phoneNumber,
//       profileImageUrl: profileImageUrl ?? this.profileImageUrl,
//       createdAt: createdAt ?? this.createdAt,
//       updatedAt: updatedAt ?? this.updatedAt,
//     );
//   }

//   // static fromJson(Map<String, dynamic> data, String id) {}

//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'firstName': firstName,
//       'lastName': lastName,
//       'role': role.toString().split('.').last,
//       'phoneNumber': phoneNumber,
//       'profileImageUrl': profileImageUrl,
//       'createdAt': createdAt.toIso8601String(),
//       'updatedAt': updatedAt.toIso8601String(),
//     };
//   }
// }
















// // // import 'package:cloud_firestore/cloud_firestore.dart';

// // import 'package:cloud_firestore/cloud_firestore.dart';

// // class UserModel {
// //   final String id;
// //   final String firstName;
// //   final String lastName;
// //   final String phoneNumber;
// //   final String role;
// //   final DateTime createdAt;
// //   final String? profileImageUrl;

// //   UserModel({
// //     required this.id,
// //     required this.firstName,
// //     required this.lastName,
// //     required this.phoneNumber,
// //     required this.role,
// //     required this.createdAt,
// //     this.profileImageUrl,
// //   });

// //   // Getter pour le nom complet
// //   String get fullName => '$firstName $lastName';

// //   // Factory pour créer un UserModel depuis un document Firestore
// //   factory UserModel.fromFirestore(DocumentSnapshot doc) {
// //     final data = doc.data() as Map<String, dynamic>;
// //     return UserModel(
// //       id: doc.id,
// //       firstName: data['firstName'] ?? '',
// //       lastName: data['lastName'] ?? '',
// //       phoneNumber: data['phoneNumber'] ?? '',
// //       role: data['role'] ?? 'user',
// //       createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
// //       profileImageUrl: data['profileImageUrl'],
// //     );
// //   }

// //   // Conversion d'une Map (par exemple, lors de l'initialisation depuis une Map manuelle)
// //   factory UserModel.fromMap(Map<String, dynamic> map, String id) {
// //     return UserModel(
// //       id: id,
// //       firstName: map['firstName'] ?? '',
// //       lastName: map['lastName'] ?? '',
// //       phoneNumber: map['phoneNumber'] ?? '',
// //       role: map['role'] ?? 'user',
// //       createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
// //       profileImageUrl: map['profileImageUrl'],
// //     );
// //   }

// //   // Conversion UserModel en Map (pour Firestore)
// //   Map<String, dynamic> toFirestore() {
// //     return {
// //       'firstName': firstName,
// //       'lastName': lastName,
// //       'phoneNumber': phoneNumber,
// //       'role': role,
// //       'createdAt': Timestamp.fromDate(createdAt),
// //       'profileImageUrl': profileImageUrl,
// //     };
// //   }

// //   // Copie du modèle avec des valeurs modifiées
// //   UserModel copyWith({
// //     String? id,
// //     String? firstName,
// //     String? lastName,
// //     String? phoneNumber,
// //     String? role,
// //     DateTime? createdAt,
// //     String? profileImageUrl,
// //   }) {
// //     return UserModel(
// //       id: id ?? this.id,
// //       firstName: firstName ?? this.firstName,
// //       lastName: lastName ?? this.lastName,
// //       phoneNumber: phoneNumber ?? this.phoneNumber,
// //       role: role ?? this.role,
// //       createdAt: createdAt ?? this.createdAt,
// //       profileImageUrl: profileImageUrl ?? this.profileImageUrl,
// //     );
// //   }

// //   static fromJson(Map<String, dynamic> data, String id) {}

// //   Map<String, dynamic> toJson() {
// //     return {
// //       'id': id,
// //       'firstName': firstName,
// //       'lastName': lastName,
// //       'phoneNumber': phoneNumber,
// //       'role': role,
// //       'createdAt': createdAt.toIso8601String(),
// //       'profileImageUrl': profileImageUrl,
// //     };
// //   }
// // }



// // import 'package:cloud_firestore/cloud_firestore.dart';

// // class UserModel
// // {
// //   final String? id;
// //   final String firstName;
// //   final String lastName;
// //   final String phoneNumber;
// //   final String role;
// //   final DateTime? createdAt;
// //   final String? profileImageUrl;

// //   UserModel({
// //     this.id,
// //     required this.firstName,
// //     required this.lastName,
// //     required this.phoneNumber,
// //     required this.role,
// //     this.createdAt,
// //     this.profileImageUrl,
// //   });

// //   factory UserModel.fromMap(Map<String, dynamic> map, String id) {
// //     return UserModel(
// //       id: id,
// //       firstName: map['firstName'] ?? '',
// //       lastName: map['lastName'] ?? '',
// //       phoneNumber: map['phoneNumber'] ?? '',
// //       role: map['role'] ?? '',
// //       createdAt: map['createdAt'] != null
// //           ? (map['createdAt'] as Timestamp).toDate()
// //           : null,
// //       profileImageUrl: map['profileImageUrl'],
// //     );
// //   }

// //   Map<String, dynamic> toMap() {
// //     return {
// //       'firstName': firstName,
// //       'lastName': lastName,
// //       'phoneNumber': phoneNumber,
// //       'role': role,
// //       'createdAt': createdAt,
// //       'profileImageUrl': profileImageUrl,
// //     };
// //   }

// //   UserModel copyWith({
// //     String? id,
// //     String? firstName,
// //     String? lastName,
// //     String? phoneNumber,
// //     String? role,
// //     DateTime? createdAt,
// //     String? profileImageUrl,
// //   }) {
// //     return UserModel(
// //       id: id ?? this.id,
// //       firstName: firstName ?? this.firstName,
// //       lastName: lastName ?? this.lastName,
// //       phoneNumber: phoneNumber ?? this.phoneNumber,
// //       role: role ?? this.role,
// //       createdAt: createdAt ?? this.createdAt,
// //       profileImageUrl: profileImageUrl ?? this.profileImageUrl,
// //     );
// //   }

// //   static fromFirestore(QueryDocumentSnapshot<Object?> doc) {}
// // }