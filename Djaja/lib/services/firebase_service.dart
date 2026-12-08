// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/foundation.dart';
// import '../models/user_model.dart';
// import '../models/farm_model.dart';
// import '../models/client_model.dart';
// import '../models/gestion_entry_model.dart';
// import '../models/sale_entry_model.dart';

// class FirebaseService {
//   static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   // Collections
//   static const String usersCollection = 'users';
//   static const String farmsCollection = 'farms';
//   static const String clientsCollection = 'clients';
//   static const String gestionTableCollection = 'gestion_table';
//   static const String salesTableCollection = 'sales_table';

//   // Users CRUD
//   static Future<String> createUser(UserModel user) async {
//     try {
//       DocumentReference docRef = await _firestore
//           .collection(usersCollection)
//           .add(user.toJson());
//       return docRef.id;
//     } catch (e) {
//       throw Exception('Error creating user: $e');
//     }
//   }

//   static Future<UserModel?> getUser(String userId) async {
//     try {
//       DocumentSnapshot doc = await _firestore
//           .collection(usersCollection)
//           .doc(userId)
//           .get();
      
//       if (doc.exists) {
//         return UserModel.fromJson(doc.data() as Map<String, dynamic>, doc.id);
//       }
//       return null;
//     } catch (e) {
//       throw Exception('Error getting user: $e');
//     }
//   }

//   static Future<List> getAllUsers() async {
//     try {
//       QuerySnapshot snapshot = await _firestore
//           .collection(usersCollection)
//           .get();
      
//       return snapshot.docs
//           .map((doc) => UserModel.fromJson(doc.data() as Map<String, dynamic>, doc.id))
//           .toList();
//     } catch (e) {
//       throw Exception('Error getting users: $e');
//     }
//   }

//   // Farms CRUD
//   static Future<String> createFarm(Farm farm) async {
//     try {
//       DocumentReference docRef = await _firestore
//           .collection(farmsCollection)
//           .add(farm.toJson());
//       return docRef.id;
//     } catch (e) {
//       throw Exception('Error creating farm: $e');
//     }
//   }

//   static Future<List> getFarmsByUser(String userId) async {
//     try {
//       QuerySnapshot snapshot = await _firestore
//           .collection(farmsCollection)
//           .where('userId', isEqualTo: userId)
//           .get();
      
//       return snapshot.docs
//           .map((doc) => Farm.fromJson(doc.data() as Map<String, dynamic>, doc.id))
//           .toList();
//     } catch (e) {
//       throw Exception('Error getting farms: $e');
//     }
//   }

//   // Clients CRUD
//   static Future<String> createClient(ClientModel client) async {
//     try {
//       DocumentReference docRef = await _firestore
//           .collection(clientsCollection)
//           .add(client.toJson());
//       return docRef.id;
//     } catch (e) {
//       throw Exception('Error creating client: $e');
//     }
//   }

//   static Future<List> getClientsByUser(String userId) async {
//     try {
//       QuerySnapshot snapshot = await _firestore
//           .collection(clientsCollection)
//           .where('userId', isEqualTo: userId)
//           .get();
      
//       return snapshot.docs
//           .map((doc) => ClientModel.fromJson(doc.data() as Map<String, dynamic>, doc.id))
//           .toList();
//     } catch (e) {
//       throw Exception('Error getting clients: $e');
//     }
//   }

//   static Future<void> updateClient(String clientId, ClientModel client) async {
//     try {
//       await _firestore
//           .collection(clientsCollection)
//           .doc(clientId)
//           .update(client.toJson());
//     } catch (e) {
//       throw Exception('Error updating client: $e');
//     }
//   }

//   static Future<void> deleteClient(String clientId) async {
//     try {
//       await _firestore
//           .collection(clientsCollection)
//           .doc(clientId)
//           .delete();
//     } catch (e) {
//       throw Exception('Error deleting client: $e');
//     }
//   }

//   // Gestion Table CRUD
//   static Future<String> createGestionEntry(GestionEntry entry) async {
//     try {
//       DocumentReference docRef = await _firestore
//           .collection(gestionTableCollection)
//           .add(entry.toJson());
//       return docRef.id;
//     } catch (e) {
//       throw Exception('Error creating gestion entry: $e');
//     }
//   }

//   static Future<List<GestionEntry>> getGestionEntriesByFarm(String farmId) async {
//     try {
//       QuerySnapshot snapshot = await _firestore
//           .collection(gestionTableCollection)
//           .where('farmId', isEqualTo: farmId)
//           .orderBy('date', descending: true)
//           .get();
      
//       return snapshot.docs
//           .map((doc) => GestionEntry.fromJson(doc.data() as Map<String, dynamic>, doc.id))
//           .toList();
//     } catch (e) {
//       throw Exception('Error getting gestion entries: $e');
//     }
//   }

//   static Future<List<GestionEntry>> getGestionEntriesByFarmAndMonth(
//       String farmId, DateTime month) async {
//     try {
//       DateTime startOfMonth = DateTime(month.year, month.month, 1);
//       DateTime endOfMonth = DateTime(month.year, month.month + 1, 0);
      
//       QuerySnapshot snapshot = await _firestore
//           .collection(gestionTableCollection)
//           .where('farmId', isEqualTo: farmId)
//           .where('date', isGreaterThanOrEqualTo: startOfMonth.toIso8601String())
//           .where('date', isLessThanOrEqualTo: endOfMonth.toIso8601String())
//           .orderBy('date')
//           .get();
      
//       return snapshot.docs
//           .map((doc) => GestionEntry.fromJson(doc.data() as Map<String, dynamic>, doc.id))
//           .toList();
//     } catch (e) {
//       throw Exception('Error getting monthly gestion entries: $e');
//     }
//   }

//   // Sales Table CRUD
//   static Future<String> createSaleEntry(SaleEntry entry) async {
//     try {
//       DocumentReference docRef = await _firestore
//           .collection(salesTableCollection)
//           .add(entry.toJson());
//       return docRef.id;
//     } catch (e) {
//       throw Exception('Error creating sale entry: $e');
//     }
//   }

//   static Future<List<SaleEntry>> getSaleEntriesByClient(String clientId) async {
//     try {
//       QuerySnapshot snapshot = await _firestore
//           .collection(salesTableCollection)
//           .where('clientId', isEqualTo: clientId)
//           .orderBy('date', descending: true)
//           .get();
      
//       return snapshot.docs
//           .map((doc) => SaleEntry.fromJson(doc.data() as Map<String, dynamic>, doc.id))
//           .toList();
//     } catch (e) {
//       throw Exception('Error getting sale entries: $e');
//     }
//   }

//   static Future<List<SaleEntry>> getSaleEntriesByClientAndMonth(
//       String clientId, DateTime month) async {
//     try {
//       DateTime startOfMonth = DateTime(month.year, month.month, 1);
//       DateTime endOfMonth = DateTime(month.year, month.month + 1, 0);
      
//       QuerySnapshot snapshot = await _firestore
//           .collection(salesTableCollection)
//           .where('clientId', isEqualTo: clientId)
//           .where('date', isGreaterThanOrEqualTo: startOfMonth.toIso8601String())
//           .where('date', isLessThanOrEqualTo: endOfMonth.toIso8601String())
//           .orderBy('date')
//           .get();
      
//       return snapshot.docs
//           .map((doc) => SaleEntry.fromJson(doc.data() as Map<String, dynamic>, doc.id))
//           .toList();
//     } catch (e) {
//       throw Exception('Error getting monthly sale entries: $e');
//     }
//   }

//   static Future<void> updateSaleEntry(String entryId, SaleEntry entry) async {
//     try {
//       await _firestore
//           .collection(salesTableCollection)
//           .doc(entryId)
//           .update(entry.toJson());
//     } catch (e) {
//       throw Exception('Error updating sale entry: $e');
//     }
//   }

//   static Future<void> deleteSaleEntry(String entryId) async {
//     try {
//       await _firestore
//           .collection(salesTableCollection)
//           .doc(entryId)
//           .delete();
//     } catch (e) {
//       throw Exception('Error deleting sale entry: $e');
//     }
//   }

//   // Batch operations for monthly data
//   static Future<void> saveMonthlySalesData(
//   String clientId,
//   DateTime month,
//   List<SaleEntry> entries,
// ) async {
//   try {
//     final WriteBatch batch = _firestore.batch();

//     // 1. Récupérer les ventes existantes du client pour ce mois
//     final QuerySnapshot existingEntries =
//         await getSaleEntriesByClientAndMonthQuery(clientId, month);

//     // 2. Supprimer les anciennes entrées
//     for (final doc in existingEntries.docs) {
//       batch.delete(doc.reference);
//     }

//     // 3. Ajouter les nouvelles entrées
//     for (final entry in entries) {
//       final docRef = _firestore.collection(salesTableCollection).doc();
//       batch.set(docRef, entry.toJson());
//     }

//     // 4. Appliquer toutes les modifications
//     await batch.commit();
//   } catch (e, stackTrace) {
//     debugPrint('❌ Firestore batch failed: $e\n$stackTrace');
//     throw Exception('خطأ أثناء حفظ بيانات المبيعات الشهرية');
//   }
// }


//   static Future<QuerySnapshot> getSaleEntriesByClientAndMonthQuery(
//       String clientId, DateTime month) async {
//     DateTime startOfMonth = DateTime(month.year, month.month, 1);
//     DateTime endOfMonth = DateTime(month.year, month.month + 1, 0);
    
//     return await _firestore
//         .collection(salesTableCollection)
//         .where('clientId', isEqualTo: clientId)
//         .where('date', isGreaterThanOrEqualTo: startOfMonth.toIso8601String())
//         .where('date', isLessThanOrEqualTo: endOfMonth.toIso8601String())
//         .get();
//   }
// }
