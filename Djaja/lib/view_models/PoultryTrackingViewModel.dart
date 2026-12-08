// import 'package:flutter/material.dart';
// import '../models/farm_model.dart';
// import '../services/farm_firestore_service.dart';

// class PoultryTrackingViewModel extends ChangeNotifier {
//   final FarmFirestoreService _farmService = FarmFirestoreService();
  
//   List<PoultryDayRecord> _records = [];
//   bool _isLoading = false;
//   bool _isSaving = false;
//   String? _errorMessage;
//   Farm? _currentFarm;
  
//   List<PoultryDayRecord> get records => _records;
//   bool get isLoading => _isLoading;
//   bool get isSaving => _isSaving;
//   String? get errorMessage => _errorMessage;
//   Farm? get currentFarm => _currentFarm;

//   // إحصائيات
//   int get totalDeaths => _records.fold<int>(0, (sum, record) => (sum + record.dead) as int);
//   double get totalFeed => _records.fold(0.0, (sum, record) => sum + record.foodKg);
//   int get daysWithData => _records.where((r) => r.foodKg > 0 || r.dead > 0).length;
//   int get currentChickens => (_currentFarm?.chickenCount ?? 0) - totalDeaths;

//   void _setLoading(bool loading) {
//     _isLoading = loading;
//     notifyListeners();
//   }

//   void _setSaving(bool saving) {
//     _isSaving = saving;
//     notifyListeners();
//   }

//   void _setError(String? error) {
//     _errorMessage = error;
//     notifyListeners();
//   }

//   // تعيين المزرعة الحالية
//   void setFarm(Farm farm) {
//     _currentFarm = farm;
//     notifyListeners();
//   }

//   // تحميل السجلات اليومية للمزرعة
//   void loadRecords(String farmId) {
//     if (farmId.isEmpty) return;
    
//     _setLoading(true);
//     _setError(null);
    
//     _farmService.getDayRecords(farmId).listen(
//       (records) {
//         _records = records;
//         _setLoading(false);
//       },
//       onError: (error) {
//         _setError('خطأ في تحميل السجلات: $error');
//         _setLoading(false);
//       },
//     );
//   }

//   // تحميل السجلات لشهر معين
//   void loadRecordsForMonth(String farmId, DateTime month) {
//     if (farmId.isEmpty) return;
    
//     _setLoading(true);
//     _setError(null);
    
//     _farmService.getDayRecordsForMonth(farmId, month).listen(
//       (records) {
//         _records = records;
//         _setLoading(false);
//       },
//       onError: (error) {
//         _setError('خطأ في تحميل سجلات الشهر: $error');
//         _setLoading(false);
//       },
//     );
//   }

//   // إضافة سجل يومي جديد
//   Future<bool> addDayRecord(String farmId, PoultryDayRecord record) async {
//     if (farmId.isEmpty) return false;
    
//     try {
//       _setSaving(true);
//       _setError(null);
      
//       await _farmService.addDayRecord(farmId, record);
//       _setSaving(false);
//       return true;
//     } catch (e) {
//       _setError('خطأ في إضافة السجل: $e');
//       _setSaving(false);
//       return false;
//     }
//   }

//   // تحديث سجل يومي
//   Future<bool> updateDayRecord(String farmId, PoultryDayRecord record) async {
//     if (farmId.isEmpty) return false;
    
//     try {
//       _setSaving(true);
//       _setError(null);
      
//       await _farmService.updateDayRecord(farmId, record);
//       _setSaving(false);
//       return true;
//     } catch (e) {
//       _setError('خطأ في تحديث السجل: $e');
//       _setSaving(false);
//       return false;
//     }
//   }

//   // حذف سجل يومي
//   Future<bool> deleteDayRecord(String farmId, String recordId) async {
//     if (farmId.isEmpty) return false;
    
//     try {
//       _setSaving(true);
//       _setError(null);
      
//       await _farmService.deleteDayRecord(farmId, recordId);
//       _setSaving(false);
//       return true;
//     } catch (e) {
//       _setError('خطأ في حذف السجل: $e');
//       _setSaving(false);
//       return false;
//     }
//   }

//   // إضافة عدة سجلات دفعة واحدة
//   Future<bool> addMultipleRecords(String farmId, List<PoultryDayRecord> records) async {
//     if (farmId.isEmpty || records.isEmpty) return false;
    
//     try {
//       _setSaving(true);
//       _setError(null);
      
//       await _farmService.addMultipleDayRecords(farmId, records);
//       _setSaving(false);
//       return true;
//     } catch (e) {
//       _setError('خطأ في إضافة السجلات: $e');
//       _setSaving(false);
//       return false;
//     }
//   }

//   // إنشاء سجلات فارغة لشهر كامل
//   List<PoultryDayRecord> generateEmptyRecordsForMonth(DateTime month) {
//     final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
//     final records = <PoultryDayRecord>[];
    
//     for (int day = 1; day <= daysInMonth; day++) {
//       final date = DateTime(month.year, month.month, day);
//       records.add(PoultryDayRecord(
//         id: '',
//         date: date,
//         age: day,
//         foodKg: 0.0,
//         dead: 0,
//         medicine: '',
//         notes: '',
//         createdAt: DateTime.now(),
//       ));
//     }
    
//     return records;
//   }

//   // البحث في السجلات
//   Future<List<PoultryDayRecord>> searchRecords(String farmId, {
//     DateTime? startDate,
//     DateTime? endDate,
//     String? medicineFilter,
//   }) async {
//     if (farmId.isEmpty) return [];
    
//     try {
//       return await _farmService.searchDayRecords(
//         farmId,
//         startDate: startDate,
//         endDate: endDate,
//         medicineFilter: medicineFilter,
//       );
//     } catch (e) {
//       _setError('خطأ في البحث: $e');
//       return [];
//     }
//   }

//   // مسح جميع السجلات
//   void clearRecords() {
//     _records.clear();
//     notifyListeners();
//   }
// }