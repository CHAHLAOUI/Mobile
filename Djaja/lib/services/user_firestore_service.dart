import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../models/client_model.dart';
import '../models/payment_model.dart';

class UserFirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Check if user is authenticated
  
  bool get isUserAuthenticated => currentUserId != null;

  // USER OPERATIONS

  // Create or update user profile
  Future<bool> createUserProfile(UserModel user) async {
    try {
      if (currentUserId == null) return false;

      await _firestore.collection('users').doc(currentUserId).set(user.toFirestore());
      print('تم إنشاء/تحديث ملف المستخدم بنجاح');
      return true;
    } catch (e) {
      print('خطأ في إنشاء ملف المستخدم: $e');
      return false;
    }
  }

  // Get current user profile
  Future<UserModel?> getCurrentUserProfile() async {
    try {
      if (currentUserId == null) return null;

      final doc = await _firestore.collection('users').doc(currentUserId).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('خطأ في جلب ملف المستخدم: $e');
      return null;
    }
  }

  // Update user profile
  Future<bool> updateUserProfile(UserModel user) async {
    try {
      if (currentUserId == null) return false;

      final updateData = user.toFirestore();
      updateData['updatedAt'] = Timestamp.fromDate(DateTime.now());

      await _firestore.collection('users').doc(currentUserId).update(updateData);
      print('تم تحديث ملف المستخدم بنجاح');
      return true;
    } catch (e) {
      print('خطأ في تحديث ملف المستخدم: $e');
      return false;
    }
  }

  // CLIENT OPERATIONS (for buyers only)

  // Get clients collection reference
  CollectionReference? get _clientsCollection {
    if (currentUserId == null) return null;
    return _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('clients');
  }

  // Get tableClients collection reference
  CollectionReference? _getTableClientsCollection(String clientId) {
    if (currentUserId == null) return null;
    return _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('clients')
        .doc(clientId)
        .collection('tableClients');
  }

  // Add new client (buyers only)
  Future<String?> addClient(ClientModel client) async {
    try {
      if (_clientsCollection == null) return null;

      final docRef = await _clientsCollection!.add(client.toFirestore());
      print('تم إضافة العميل بنجاح: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('خطأ في إضافة العميل: $e');
      return null;
    }
  }

  // Get all clients (buyers only)
  Stream<QuerySnapshot> getClients() {
    if (_clientsCollection == null) return const Stream.empty();
    return _clientsCollection!.orderBy('createdAt', descending: true).snapshots();
  }

  // Update client
  Future<bool> updateClient(String clientId, ClientModel client) async {
    try {
      if (_clientsCollection == null) return false;

      final updateData = client.toFirestore();
      updateData['updatedAt'] = Timestamp.fromDate(DateTime.now());

      await _clientsCollection!.doc(clientId).update(updateData);
      return true;
    } catch (e) {
      print('خطأ في تحديث العميل: $e');
      return false;
    }
  }

  // Delete client and all payments
  Future<bool> deleteClient(String clientId) async {
    try {
      if (_clientsCollection == null) return false;

      // Delete all payments first
      final paymentsCollection = _getTableClientsCollection(clientId);
      if (paymentsCollection != null) {
        final paymentsSnapshot = await paymentsCollection.get();
        final batch = _firestore.batch();
        
        for (final doc in paymentsSnapshot.docs) {
          batch.delete(doc.reference);
        }
        
        await batch.commit();
      }

      // Delete client
      await _clientsCollection!.doc(clientId).delete();
      return true;
    } catch (e) {
      print('خطأ في حذف العميل: $e');
      return false;
    }
  }

  // PAYMENT OPERATIONS (tableClients)

  // Add payment record
  Future<String?> addPaymentRecord(String clientId, PaymentRecord payment) async {
    try {
      final paymentsCollection = _getTableClientsCollection(clientId);
      if (paymentsCollection == null) return null;

      final docRef = await paymentsCollection.add(payment.toFirestore());
      print('تم إضافة سجل الدفع بنجاح: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('خطأ في إضافة سجل الدفع: $e');
      return null;
    }
  }

  // Get payment records for a client
  Stream<QuerySnapshot> getPaymentRecords(String clientId) {
    final paymentsCollection = _getTableClientsCollection(clientId);
    if (paymentsCollection == null) return const Stream.empty();
    
    return paymentsCollection.orderBy('date', descending: true).snapshots();
  }

  // Update payment record
  Future<bool> updatePaymentRecord(String clientId, String paymentId, PaymentRecord payment) async {
    try {
      final paymentsCollection = _getTableClientsCollection(clientId);
      if (paymentsCollection == null) return false;

      final updateData = payment.toFirestore();
      updateData['updatedAt'] = Timestamp.fromDate(DateTime.now());

      await paymentsCollection.doc(paymentId).update(updateData);
      return true;
    } catch (e) {
      print('خطأ في تحديث سجل الدفع: $e');
      return false;
    }
  }

  // Delete payment record
  Future<bool> deletePaymentRecord(String clientId, String paymentId) async {
    try {
      final paymentsCollection = _getTableClientsCollection(clientId);
      if (paymentsCollection == null) return false;

      await paymentsCollection.doc(paymentId).delete();
      return true;
    } catch (e) {
      print('خطأ في حذف سجل الدفع: $e');
      return false;
    }
  }

  // FARM OPERATIONS (for farmers only)

  // Get farms collection reference
  CollectionReference? get _farmsCollection {
    if (currentUserId == null) return null;
    return _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('farms');
  }

  // Get tableFarms collection reference
  CollectionReference? _getTableFarmsCollection(String farmId) {
    if (currentUserId == null) return null;
    return _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('farms')
        .doc(farmId)
        .collection('tableFarms');
  }

  // // Add new farm (farmers only)
  // Future<String?> addFarm(Farm farm) async {
  //   try {
  //     if (_farmsCollection == null) return null;

  //     final docRef = await _farmsCollection!.add(farm.toFirestore());
  //     print('تم إضافة المزرعة بنجاح: ${docRef.id}');
  //     return docRef.id;
  //   } catch (e) {
  //     print('خطأ في إضافة المزرعة: $e');
  //     return null;
  //   }
  // }

  // Get all farms (farmers only)
  Stream<QuerySnapshot> getFarms() {
    if (_farmsCollection == null) return const Stream.empty();
    return _farmsCollection!.orderBy('createdAt', descending: true).snapshots();
  }

  // Update farm
  // Future<bool> updateFarm(String farmId, Farm farm) async {
  //   try {
  //     if (_farmsCollection == null) return false;

  //     final updateData = farm.toFirestore();
  //     updateData['updatedAt'] = Timestamp.fromDate(DateTime.now());

  //     await _farmsCollection!.doc(farmId).update(updateData);
  //     return true;
  //   } catch (e) {
  //     print('خطأ في تحديث المزرعة: $e');
  //     return false;
  //   }
  // }

  // Delete farm and all day records

  // Future<bool> deleteFarm(String farmId) async {
  //   try {
  //     if (_farmsCollection == null) return false;

  //     // Delete all day records first
  //     final dayRecordsCollection = _getTableFarmsCollection(farmId);
  //     if (dayRecordsCollection != null) {
  //       final recordsSnapshot = await dayRecordsCollection.get();
  //       final batch = _firestore.batch();
        
  //       for (final doc in recordsSnapshot.docs) {
  //         batch.delete(doc.reference);
  //       }
        
  //       await batch.commit();
  //     }

  //     // Delete farm
  //     await _farmsCollection!.doc(farmId).delete();
  //     return true;
  //   } catch (e) {
  //     print('خطأ في حذف المزرعة: $e');
  //     return false;
  //   }
  // }

  // DAY RECORD OPERATIONS (tableFarms)

  // Add day record
  // Future<String?> addDayRecord(String farmId, DayRecord dayRecord) async {
  //   try {
  //     final dayRecordsCollection = _getTableFarmsCollection(farmId);
  //     if (dayRecordsCollection == null) return null;

  //     final docRef = await dayRecordsCollection.add(dayRecord.toFirestore());
  //     print('تم إضافة سجل اليوم بنجاح: ${docRef.id}');
  //     return docRef.id;
  //   } catch (e) {
  //     print('خطأ في إضافة سجل اليوم: $e');
  //     return null;
  //   }
  // }

  // // Get day records for a farm
  // Stream<QuerySnapshot> getDayRecords(String farmId) {
  //   final dayRecordsCollection = _getTableFarmsCollection(farmId);
  //   if (dayRecordsCollection == null) return const Stream.empty();
    
  //   return dayRecordsCollection.orderBy('date', descending: true).snapshots();
  // }

  // // Update day record
  // Future<bool> updateDayRecord(String farmId, String dayId, DayRecord dayRecord) async {
  //   try {
  //     final dayRecordsCollection = _getTableFarmsCollection(farmId);
  //     if (dayRecordsCollection == null) return false;

  //     final updateData = dayRecord.toFirestore();
  //     updateData['updatedAt'] = Timestamp.fromDate(DateTime.now());

  //     await dayRecordsCollection.doc(dayId).update(updateData);
  //     return true;
  //   } catch (e) {
  //     print('خطأ في تحديث سجل اليوم: $e');
  //     return false;
  //   }
  // }

  // // Delete day record
  // Future<bool> deleteDayRecord(String farmId, String dayId) async {
  //   try {
  //     final dayRecordsCollection = _getTableFarmsCollection(farmId);
  //     if (dayRecordsCollection == null) return false;

  //     await dayRecordsCollection.doc(dayId).delete();
  //     return true;
  //   } catch (e) {
  //     print('خطأ في حذف سجل اليوم: $e');
  //     return false;
  //   }
  // }

  // // STATISTICS

  // // Get client statistics (for buyers)
  // Future<Map<String, dynamic>> getClientStatistics() async {
  //   try {
  //     if (_clientsCollection == null) return {'totalClients': 0, 'totalPayments': 0};

  //     final clientsSnapshot = await _clientsCollection!.get();
  //     int totalPayments = 0;
  //     double totalAmount = 0;

  //     for (final clientDoc in clientsSnapshot.docs) {
  //       final paymentsCollection = _getTableClientsCollection(clientDoc.id);
  //       if (paymentsCollection != null) {
  //         final paymentsSnapshot = await paymentsCollection.get();
  //         totalPayments += paymentsSnapshot.docs.length;
          
  //         for (final paymentDoc in paymentsSnapshot.docs) {
  //           final payment = PaymentRecord.fromFirestore(paymentDoc);
  //           totalAmount += payment.amountPaid;
  //         }
  //       }
  //     }

  //     return {
  //       'totalClients': clientsSnapshot.docs.length,
  //       'totalPayments': totalPayments,
  //       'totalAmount': totalAmount,
  //     };
  //   } catch (e) {
  //     print('خطأ في جلب إحصائيات العملاء: $e');
  //     return {'totalClients': 0, 'totalPayments': 0};
  //   }
  // }

  // // Get farm statistics (for farmers)
  // Future<Map<String, dynamic>> getFarmStatistics() async {
  //   try {
  //     if (_farmsCollection == null) return {'totalFarms': 0, 'totalRecords': 0};

  //     final farmsSnapshot = await _farmsCollection!.get();
  //     int totalRecords = 0;
  //     double totalFood = 0;
  //     int totalDeaths = 0;

  //     for (final farmDoc in farmsSnapshot.docs) {
  //       final recordsCollection = _getTableFarmsCollection(farmDoc.id);
  //       if (recordsCollection != null) {
  //         final recordsSnapshot = await recordsCollection.get();
  //         totalRecords += recordsSnapshot.docs.length;
          
  //         for (final recordDoc in recordsSnapshot.docs) {
  //           final record = DayRecord.fromFirestore(recordDoc);
  //           totalFood += record.foodKg;
  //           totalDeaths += record.dead;
  //         }
  //       }
  //     }

  //     return {
  //       'totalFarms': farmsSnapshot.docs.length,
  //       'totalRecords': totalRecords,
  //       'totalFood': totalFood,
  //       'totalDeaths': totalDeaths,
  //     };
  //   } catch (e) {
  //     print('خطأ في جلب إحصائيات المزارع: $e');
  //     return {'totalFarms': 0, 'totalRecords': 0};
  //   }
  // }
}
