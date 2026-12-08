import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../models/farm_model.dart';
import '../models/day_record.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;


  // في FirebaseService
static Future<bool> checkDayRecordExists(String farmId, DateTime date) async {
  // Normaliser la date pour ignorer l'heure, les minutes, les secondes
  DateTime specificDate = DateTime(date.year, date.month, date.day);

  final snapshot = await FirebaseFirestore.instance
      .collection('farms')
      .doc(farmId)
      .collection('dayRecords')
      .where('date', isEqualTo: Timestamp.fromDate(specificDate))
      .get();

  return snapshot.docs.isNotEmpty;
}



static Future<List<DayRecord>> getGlobalDayRecords(String farmId) async {
  try {
    final querySnapshot = await FirebaseFirestore.instance
        .collection('dayRecords') // or whatever your collection is called
        .where('farmId', isEqualTo: farmId)
        .orderBy('date', descending: true)
        .get();
        
    return querySnapshot.docs
        .map((doc) => DayRecord.fromDoc(doc))
        .toList();
  } catch (e) {
    throw Exception('Failed to get day records: $e');
  }
}
  // ----------------------------- User Services -----------------------------
  static Future<UserModel?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user != null) {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data()!, doc.id);
      }
    }
    return null;
  }

  static Future<void> createUser(UserModel user) async {
    await _firestore.collection('users').doc(user.id).set(user.toMap());
  }

  // ----------------------------- Farm Services -----------------------------
static Future<List<Farm>> getFarms() async {
  final currentUser = _auth.currentUser;
  if (currentUser == null) return [];

  // جلب المزارع اللي هو المالك فيها
  final ownedFarmsSnapshot = await _firestore
      .collection('farms')
      .where('ownerId', isEqualTo: currentUser.uid)
      .orderBy('createdAt', descending: true)
      .get();

  // جلب المزارع اللي هو مشرف فيها (supervisorIds array contains currentUser.uid)
  final supervisedFarmsSnapshot = await _firestore
      .collection('farms')
      .where('supervisorIds', arrayContains: currentUser.uid)
      .orderBy('createdAt', descending: true)
      .get();

  // دمج اللائحتين مع إزالة التكرار
  final allDocs = <QueryDocumentSnapshot>{};
  allDocs.addAll(ownedFarmsSnapshot.docs);
  allDocs.addAll(supervisedFarmsSnapshot.docs);

  // تحويل لسجل Farm مع فرز حسب createdAt نزولياً (اختياري)
  final farms = allDocs.map((doc) => Farm.fromFirestore(doc)).toList();
  farms.sort((a, b) => b.createdAt.compareTo(a.createdAt));

  return (farms);
}


  static Future<List<UserModel>> getUsersByRole(String role) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: role)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return UserModel.fromMap(data, doc.id);
      }).toList();
    } catch (e) {
      print('خطأ أثناء تحميل المستخدمين: $e');
      return [];
    }
  }

  static Future<void> createFarm(Farm farm) async {
    await _firestore.collection('farms').add(farm.toMap());
  }

  static Future<void> updateFarm(Farm farm) async {
    await _firestore.collection('farms').doc(farm.id).update(farm.toMap());
  }

  static Future<void> deleteFarm(String farmId) async {
    // حذف السجلات اليومية أولاً
    final dayRecordsSnapshot = await _firestore
        .collection('farms')
        .doc(farmId)
        .collection('dayRecords')
        .get();

    for (var doc in dayRecordsSnapshot.docs) {
      await doc.reference.delete();
    }

    // ثم حذف المزرعة
    await _firestore.collection('farms').doc(farmId).delete();
  }

  // ----------------------------- Day Record Services -----------------------------
  static Future<List<DayRecord>> getDayRecords(String farmId, {DateTime? startDate, DateTime? endDate}) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return [];

    Query query = _firestore
        .collection('farms')
        .doc(farmId)
        .collection('dayRecords');

    if (startDate != null) {
      query = query.where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate));
    }

    if (endDate != null) {
      query = query.where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate));
    }

    query = query.orderBy('date', descending: true);

    final snapshot = await query.get();

    return snapshot.docs.map((doc) => DayRecord.fromDoc(doc)).toList();
  }

// FirebaseService
static Future<String> createDayRecord(String farmId, DayRecord record) async {
  final now = DateTime.now();
  final newRecord = record.copyWith(
    createdAt: now,
    updatedAt: now,
  );

  final docRef = await _firestore
      .collection('farms')
      .doc(farmId)
      .collection('dayRecords')
      .add(newRecord.toMap());

  return docRef.id; // important: return the generated id
}


  static Future<void> updateDayRecord(String farmId, DayRecord record) async {
    final updatedRecord = record.copyWith(updatedAt: DateTime.now());

    await _firestore
        .collection('farms')
        .doc(farmId)
        .collection('dayRecords')
        .doc(record.id)
        .update(updatedRecord.toMap());
  }

  static Future<void> deleteDayRecord(String farmId, String recordId) async {
    await _firestore
        .collection('farms')
        .doc(farmId)
        .collection('dayRecords')
        .doc(recordId)
        .delete();
  }

  // ----------------------------- Auth Services -----------------------------
  static Future<UserCredential?> signInWithEmailAndPassword(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      rethrow;
    }
  }

  static Future<UserCredential?> createUserWithEmailAndPassword(String email, String password) async {
    try {
      return await _auth.createUserWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      rethrow;
    }
  }

  static Future<void> signOut() async {
    await _auth.signOut();
  }
}
