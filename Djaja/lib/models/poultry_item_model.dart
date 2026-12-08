import 'package:cloud_firestore/cloud_firestore.dart';

class PoultryItemModel {
  final String id;               // 🔑 Firestore document ID
  final String itemId;          // Optional: unique article ID in data
  final String name;
  final String ville;
  final String stock;
  final String price;
  final String? description;
  final double? latitude;
  final double? longitude;
  final String? farmName;
  final double? distance;
  final String? phoneNumber;
  final String? imageUrl;
  final String? userFullName;
  final String? farmerId;

  PoultryItemModel({
    required this.id,
    required this.itemId,
    required this.name,
    required this.ville,
    required this.stock,
    required this.price,
    this.description,
    this.latitude,
    this.longitude,
    this.farmName,
    this.distance,
    this.phoneNumber,
    this.imageUrl,
    this.userFullName,
    this.farmerId,
  });

  /// ✅ Factory pour créer à partir d’un document Firestore
  factory PoultryItemModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return PoultryItemModel(
      id: doc.id,
      itemId: data['itemId'] ?? '',
      name: data['name'] ?? '',
      ville: data['ville'] ?? '',
      stock: data['stock'] ?? '',
      price: data['price'] ?? '',
      description: data['description'],
      latitude: data['latitude']?.toDouble(),
      longitude: data['longitude']?.toDouble(),
      farmName: data['farmName'],
      distance: null,
      phoneNumber: data['phoneNumber'],
      imageUrl: data['imageUrl'],
      userFullName: data['userFullName'],
      farmerId: data['farmerId'],
    );
  }

  /// Convertir vers Map (utile pour sauvegarder)
  Map<String, dynamic> toMap() {
    return {
      'itemId': itemId,
      'name': name,
      'ville': ville,
      'stock': stock,
      'price': price,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'farmName': farmName,
      'distance': distance,
      'phoneNumber': phoneNumber,
      'imageUrl': imageUrl,
      'userFullName': userFullName,
      'farmerId': farmerId,
    };
  }

  /// 🔁 Pour mettre à jour certains champs (utile pour distance)
  PoultryItemModel copyWith({
    String? id,
    String? itemId,
    String? name,
    String? ville,
    String? stock,
    String? price,
    String? description,
    double? latitude,
    double? longitude,
    String? farmName,
    double? distance,
    String? phoneNumber,
    String? imageUrl,
    String? userFullName,
    String? farmerId,
  }) {
    return PoultryItemModel(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      name: name ?? this.name,
      ville: ville ?? this.ville,
      stock: stock ?? this.stock,
      price: price ?? this.price,
      description: description ?? this.description,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      farmName: farmName ?? this.farmName,
      distance: distance ?? this.distance,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      imageUrl: imageUrl ?? this.imageUrl,
      userFullName: userFullName ?? this.userFullName,
      farmerId: farmerId ?? this.farmerId,
    );
  }
}
