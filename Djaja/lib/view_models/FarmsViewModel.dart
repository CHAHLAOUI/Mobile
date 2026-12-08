import 'package:flutter/foundation.dart';
import 'package:djaj/BarNavigation/firebase_serv.dart';
import 'package:djaj/models/day_record.dart';
import 'package:djaj/models/farm_model.dart';
import 'package:djaj/models/user_model.dart';

enum FarmFilter { all, active, inactive, closed }

class FarmsViewModel extends ChangeNotifier {
  // Private variables
  List<Farm> _farms = [];
  Map<String, String> _farmerNamesById = {};
  Map<String, dynamic> _globalStats = {};
  bool _isLoading = false;
  String? _errorMessage;
  FarmFilter _selectedFilter = FarmFilter.all;

  // Getters
  List<Farm> get farms => _farms;
  Map<String, String> get farmerNamesById => _farmerNamesById;
  Map<String, dynamic> get globalStats => _globalStats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  FarmFilter get selectedFilter => _selectedFilter;

  // Filtered farms based on selected filter
  List<Farm> get filteredFarms {
    switch (_selectedFilter) {
      case FarmFilter.active:
        return _farms.where((f) => f.farmStatus == FarmStatus.active).toList();
      case FarmFilter.inactive:
        return _farms.where((f) => f.farmStatus == FarmStatus.inactive).toList();
      case FarmFilter.closed:
        return _farms.where((f) => f.farmStatus == FarmStatus.closed).toList();
      case FarmFilter.all:
      default:
        return _farms;
    }
  }

  // Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Set error message
  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  // Set filter
  void setFilter(FarmFilter filter) {
    if (_selectedFilter != filter) {
      _selectedFilter = filter;
      notifyListeners();
    }
  }

  // Load farms and farmers
  Future<void> loadFarmsAndFarmers() async {
    _setLoading(true);
    _setError(null);

    try {
      // Load farms first
      final loadedFarms = await FirebaseService.getFarms();
      
      // Load farmers in parallel
      final farmerUsers = await FirebaseService.getUsersByRole("farmer");
      
      // Update farms and farmers
      _farms = loadedFarms;
      _farmerNamesById = {
        for (var farmer in farmerUsers) farmer.id: farmer.fullName
      };
      
      // Calculate global stats asynchronously
      _calculateGlobalStatsAsync(loadedFarms);
      
      _setLoading(false);
      
    } catch (e) {
      debugPrint('Error loading farms: $e');
      _farms = [];
      _farmerNamesById = {};
      _globalStats = _getEmptyStats();
      _setError('Failed to load farms: ${e.toString()}');
      _setLoading(false);
    }
  }

  // Calculate global stats asynchronously
  void _calculateGlobalStatsAsync(List<Farm> farms) async {
    try {
      final stats = await _calculateTotalStats(farms);
      _globalStats = stats;
      notifyListeners();
    } catch (e) {
      debugPrint('Error calculating global stats: $e');
      _globalStats = _getEmptyStats();
      notifyListeners();
    }
  }

  // Helper method to get empty stats
  Map<String, dynamic> _getEmptyStats() {
    return {
      'totalFeed': 0.0,
      'totalDeadChickens': 0,
      'liveChickens': 0,
      'totalChickens': 0,
    };
  }

  // Calculate total statistics
  Future<Map<String, dynamic>> _calculateTotalStats(List<Farm> farms) async {
    double totalFood = 0;
    int totalDead = 0;
    int totalLiveChickens = 0;
    int totalChickensStart = 0;
    
    // Process farms in smaller batches to avoid overwhelming Firebase
    const batchSize = 5;
    for (int i = 0; i < farms.length; i += batchSize) {
      final batch = farms.skip(i).take(batchSize);
      final futures = batch.map((farm) => _processFarmStats(farm)).toList();
      
      try {
        final results = await Future.wait(futures, eagerError: false);
        
        for (final result in results) {
          if (result != null) {
            totalFood += result['food'] ?? 0.0;
            totalDead += (result['dead'] ?? 0) as int;
            totalLiveChickens += (result['live'] ?? 0) as int;
            totalChickensStart += (result['total'] ?? 0) as int;
          }
        }
      } catch (e) {
        debugPrint('Error processing batch: $e');
      }
    }
    
    return {
      'totalFeed': totalFood,
      'totalDeadChickens': totalDead,
      'liveChickens': totalLiveChickens,
      'totalChickens': totalChickensStart,
    };
  }

  // Process individual farm stats
  Future<Map<String, dynamic>?> _processFarmStats(Farm farm) async {
    try {
      final dayRecords = await FirebaseService.getDayRecords(farm.id);
      
      final monthlyFood = dayRecords.fold(0.0, (sum, record) => sum + (record.foodKg ?? 0.0));
      final monthlyDeaths = dayRecords.fold(0, (sum, record) => sum + (record.dead ?? 0));
      
      int currentLiveChickens = (farm.nombrePoulet ?? 0) - monthlyDeaths;
      if (currentLiveChickens < 0) currentLiveChickens = 0;
      
      final totalChickensStartFarm = (farm.nombrePoulet ?? 0) + (farm.nombrePouletMort ?? 0);
      
      return {
        'food': monthlyFood,
        'dead': monthlyDeaths,
        'live': currentLiveChickens,
        'total': totalChickensStartFarm,
      };
    } catch (e) {
      debugPrint('Error calculating stats for farm ${farm.id}: $e');
      return null;
    }
  }

  // Delete farm
  Future<bool> deleteFarm(Farm farm) async {
    try {
      await FirebaseService.deleteFarm(farm.id);
      
      // Remove farm from local list
      _farms.removeWhere((f) => f.id == farm.id);
      
      // Recalculate stats
      _calculateGlobalStatsAsync(_farms);
      
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error deleting farm: $e');
      _setError('Failed to delete farm: ${e.toString()}');
      return false;
    }
  }

  // Get supervisor names
  String getSupervisorNames(List<String> ids) {
    final names = ids
        .map((id) => _farmerNamesById[id])
        .where((name) => name != null)
        .cast<String>()
        .toList();
    return names.isEmpty ? 'Unknown Supervisor' : names.join('، ');
  }

  // Clear error
  void clearError() {
    _setError(null);
  }
}