import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/farm_model.dart';
import '../models/day_record.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // جلب جميع المزارع
  static Future<List<Farm>> getFarms() async {
    try {
      final querySnapshot = await _firestore.collection('farms').get();
      return querySnapshot.docs.map((doc) => Farm.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('فشل في جلب المزارع: $e');
    }
  }

  // جلب السجلات اليومية لمزرعة معينة
  static Future<List<DayRecord>> getDayRecords(String farmId, {DateTime? startDate, DateTime? endDate}) async {
    try {
      Query query = _firestore.collection('dayRecords').where('farmId', isEqualTo: farmId);
      
      if (startDate != null) {
        query = query.where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate));
      }
      
      if (endDate != null) {
        query = query.where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate));
      }

      final querySnapshot = await query.get();
      return querySnapshot.docs.map((doc) => DayRecord.fromDoc(doc)).toList();
    } catch (e) {
      throw Exception('فشل في جلب السجلات اليومية: $e');
    }
  }

  // جلب المستخدمين حسب الدور
  static Future<List<dynamic>> getUsersByRole(String role) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: role)
          .get();
      
      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'fullName': '${data['firstName'] ?? ''} ${data['lastName'] ?? ''}',
          ...data,
        };
      }).toList();
    } catch (e) {
      throw Exception('فشل في جلب المستخدمين: $e');
    }
  }

  // حذف مزرعة
  static Future<void> deleteFarm(String farmId) async {
    try {
      await _firestore.collection('farms').doc(farmId).delete();
    } catch (e) {
      throw Exception('فشل في حذف المزرعة: $e');
    }
  }

  // إنشاء سجل يومي
  static Future<void> createDayRecord(String farmId, DayRecord record) async {
    try {
      await _firestore.collection('dayRecords').add(record.toMap());
    } catch (e) {
      throw Exception('فشل في إنشاء السجل اليومي: $e');
    }
  }

  // حذف سجل يومي
  static Future<void> deleteDayRecord(String farmId, String recordId) async {
    try {
      await _firestore.collection('dayRecords').doc(recordId).delete();
    } catch (e) {
      throw Exception('فشل في حذف السجل اليومي: $e');
    }
  }
}
