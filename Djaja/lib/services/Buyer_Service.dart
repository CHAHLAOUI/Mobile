import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:djaj/models/buyer_farmer_model.dart';

class BuyerService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get collection reference for buyers within a specific farm
  CollectionReference _getBuyersCollection(String farmId) {
    if (farmId.isEmpty) {
      throw Exception("farmId فارغ، خاص تعطي قيمة صحيحة");
    }

    return _firestore
        .collection('farms')
        .doc(farmId)
        .collection('buyers');
  }

  // Get all buyers
  Future<List<Buyer>> getAllBuyers(String farmId) async {
    try {
      final querySnapshot = await _getBuyersCollection(farmId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) =>
              Buyer.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      throw Exception('خطأ في جلب المشترين: $e');
    }
  }

  // Stream buyers for real-time updates
  Stream<List<Buyer>> getBuyersStream(String farmId) {
    return _getBuyersCollection(farmId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) =>
              Buyer.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  // Add a new buyer
  Future<String> addBuyer({
    required String farmId,
    required String name,
    String phone = '',
  }) async {
    try {
      if (name.trim().isEmpty) {
        throw Exception('اسم المشتري مطلوب');
      }

      final existingBuyers = await _getBuyersCollection(farmId)
          .where('name', isEqualTo: name.trim())
          .get();

      if (existingBuyers.docs.isNotEmpty) {
        throw Exception('مشتري بنفس الاسم موجود بالفعل');
      }

      final buyer = Buyer(
        id: '',
        name: name.trim(),
        phone: phone.trim(),
        purchases: [],
        createdAt: DateTime.now(),
      );

      final docRef = await _getBuyersCollection(farmId).add(buyer.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('خطأ في إضافة المشتري: $e');
    }
  }

  // Update buyer
  Future<void> updateBuyer(String farmId, Buyer buyer) async {
    try {
      if (buyer.name.trim().isEmpty) {
        throw Exception('اسم المشتري مطلوب');
      }

      await _getBuyersCollection(farmId).doc(buyer.id).update({
        'name': buyer.name.trim(),
        'phone': buyer.phone.trim(),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('خطأ في تحديث المشتري: $e');
    }
  }

  // Delete buyer
  Future<void> deleteBuyer(String farmId, String buyerId) async {
    try {
      await _getBuyersCollection(farmId).doc(buyerId).delete();
    } catch (e) {
      throw Exception('خطأ في حذف المشتري: $e');
    }
  }

  // Add purchase to buyer
  Future<String> addPurchaseToBuyer({
    required String farmId,
    required String buyerId,
    required double weight,
    required int chickenCount,
  }) async {
    try {
      if (weight <= 0) throw Exception('الوزن يجب أن يكون أكبر من صفر');
      if (chickenCount <= 0) throw Exception('عدد الدجاج يجب أن يكون أكبر من صفر');

      final docRef = _getBuyersCollection(farmId).doc(buyerId);
      final docSnapshot = await docRef.get();

      if (!docSnapshot.exists) throw Exception('المشتري غير موجود');

      final buyer = Buyer.fromMap(
        docSnapshot.data() as Map<String, dynamic>,
        docSnapshot.id,
      );

      final purchaseId = DateTime.now().millisecondsSinceEpoch.toString();
      final purchase = Purchase(
        id: purchaseId,
        weight: weight,
        chickenCount: chickenCount,
        timestamp: DateTime.now(),
      );

      buyer.purchases.add(purchase);

      await docRef.update({
        'purchases': buyer.purchases.map((p) => p.toMap()).toList(),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      return purchaseId;
    } catch (e) {
      throw Exception('خطأ في إضافة الشراء: $e');
    }
  }

  // Remove purchase
  Future<void> removePurchaseFromBuyer({
    required String farmId,
    required String buyerId,
    required String purchaseId,
  }) async {
    try {
      final docRef = _getBuyersCollection(farmId).doc(buyerId);
      final docSnapshot = await docRef.get();

      if (!docSnapshot.exists) throw Exception('المشتري غير موجود');

      final buyer = Buyer.fromMap(
        docSnapshot.data() as Map<String, dynamic>,
        docSnapshot.id,
      );

      buyer.purchases.removeWhere((p) => p.id == purchaseId);

      await docRef.update({
        'purchases': buyer.purchases.map((p) => p.toMap()).toList(),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('خطأ في حذف الشراء: $e');
    }
  }

  // Update purchase
  Future<void> updatePurchase({
    required String farmId,
    required String buyerId,
    required Purchase updatedPurchase,
  }) async {
    try {
      if (updatedPurchase.weight <= 0) throw Exception('الوزن يجب أن يكون أكبر من صفر');
      if (updatedPurchase.chickenCount <= 0) throw Exception('عدد الدجاج يجب أن يكون أكبر من صفر');

      final docRef = _getBuyersCollection(farmId).doc(buyerId);
      final docSnapshot = await docRef.get();

      if (!docSnapshot.exists) throw Exception('المشتري غير موجود');

      final buyer = Buyer.fromMap(
        docSnapshot.data() as Map<String, dynamic>,
        docSnapshot.id,
      );

      final index = buyer.purchases.indexWhere((p) => p.id == updatedPurchase.id);
      if (index == -1) throw Exception('الشراء غير موجود');

      buyer.purchases[index] = updatedPurchase;

      await docRef.update({
        'purchases': buyer.purchases.map((p) => p.toMap()).toList(),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('خطأ في تحديث الشراء: $e');
    }
  }

  // Get global stats
  Future<Map<String, dynamic>> getGlobalStats(String farmId) async {
    try {
      final querySnapshot = await _getBuyersCollection(farmId).get();
      final buyers = querySnapshot.docs
          .map((doc) => Buyer.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();

      double totalWeight = 0;
      int totalChickens = 0;
      int totalBuyers = buyers.length;
      int totalPurchases = 0;

      for (final buyer in buyers) {
        totalWeight += buyer.totalWeight;
        totalChickens += buyer.totalChickens;
        totalPurchases += buyer.purchases.length;
      }

      return {
        'totalBuyers': totalBuyers,
        'totalWeight': totalWeight,
        'totalChickens': totalChickens,
        'totalPurchases': totalPurchases,
        'averageWeightPerBuyer': totalBuyers > 0 ? totalWeight / totalBuyers : 0.0,
        'averageChickensPerBuyer': totalBuyers > 0 ? totalChickens / totalBuyers : 0.0,
      };
    } catch (e) {
      throw Exception('خطأ في جلب الإحصائيات: $e');
    }
  }
}