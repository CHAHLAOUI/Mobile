



// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:djaj/models/buyer_farmer_model.dart';

// class BuyerService {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   // Get collection reference for buyers within a specific farm and day
//   CollectionReference _getBuyersCollection(String farmId, String dayRecordId) {
//     return _firestore
//         .collection('farms')
//         .doc(farmId)
//         .collection('dayRecords')
//         .doc(dayRecordId)
//         .collection('buyers');
//   }

//   // Get all buyers for a specific farm and day
//   Future<List<Buyer>> getAllBuyers(String farmId, String dayRecordId) async {
//     try {
//       final querySnapshot = await _getBuyersCollection(farmId, dayRecordId)
//           .orderBy('createdAt', descending: true)
//           .get();
      
//       return querySnapshot.docs
//           .map((doc) => Buyer.fromMap(doc.data() as Map<String, dynamic>, doc.id))
//           .toList();
//     } catch (e) {
//       throw Exception('خطأ في جلب المشترين: $e');
//     }
//   }

//   // Get buyers stream for real-time updates
//   Stream<List<Buyer>> getBuyersStream(String farmId, String dayRecordId) {
//     return _getBuyersCollection(farmId, dayRecordId)
//         .orderBy('createdAt', descending: true)
//         .snapshots()
//         .map((snapshot) {
//       return snapshot.docs
//           .map((doc) => Buyer.fromMap(doc.data() as Map<String, dynamic>, doc.id))
//           .toList();
//     });
//   }

//   // Add a new buyer
//   Future<String> addBuyer({
//     required String farmId,
//     required String dayRecordId,
//     required String name,
//     String phone = '',
//   }) async {
//     try {
//       if (name.trim().isEmpty) {
//         throw Exception('اسم المشتري مطلوب');
//       }

//       // Check if buyer with same name already exists
//       final existingBuyers = await _getBuyersCollection(farmId, dayRecordId)
//           .where('name', isEqualTo: name.trim())
//           .get();

//       if (existingBuyers.docs.isNotEmpty) {
//         throw Exception('مشتري بنفس الاسم موجود بالفعل');
//       }

//       final buyer = Buyer(
//         id: '', // Will be set by Firestore
//         name: name.trim(),
//         phone: phone.trim(),
//         purchases: [],
//         createdAt: DateTime.now(),
//       );

//       final docRef = await _getBuyersCollection(farmId, dayRecordId)
//           .add(buyer.toMap());
      
//       return docRef.id;
//     } catch (e) {
//       throw Exception('خطأ في إضافة المشتري: $e');
//     }
//   }

//   // Update buyer information
//   Future<void> updateBuyer(String farmId, String dayRecordId, Buyer buyer) async {
//     try {
//       if (buyer.name.trim().isEmpty) {
//         throw Exception('اسم المشتري مطلوب');
//       }

//       await _getBuyersCollection(farmId, dayRecordId)
//           .doc(buyer.id)
//           .update({
//         'name': buyer.name.trim(),
//         'phone': buyer.phone.trim(),
//         'updatedAt': Timestamp.fromDate(DateTime.now()),
//       });
//     } catch (e) {
//       throw Exception('خطأ في تحديث المشتري: $e');
//     }
//   }

//   // Delete buyer
//   Future<void> deleteBuyer(String farmId, String dayRecordId, String buyerId) async {
//     try {
//       await _getBuyersCollection(farmId, dayRecordId)
//           .doc(buyerId)
//           .delete();
//     } catch (e) {
//       throw Exception('خطأ في حذف المشتري: $e');
//     }
//   }

//   // Add purchase to buyer
//   Future<String> addPurchaseToBuyer({
//     required String farmId,
//     required String dayRecordId,
//     required String buyerId,
//     required double weight,
//     required int chickenCount,
//   }) async {
//     try {
//       if (weight <= 0) {
//         throw Exception('الوزن يجب أن يكون أكبر من صفر');
//       }
//       if (chickenCount <= 0) {
//         throw Exception('عدد الدجاج يجب أن يكون أكبر من صفر');
//       }

//       final docRef = _getBuyersCollection(farmId, dayRecordId).doc(buyerId);
//       final docSnapshot = await docRef.get();
      
//       if (!docSnapshot.exists) {
//         throw Exception('المشتري غير موجود');
//       }

//       final buyer = Buyer.fromMap(
//         docSnapshot.data() as Map<String, dynamic>,
//         docSnapshot.id,
//       );

//       final purchaseId = DateTime.now().millisecondsSinceEpoch.toString();
//       final purchase = Purchase(
//         id: purchaseId,
//         weight: weight,
//         chickenCount: chickenCount,
//         timestamp: DateTime.now(),
//       );

//       buyer.purchases.add(purchase);
      
//       await docRef.update({
//         'purchases': buyer.purchases.map((p) => p.toMap()).toList(),
//         'updatedAt': Timestamp.fromDate(DateTime.now()),
//       });

//       return purchaseId;
//     } catch (e) {
//       throw Exception('خطأ في إضافة الشراء: $e');
//     }
//   }

//   // Remove purchase from buyer
//   Future<void> removePurchaseFromBuyer({
//     required String farmId,
//     required String dayRecordId,
//     required String buyerId,
//     required String purchaseId,
//   }) async {
//     try {
//       final docRef = _getBuyersCollection(farmId, dayRecordId).doc(buyerId);
//       final docSnapshot = await docRef.get();
      
//       if (!docSnapshot.exists) {
//         throw Exception('المشتري غير موجود');
//       }

//       final buyer = Buyer.fromMap(
//         docSnapshot.data() as Map<String, dynamic>,
//         docSnapshot.id,
//       );

//       final initialCount = buyer.purchases.length;
//       buyer.purchases.removeWhere((purchase) => purchase.id == purchaseId);
      
//       if (buyer.purchases.length == initialCount) {
//         throw Exception('الشراء غير موجود');
//       }
      
//       await docRef.update({
//         'purchases': buyer.purchases.map((p) => p.toMap()).toList(),
//         'updatedAt': Timestamp.fromDate(DateTime.now()),
//       });
//     } catch (e) {
//       throw Exception('خطأ في حذف الشراء: $e');
//     }
//   }

//   // Update purchase
//   Future<void> updatePurchase({
//     required String farmId,
//     required String dayRecordId,
//     required String buyerId,
//     required Purchase updatedPurchase,
//   }) async {
//     try {
//       if (updatedPurchase.weight <= 0) {
//         throw Exception('الوزن يجب أن يكون أكبر من صفر');
//       }
//       if (updatedPurchase.chickenCount <= 0) {
//         throw Exception('عدد الدجاج يجب أن يكون أكبر من صفر');
//       }

//       final docRef = _getBuyersCollection(farmId, dayRecordId).doc(buyerId);
//       final docSnapshot = await docRef.get();
      
//       if (!docSnapshot.exists) {
//         throw Exception('المشتري غير موجود');
//       }

//       final buyer = Buyer.fromMap(
//         docSnapshot.data() as Map<String, dynamic>,
//         docSnapshot.id,
//       );

//       // Find and update the specific purchase
//       final index = buyer.purchases.indexWhere((p) => p.id == updatedPurchase.id);
//       if (index == -1) {
//         throw Exception('الشراء غير موجود');
//       }

//       buyer.purchases[index] = updatedPurchase;
      
//       await docRef.update({
//         'purchases': buyer.purchases.map((p) => p.toMap()).toList(),
//         'updatedAt': Timestamp.fromDate(DateTime.now()),
//       });
//     } catch (e) {
//       throw Exception('خطأ في تحديث الشراء: $e');
//     }
//   }

//   // Get buyer by ID
//   Future<Buyer?> getBuyerById(String farmId, String dayRecordId, String buyerId) async {
//     try {
//       final docSnapshot = await _getBuyersCollection(farmId, dayRecordId)
//           .doc(buyerId)
//           .get();

//       if (!docSnapshot.exists) {
//         return null;
//       }

//       return Buyer.fromMap(
//         docSnapshot.data() as Map<String, dynamic>,
//         docSnapshot.id,
//       );
//     } catch (e) {
//       throw Exception('خطأ في جلب المشتري: $e');
//     }
//   }

//   // Get global stats for a specific farm and day
//   Future<Map<String, dynamic>> getGlobalStats(String farmId, String dayRecordId) async {
//     try {
//       final querySnapshot = await _getBuyersCollection(farmId, dayRecordId).get();
//       final buyers = querySnapshot.docs
//           .map((doc) => Buyer.fromMap(doc.data() as Map<String, dynamic>, doc.id))
//           .toList();

//       double totalWeight = 0;
//       int totalChickens = 0;
//       int totalBuyers = buyers.length;
//       int totalPurchases = 0;

//       for (final buyer in buyers) {
//         totalWeight += buyer.totalWeight;
//         totalChickens += buyer.totalChickens;
//         totalPurchases += buyer.purchases.length;
//       }

//       return {
//         'totalBuyers': totalBuyers,
//         'totalWeight': totalWeight,
//         'totalChickens': totalChickens,
//         'totalPurchases': totalPurchases,
//         'averageWeightPerBuyer': totalBuyers > 0 ? totalWeight / totalBuyers : 0.0,
//         'averageChickensPerBuyer': totalBuyers > 0 ? totalChickens / totalBuyers : 0.0,
//       };
//     } catch (e) {
//       throw Exception('خطأ في جلب الإحصائيات: $e');
//     }
//   }

//   // Search buyers by name or phone
//   Future<List<Buyer>> searchBuyers({
//     required String farmId,
//     required String dayRecordId,
//     required String query,
//   }) async {
//     try {
//       if (query.trim().isEmpty) {
//         return getAllBuyers(farmId, dayRecordId);
//       }

//       final querySnapshot = await _getBuyersCollection(farmId, dayRecordId).get();
//       final buyers = querySnapshot.docs
//           .map((doc) => Buyer.fromMap(doc.data() as Map<String, dynamic>, doc.id))
//           .toList();

//       final searchQuery = query.toLowerCase().trim();
//       return buyers.where((buyer) {
//         return buyer.name.toLowerCase().contains(searchQuery) ||
//                buyer.phone.contains(searchQuery);
//       }).toList();
//     } catch (e) {
//       throw Exception('خطأ في البحث عن المشترين: $e');
//     }
//   }

//   // Get buyers with pagination
//   Future<List<Buyer>> getBuyersWithPagination({
//     required String farmId,
//     required String dayRecordId,
//     int limit = 20,
//     DocumentSnapshot? lastDocument,
//   }) async {
//     try {
//       Query query = _getBuyersCollection(farmId, dayRecordId)
//           .orderBy('createdAt', descending: true)
//           .limit(limit);

//       if (lastDocument != null) {
//         query = query.startAfterDocument(lastDocument);
//       }

//       final querySnapshot = await query.get();
//       return querySnapshot.docs
//           .map((doc) => Buyer.fromMap(doc.data() as Map<String, dynamic>, doc.id))
//           .toList();
//     } catch (e) {
//       throw Exception('خطأ في جلب المشترين: $e');
//     }
//   }

//   // Batch operations for better performance
//   Future<void> batchUpdateBuyers({
//     required String farmId,
//     required String dayRecordId,
//     required List<Buyer> buyers,
//   }) async {
//     try {
//       final batch = _firestore.batch();
//       final collection = _getBuyersCollection(farmId, dayRecordId);

//       for (final buyer in buyers) {
//         if (buyer.id.isNotEmpty) {
//           batch.update(collection.doc(buyer.id), buyer.toMap());
//         }
//       }

//       await batch.commit();
//     } catch (e) {
//       throw Exception('خطأ في التحديث المجمع للمشترين: $e');
//     }
//   }

//   // Delete multiple buyers
//   Future<void> deleteBuyers({
//     required String farmId,
//     required String dayRecordId,
//     required List<String> buyerIds,
//   }) async {
//     try {
//       final batch = _firestore.batch();
//       final collection = _getBuyersCollection(farmId, dayRecordId);

//       for (final buyerId in buyerIds) {
//         batch.delete(collection.doc(buyerId));
//       }

//       await batch.commit();
//     } catch (e) {
//       throw Exception('خطأ في حذف المشترين: $e');
//     }
//   }
// }




















// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:djaj/models/buyer_farmer_model.dart';
// // import '../models/buyer_model.dart';

// class BuyerService {
//   static const String _collection = 'buyers';
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   // Obtenir la collection des acheteurs
//   CollectionReference<Map<String, dynamic>> get _buyersCollection =>
//       _firestore.collection(_collection);

//   // Stream pour écouter tous les acheteurs en temps réel
//   Stream<List<Buyer>> getBuyersStream() {
//     return _buyersCollection
//         .orderBy('createdAt', descending: true)
//         .snapshots()
//         .map((snapshot) => snapshot.docs
//             .map((doc) => Buyer.fromFirestore(doc))
//             .toList());
//   }

//   // Obtenir tous les acheteurs (une seule fois)
//   Future<List<Buyer>> getAllBuyers() async {
//     try {
//       final snapshot = await _buyersCollection
//           .orderBy('createdAt', descending: true)
//           .get();
//       return snapshot.docs.map((doc) => Buyer.fromFirestore(doc)).toList();
//     } catch (e) {
//       throw Exception('Erreur lors du chargement des acheteurs: $e');
//     }
//   }

//   // Obtenir un acheteur par ID
//   Future<Buyer?> getBuyerById(String id) async {
//     try {
//       final doc = await _buyersCollection.doc(id).get();
//       if (doc.exists) {
//         return Buyer.fromFirestore(doc);
//       }
//       return null;
//     } catch (e) {
//       throw Exception('Erreur lors du chargement de l\'acheteur: $e');
//     }
//   }

//   // Ajouter un nouvel acheteur
//   Future<String> addBuyer({
//     required String name,
//     String phone = '',
//   }) async {
//     try {
//       final now = DateTime.now();
//       final buyer = Buyer(
//         id: '', // Sera généré par Firestore
//         name: name,
//         phone: phone,
//         totalWeight: 0.0,
//         totalChickens: 0,
//         purchases: [],
//         createdAt: now,
//         updatedAt: now,
//       );

//       final docRef = await _buyersCollection.add(buyer.toFirestore());
//       return docRef.id;
//     } catch (e) {
//       throw Exception('Erreur lors de l\'ajout de l\'acheteur: $e');
//     }
//   }

//   // Mettre à jour un acheteur
//   Future<void> updateBuyer(Buyer buyer) async {
//     try {
//       await _buyersCollection
//           .doc(buyer.id)
//           .update(buyer.copyWith(updatedAt: DateTime.now()).toFirestore());
//     } catch (e) {
//       throw Exception('Erreur lors de la mise à jour de l\'acheteur: $e');
//     }
//   }

//   // Supprimer un acheteur
//   Future<void> deleteBuyer(String id) async {
//     try {
//       await _buyersCollection.doc(id).delete();
//     } catch (e) {
//       throw Exception('Erreur lors de la suppression de l\'acheteur: $e');
//     }
//   }

//   // Ajouter un achat à un acheteur
//   Future<void> addPurchaseToBuyer({
//     required String buyerId,
//     required double weight,
//     required int chickenCount,
//     double? pricePerKg,
//     String notes = '',
//   }) async {
//     try {
//       final buyer = await getBuyerById(buyerId);
//       if (buyer == null) {
//         throw Exception('Acheteur introuvable');
//       }

//       final newPurchase = Purchase(
//         id: DateTime.now().millisecondsSinceEpoch.toString(),
//         weight: weight,
//         chickenCount: chickenCount,
//         purchaseDate: DateTime.now(),
//       );

//       final updatedPurchases = [...buyer.purchases, newPurchase];
//       final updatedBuyer = buyer.copyWith(purchases: updatedPurchases);
//       final calculatedBuyer = updatedBuyer.calculateTotals();

//       await updateBuyer(calculatedBuyer);
//     } catch (e) {
//       throw Exception('Erreur lors de l\'ajout de l\'achat: $e');
//     }
//   }

//   // Supprimer un achat d'un acheteur
//   Future<void> removePurchaseFromBuyer({
//     required String buyerId,
//     required String purchaseId,
//   }) async {
//     try {
//       final buyer = await getBuyerById(buyerId);
//       if (buyer == null) {
//         throw Exception('Acheteur introuvable');
//       }

//       final updatedPurchases = buyer.purchases
//           .where((purchase) => purchase.id != purchaseId)
//           .toList();
      
//       final updatedBuyer = buyer.copyWith(purchases: updatedPurchases);
//       final calculatedBuyer = updatedBuyer.calculateTotals();

//       await updateBuyer(calculatedBuyer);
//     } catch (e) {
//       throw Exception('Erreur lors de la suppression de l\'achat: $e');
//     }
//   }

//   // Mettre à jour un achat
//   Future<void> updatePurchase({
//     required String buyerId,
//     required Purchase updatedPurchase,
//   }) async {
//     try {
//       final buyer = await getBuyerById(buyerId);
//       if (buyer == null) {
//         throw Exception('Acheteur introuvable');
//       }

//       final updatedPurchases = buyer.purchases.map((purchase) {
//         if (purchase.id == updatedPurchase.id) {
//           return updatedPurchase;
//         }
//         return purchase;
//       }).toList();

//       final updatedBuyer = buyer.copyWith(purchases: updatedPurchases);
//       final calculatedBuyer = updatedBuyer.calculateTotals();

//       await updateBuyer(calculatedBuyer);
//     } catch (e) {
//       throw Exception('Erreur lors de la mise à jour de l\'achat: $e');
//     }
//   }

//   // Obtenir les statistiques globales
// Future<Map<String, dynamic>> getGlobalStats() async {
//   try {
//     final buyers = await getAllBuyers();
    
//     final totalWeight = buyers.fold(0.0, (sum, buyer) => sum + buyer.totalWeight);
//     final totalChickens = buyers.fold(0, (sum, buyer) => sum + buyer.totalChickens);
//     final totalBuyers = buyers.length;

//     return {
//       'totalWeight': totalWeight,
//       'totalChickens': totalChickens,
//       'totalBuyers': totalBuyers,
//     };
//   } catch (e) {
//     throw Exception('Erreur lors du calcul des statistiques: $e');
//   }
// }


//   // Rechercher des acheteurs par nom
//   Future<List<Buyer>> searchBuyers(String query) async {
//     try {
//       final snapshot = await _buyersCollection
//           .where('name', isGreaterThanOrEqualTo: query)
//           .where('name', isLessThan: query + '\uf8ff')
//           .get();
      
//       return snapshot.docs.map((doc) => Buyer.fromFirestore(doc)).toList();
//     } catch (e) {
//       throw Exception('Erreur lors de la recherche: $e');
//     }
//   }
// }