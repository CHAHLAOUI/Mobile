// // import 'package:djaj/services/FirebaseService.dart';
// // import 'package:flutter/foundation.dart';
// // import '../models/farm_model.dart';
// // import '../models/gestion_table_model.dart';
// // import '../services/firebase_service.dart';

// // class FarmViewModel extends ChangeNotifier {
// //   List<FarmModel> _farms = [];
// //   List<GestionTableModel> _gestionData = [];
// //   bool _isLoading = false;
// //   bool _isSaving = false;
// //   String? _errorMessage;
// //   String? _currentFarmerId;

// //   // Getters
// //   List<FarmModel> get farms => _farms;
// //   List<GestionTableModel> get gestionData => _gestionData;
// //   bool get isLoading => _isLoading;
// //   bool get isSaving => _isSaving;
// //   String? get errorMessage => _errorMessage;

// //   // Set current farmer
// //   void setCurrentFarmer(String farmerId) {
// //     _currentFarmerId = farmerId;
// //     notifyListeners();
// //   }

// //   // Load farms by farmer
// //   Future<void> loadFarmsByFarmer(String farmerId) async {
// //     _setLoading(true);
// //     _clearError();

// //     try {
// //       _farms = await FirebaseService.getFarmsByFarmer(farmerId);
// //     } catch (e) {
// //       _setError('Erreur lors du chargement des fermes: $e');
// //     } finally {
// //       _setLoading(false);
// //     }
// //   }

// //   // Load gestion data for farm
// //   Future<void> loadGestionDataByFarm(String farmId) async {
// //     _setLoading(true);
// //     _clearError();

// //     try {
// //       _gestionData = await FirebaseService.getGestionTableByFarm(farmId);
// //     } catch (e) {
// //       _setError('Erreur lors du chargement des données de gestion: $e');
// //     } finally {
// //       _setLoading(false);
// //     }
// //   }

// //   // Load gestion data for farm and month
// //   Future<void> loadGestionDataByFarmAndMonth(String farmId, DateTime month) async {
// //     _setLoading(true);
// //     _clearError();

// //     try {
// //       _gestionData = await FirebaseService.getGestionTableByFarmAndMonth(farmId, month);
      
// //       // Ensure we have data for each day of the month
// //       _ensureDataForMonth(farmId, month);
// //     } catch (e) {
// //       _setError('Erreur lors du chargement des données de gestion pour le mois: $e');
// //     } finally {
// //       _setLoading(false);
// //     }
// //   }

// //   // Ensure data for each day of the month
// //   void _ensureDataForMonth(String farmId, DateTime month) {
// //     final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
// //     final existingDates = _gestionData.map((data) => data.date.day).toSet();
    
// //     for (int day = 1; day <= daysInMonth; day++) {
// //       if (!existingDates.contains(day)) {
// //         final date = DateTime(month.year, month.month, day);
// //         _gestionData.add(GestionTableModel(
// //           id: '',
// //           date: date,
// //           age: day,
// //           foodKg: 0,
// //           dead: 0,
// //           medicine: '',
// //           farmId: farmId,
// //           createdAt: DateTime.now(),
// //         ));
// //       }
// //     }
    
// //     // Sort by date
// //     _gestionData.sort((a, b) => a.date.compareTo(b.date));
// //   }

// //   // Add farm
// //   Future<bool> addFarm(FarmModel farm) async {
// //     _clearError();

// //     try {
// //       final farmId = await FirebaseService.addFarm(farm);
// //       final newFarm = farm.copyWith(id: farmId);
// //       _farms.add(newFarm);
// //       notifyListeners();
// //       return true;
// //     } catch (e) {
// //       _setError('Erreur lors de l\'ajout de la ferme: $e');
// //       return false;
// //     }
// //   }

// //   // Update farm
// //   Future<bool> updateFarm(FarmModel farm) async {
// //     _clearError();

// //     try {
// //       await FirebaseService.updateFarm(farm);
// //       final index = _farms.indexWhere((f) => f.id == farm.id);
// //       if (index != -1) {
// //         _farms[index] = farm;
// //       }
// //       notifyListeners();
// //       return true;
// //     } catch (e) {
// //       _setError('Erreur lors de la mise à jour de la ferme: $e');
// //       return false;
// //     }
// //   }

// //   // Delete farm
// //   Future<bool> deleteFarm(String farmId) async {
// //     _clearError();

// //     try {
// //       await FirebaseService.deleteFarm(farmId);
// //       _farms.removeWhere((farm) => farm.id == farmId);
// //       notifyListeners();
// //       return true;
// //     } catch (e) {
// //       _setError('Erreur lors de la suppression de la ferme: $e');
// //       return false;
// //     }
// //   }

// //   // Update gestion data
// //   void updateGestionData(int index, GestionTableModel data) {
// //     if (index < _gestionData.length) {
// //       _gestionData[index] = data;
// //       notifyListeners();
// //     }
// //   }

// //   // Save gestion data
// //   Future<bool> saveGestionData(String farmId) async {
// //     _setSaving(true);
// //     _clearError();

// //     try {
// //       await FirebaseService.saveGestionTableBatch(farmId, _gestionData);
// //       return true;
// //     } catch (e) {
// //       _setError('Erreur lors de la sauvegarde des données de gestion: $e');
// //       return false;
// //     } finally {
// //       _setSaving(false);
// //     }
// //   }

// //   // Get farm statistics
// //   Future<Map<String, dynamic>> getFarmStatistics(String farmId) async {
// //     try {
// //       return await FirebaseService.getFarmStatistics(farmId);
// //     } catch (e) {
// //       _setError('Erreur lors du calcul des statistiques: $e');
// //       return {};
// //     }
// //   }

// //   // Helper methods
// //   void _setLoading(bool loading) {
// //     _isLoading = loading;
// //     notifyListeners();
// //   }

// //   void _setSaving(bool saving) {
// //     _isSaving = saving;
// //     notifyListeners();
// //   }

// //   void _setError(String error) {
// //     _errorMessage = error;
// //     notifyListeners();
// //   }

// //   void _clearError() {
// //     _errorMessage = null;
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import '../services/farm_firestore_service.dart';
// import '../models/farm_model.dart';

// class FarmViewModel extends ChangeNotifier {
//   final FarmFirestoreService _firestoreService = FarmFirestoreService();

//   List<Farm> _farms = [];
//   bool _isLoading = false;
//   String? _errorMessage;
//   String? _selectedFarmId;

//   List<Farm> get farms => _farms;
//   bool get isLoading => _isLoading;
//   String? get errorMessage => _errorMessage;
//   String? get selectedFarmId => _selectedFarmId;

//   // Load farms for current user
//   void loadFarms() {
//     _isLoading = true;
//     _errorMessage = null;
//     notifyListeners();

//     try {
//       _firestoreService.getFarms().listen(
//         (QuerySnapshot snapshot) {
//           _farms = snapshot.docs.map((doc) => Farm.fromFirestore(doc)).toList();
//           _isLoading = false;
//           _errorMessage = null;
//           notifyListeners();
//         },
//         onError: (error) {
//           _errorMessage = 'خطأ في تحميل المزارع: $error';
//           _isLoading = false;
//           notifyListeners();
//         },
//       );
//     } catch (e) {
//       _errorMessage = 'خطأ في الاتصال: $e';
//       _isLoading = false;
//       notifyListeners();
//     }
//   }

//   // Add new farm
//   Future<bool> addFarm({
//     required String farmName,
//     required String location,
//     required String ville,
//     String? description,
//     FarmType farmType = FarmType.broiler,
//   }) async {
//     try {
//       _isLoading = true;
//       _errorMessage = null;
//       notifyListeners();

//       String? farmId = await _firestoreService.addFarm(
//         farmName: farmName,
//         location: location,
//         ville: ville,
//         description: description,
//         farmType: farmType,
//       );

//       _isLoading = false;
      
//       if (farmId != null) {
//         _errorMessage = null;
//         notifyListeners();
//         return true;
//       } else {
//         _errorMessage = 'فشل في إضافة المزرعة';
//         notifyListeners();
//         return false;
//       }
//     } catch (e) {
//       _isLoading = false;
//       _errorMessage = 'خطأ في إضافة المزرعة: $e';
//       notifyListeners();
//       return false;
//     }
//   }

//   // Update farm
//   Future<bool> updateFarm(String farmId, Map<String, dynamic> updates) async {
//     try {
//       _isLoading = true;
//       _errorMessage = null;
//       notifyListeners();

//       bool success = await _firestoreService.updateFarm(farmId, updates);

//       _isLoading = false;
      
//       if (success) {
//         _errorMessage = null;
//         notifyListeners();
//         return true;
//       } else {
//         _errorMessage = 'فشل في تحديث المزرعة';
//         notifyListeners();
//         return false;
//       }
//     } catch (e) {
//       _isLoading = false;
//       _errorMessage = 'خطأ في تحديث المزرعة: $e';
//       notifyListeners();
//       return false;
//     }
//   }

//   // Delete farm
//   Future<bool> deleteFarm(String farmId) async {
//     try {
//       _isLoading = true;
//       _errorMessage = null;
//       notifyListeners();

//       bool success = await _firestoreService.deleteFarm(farmId);

//       _isLoading = false;
      
//       if (success) {
//         _errorMessage = null;
//         notifyListeners();
//         return true;
//       } else {
//         _errorMessage = 'فشل في حذف المزرعة';
//         notifyListeners();
//         return false;
//       }
//     } catch (e) {
//       _isLoading = false;
//       _errorMessage = 'خطأ في حذف المزرعة: $e';
//       notifyListeners();
//       return false;
//     }
//   }

//   // Select farm for operations
//   void selectFarm(String farmId) {
//     _selectedFarmId = farmId;
//     notifyListeners();
//   }

//   // Activate farm
//   Future<bool> activateFarm({
//     required String farmId,
//     required int chickenCount,
//     required DateTime startDate,
//   }) async {
//     try {
//       _isLoading = true;
//       _errorMessage = null;
//       notifyListeners();

//       bool success = await _firestoreService.activateFarm(
//         farmId: farmId,
//         chickenCount: chickenCount,
//         startDate: startDate,
//       );

//       _isLoading = false;
      
//       if (success) {
//         _errorMessage = null;
//         notifyListeners();
//         return true;
//       } else {
//         _errorMessage = 'فشل في تفعيل المزرعة';
//         notifyListeners();
//         return false;
//       }
//     } catch (e) {
//       _isLoading = false;
//       _errorMessage = 'خطأ في تفعيل المزرعة: $e';
//       notifyListeners();
//       return false;
//     }
//   }

//   // Deactivate farm
//   Future<bool> deactivateFarm(String farmId) async {
//     try {
//       _isLoading = true;
//       _errorMessage = null;
//       notifyListeners();

//       bool success = await _firestoreService.deactivateFarm(farmId);

//       _isLoading = false;
      
//       if (success) {
//         _errorMessage = null;
//         notifyListeners();
//         return true;
//       } else {
//         _errorMessage = 'فشل في إلغاء تفعيل المزرعة';
//         notifyListeners();
//         return false;
//       }
//     } catch (e) {
//       _isLoading = false;
//       _errorMessage = 'خطأ في إلغاء تفعيل المزرعة: $e';
//       notifyListeners();
//       return false;
//     }
//   }

//   // Get farm statistics
//   Future<Map<String, dynamic>> getFarmStatistics(String farmId) async {
//     try {
//       return await _firestoreService.getFarmStatistics(farmId);
//     } catch (e) {
//       _errorMessage = 'خطأ في جلب إحصائيات المزرعة: $e';
//       notifyListeners();
//       return {
//         'totalRecords': 0,
//         'totalFeed': 0.0,
//         'totalDeaths': 0,
//         'averageFeedPerDay': 0.0,
//       };
//     }
//   }

//   // Search farms
//   Future<List<Farm>> searchFarms(String query) async {
//     try {
//       return await _firestoreService.searchFarms(query);
//     } catch (e) {
//       _errorMessage = 'خطأ في البحث: $e';
//       notifyListeners();
//       return [];
//     }
//   }

//   // Get farm by ID
//   Future<Farm?> getFarm(String farmId) async {
//     try {
//       return await _firestoreService.getFarm(farmId);
//     } catch (e) {
//       _errorMessage = 'خطأ في جلب بيانات المزرعة: $e';
//       notifyListeners();
//       return null;
//     }
//   }

//   // Clear error message
//   void clearError() {
//     _errorMessage = null;
//     notifyListeners();
//   }

//   // Get total statistics for all farms
//   Map<String, dynamic> get totalStatistics {
//     int totalFarms = _farms.length;
//     int activeFarms = _farms.where((farm) => farm.status == FarmStatus.active).length;
//     int inactiveFarms = _farms.where((farm) => farm.status == FarmStatus.inactive).length;
//     int totalChickens = _farms.fold(0, (sum, farm) => sum + farm.chickenCount);

//     return {
//       'totalFarms': totalFarms,
//       'activeFarms': activeFarms,
//       'inactiveFarms': inactiveFarms,
//       'totalChickens': totalChickens,
//     };
//   }
// }