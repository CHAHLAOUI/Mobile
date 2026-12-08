// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import '../models/order_model.dart';

// class OrderViewModel extends ChangeNotifier {
//   final FirebaseFirestore _db = FirebaseFirestore.instance;
//   final String _collection = 'orders';

//   /// 🔸 Créer une commande
//   Future<void> createOrder(OrderModel order) async {
//     final docRef = _db.collection(_collection).doc();
//     final orderWithId = order.copyWith(id: docRef.id); // assure l'ID est inclus
//     await docRef.set(orderWithId.toMap());
//   }
//   // Méthode pour placer une commande
//   Future<void> placeOrder(OrderModel order) async {
//     // Générer un nouvel id pour l'order
//     final docRef = _db.collection('orders').doc();
//     order = order.copyWith(id: docRef.id);

//     await docRef.set(order.toMap());
//     notifyListeners();
//   }
//   /// 🔸 Récupérer toutes les commandes d'un buyer
//   Stream<List<OrderModel>> getOrdersForBuyer(String buyerId) {
//     return _db
//         .collection(_collection)
//         .where('buyerId', isEqualTo: buyerId)
//         .orderBy('createdAt', descending: true)
//         .snapshots()
//         .map((snapshot) =>
//             snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList());
//   }

//   /// 🔸 Récupérer toutes les commandes reçues par un farmer
//   Stream<List<OrderModel>> getOrdersForFarmer(String farmerId) {
//     return _db
//         .collection(_collection)
//         .where('farmerId', isEqualTo: farmerId)
//         .orderBy('createdAt', descending: true)
//         .snapshots()
//         .map((snapshot) =>
//             snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList());
//   }

//   /// 🔸 Mettre à jour le statut d'une commande
//   Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
//     await _db.collection(_collection).doc(orderId).update({
//       'status': status.name,
//     });
//   }

//   /// 🔸 Supprimer une commande (optionnel)
//   Future<void> deleteOrder(String orderId) async {
//     await _db.collection(_collection).doc(orderId).delete();
//   }
// }
