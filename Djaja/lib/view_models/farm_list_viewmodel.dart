// import 'package:djaj/services/firebase_service_farmer.dart' show FirebaseService;
// import 'package:flutter/foundation.dart';
// import '../models/farm_model.dart';
// import '../models/day_record.dart';
// import '../models/farm_statistics.dart';
// import '../services/firebase_service.dart';

// enum FarmFilter { all, active, inactive, closed }

// class FarmListViewModel extends ChangeNotifier {
//   // Private fields
//   List<Farm> _farms = [];
//   Map<String, String> _farmerNamesById = {};
//   FarmStatistics _statistics = FarmStatistics.empty();
//   bool _isLoading = false;
//   String? _errorMessage;
//   FarmFilter _selectedFilter = FarmFilter.all;

//   // Getters
//   List<Farm> get farms => _farms;
//   Map<String, String> get farmerNamesById => _farmerNamesById;
//   FarmStatistics get statistics => _statistics;
//   bool get isLoading => _isLoading;
//   String? get errorMessage => _errorMessage;
//   FarmFilter get selectedFilter => _selectedFilter;

//   // Filtered farms based on selected filter
//   List<Farm> get filteredFarms {
//     switch (_selectedFilter) {
//       case FarmFilter.active:
//         return _farms.where((f) => f.farmStatus == FarmStatus.active).toList();
//       case FarmFilter.inactive:
//         return _farms.where((f) => f.farmStatus == FarmStatus.inactive).toList();
//       case FarmFilter.closed:
//         return _farms.where((f) => f.farmStatus == FarmStatus.closed).toList();
//       case FarmFilter.all:
//       default:
//         return _farms;
//     }
//   }

//   // Set filter
//   void setFilter(FarmFilter filter) {
//     _selectedFilter = filter;
//     notifyListeners();
//   }

//   // Load farms and calculate statistics from day records
//   Future<void> loadFarmsAndCalculateStatistics() async {
//     _setLoading(true);
//     _clearError();

//     try {
//       // جلب جميع المزارع
//       final loadedFarms = await FirebaseService.getFarms();
      
//       // جلب أسماء المزارعين
//       final farmerUsers = await FirebaseService.getUsersByRole("farmer");
//       final farmerNames = <String, String>{
//         for (var farmer in farmerUsers) farmer['id']: farmer['fullName']
//       };

//       final statistics = await _calculateStatisticsFromDayRecords(loadedFarms);

//       _farms = loadedFarms;
//       _farmerNamesById = farmerNames;
//       _statistics = statistics;
      
//     } catch (e) {
//       _setError('فشل تحميل البيانات: ${e.toString()}');
//     } finally {
//       _setLoading(false);
//     }
//   }

//   Future<FarmStatistics> _calculateStatisticsFromDayRecords(List<Farm> farms) async {
//     double totalFeed = 0;
//     int totalDeadChickens = 0;
//     int totalLiveChickens = 0;

//     for (final farm in farms) {
//       try {
//         // جلب جميع السجلات اليومية لكل مزرعة
//         final dayRecords = await FirebaseService.getDayRecords(farm.id);
        
//         // حساب مجموع العلف والدجاج الميت من السجلات اليومية
//         final farmFeedTotal = dayRecords.fold<double>(0, (sum, record) => sum + record.foodKg);
//         final farmDeadTotal = dayRecords.fold<int>(0, (sum, record) => sum + record.dead);
        
//         totalFeed += farmFeedTotal;
//         totalDeadChickens += farmDeadTotal;
        
//         // الدجاج الحي من بيانات المزرعة (أو يمكن حسابه من السجلات)
//         totalLiveChickens += farm.nombrePoulet;
        
//       } catch (e) {
//         // في حالة فشل جلب السجلات لمزرعة معينة، استخدم البيانات الموجودة في المزرعة
//         totalFeed += (farm.quantiteAliment ?? 0).toDouble();
//         totalDeadChickens += farm.nombrePouletMort ?? 0;
//         totalLiveChickens += farm.nombrePoulet;
//       }
//     }

//     return FarmStatistics(
//       totalFeed: totalFeed,
//       totalDeadChickens: totalDeadChickens,
//       liveChickens: totalLiveChickens,
//       totalChickens: totalLiveChickens + totalDeadChickens,
//       totalFarms: farms.length,
//     );
//   }

//   // Delete farm
//   Future<bool> deleteFarm(Farm farm) async {
//     try {
//       await FirebaseService.deleteFarm(farm.id);
//       await loadFarmsAndCalculateStatistics(); // Reload data
//       return true;
//     } catch (e) {
//       _setError('فشل حذف المزرعة: ${e.toString()}');
//       return false;
//     }
//   }

//   // Get supervisor names
//   String getSupervisorNames(List<String> ids) {
//     final names = ids
//         .map((id) => _farmerNamesById[id])
//         .where((name) => name != null)
//         .toList();
//     return names.isEmpty ? 'غير معروف' : names.join('، ');
//   }

//   // Private helper methods
//   void _setLoading(bool loading) {
//     _isLoading = loading;
//     notifyListeners();
//   }

//   void _setError(String error) {
//     _errorMessage = error;
//     notifyListeners();
//   }

//   void _clearError() {
//     _errorMessage = null;
//   }
// }
