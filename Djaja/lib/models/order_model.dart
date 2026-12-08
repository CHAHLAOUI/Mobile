import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id; // This is the Firestore Document ID
  final String articleId;
  final String buyerId;
  final String farmerId;
  final DateTime createdAt;
  final String status;

  OrderModel({
    required this.id,
    required this.articleId,
    required this.buyerId,
    required this.farmerId,
    required this.createdAt,
    required this.status,
  });

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return OrderModel(
      id: doc.id,
      articleId: data['articleId'] ?? 'N/A',
      buyerId: data['buyerId'] ?? 'N/A',
      farmerId: data['farmerId'] ?? 'N/A',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      status: data['status'] ?? 'unknown',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'articleId': articleId,
      'buyerId': buyerId,
      'farmerId': farmerId,
      'createdAt': Timestamp.fromDate(createdAt),
      'status': status,
    };
  }
}