import 'package:djaj/models/buyer_farmer_model.dart';
import 'package:flutter/foundation.dart';
import '../services/buyer_service.dart';

enum BuyerViewState { idle, loading, error, success }

class BuyerViewModel extends ChangeNotifier {
  final BuyerService _buyerService = BuyerService();

  // Farm ID - required for operations
  String? _farmId;
  
  String? get farmId => _farmId;

  // État de la vue
  BuyerViewState _state = BuyerViewState.idle;
  BuyerViewState get state => _state;

  // Liste des acheteurs
  List<Buyer> _buyers = [];
  List<Buyer> get buyers => _buyers;

  // Acheteurs filtrés pour la recherche
  List<Buyer> _filteredBuyers = [];
  List<Buyer> get filteredBuyers => _filteredBuyers;

  // Statistiques globales
  Map<String, dynamic> _globalStats = {};
  Map<String, dynamic> get globalStats => _globalStats;

  // Messages d'erreur
  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  // État du chargement
  bool get isLoading => _state == BuyerViewState.loading;

  // Terme de recherche
  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  // Set farm ID only
  void setFarmId(String farmId) {
    _farmId = farmId;
  }

  // Vérifier que l'ID de la ferme est défini
  bool _validateFarmId() {
    if (_farmId == null || _farmId!.isEmpty) {
      _setError('معرف المزرعة غير محدد');
      return false;
    }
    return true;
  }

  // Initialiser le ViewModel
  void initialize(String farmId) {
    setFarmId(farmId);
    loadBuyers();
    loadGlobalStats();
  }

  // Définir l'état
  void _setState(BuyerViewState newState) {
    _state = newState;
    notifyListeners();
  }

  // Définir l'erreur
  void _setError(String message) {
    _errorMessage = message;
    _setState(BuyerViewState.error);
  }

  // Charger tous les acheteurs
  Future<void> loadBuyers() async {
    if (!_validateFarmId()) return;
    
    try {
      _setState(BuyerViewState.loading);
      _buyers = await _buyerService.getAllBuyers(_farmId!);
      _filteredBuyers = _buyers;
      _setState(BuyerViewState.success);
    } catch (e) {
      _setError(e.toString());
    }
  }

  // Écouter les changements en temps réel
  void listenToBuyers() {
    if (!_validateFarmId()) return;
    
    _buyerService.getBuyersStream(_farmId!).listen(
      (buyers) {
        _buyers = buyers;
        _applySearchFilter();
        _setState(BuyerViewState.success);
      },
      onError: (error) {
        _setError(error.toString());
      },
    );
  }

  // Charger les statistiques globales
  Future<void> loadGlobalStats() async {
    if (!_validateFarmId()) return;
    
    try {
      _globalStats = await _buyerService.getGlobalStats(_farmId!);
      notifyListeners();
    } catch (e) {
      debugPrint('خطأ في تحميل الإحصائيات: $e');
    }
  }

  // Ajouter un nouvel acheteur
  Future<bool> addBuyer({
    required String name,
    String phone = '',
  }) async {
    if (!_validateFarmId()) return false;
    
    try {
      _setState(BuyerViewState.loading);
      
      if (name.trim().isEmpty) {
        _setError('اسم المشتري مطلوب');
        return false;
      }

      await _buyerService.addBuyer(
        farmId: _farmId!,
        name: name.trim(), 
        phone: phone.trim(),
      );
      
      await loadBuyers();
      await loadGlobalStats();
      
      _setState(BuyerViewState.success);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Mettre à jour un acheteur
  Future<bool> updateBuyer(Buyer buyer) async {
    if (!_validateFarmId()) return false;
    
    try {
      await _buyerService.updateBuyer(_farmId!, buyer);
      await loadBuyers();
      await loadGlobalStats();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Supprimer un acheteur
  Future<bool> deleteBuyer(String buyerId) async {
    if (!_validateFarmId()) return false;
    
    try {
      _setState(BuyerViewState.loading);
      await _buyerService.deleteBuyer(_farmId!, buyerId);
      await loadBuyers();
      await loadGlobalStats();
      _setState(BuyerViewState.success);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Ajouter un achat à un acheteur
  Future<bool> addPurchase({
    required String buyerId,
    required double weight,
    required int chickenCount,
  }) async {
    if (!_validateFarmId()) return false;
    
    try {
      // Validation
      if (weight <= 0 || chickenCount <= 0) {
        _setError('الوزن وعدد الدجاج يجب أن يكون أكبر من صفر');
        return false;
      }

      // Call service to add purchase
      await _buyerService.addPurchaseToBuyer(
        farmId: _farmId!,
        buyerId: buyerId,
        weight: weight,
        chickenCount: chickenCount,
      );

      // Reload buyers and stats
      await loadBuyers();
      await loadGlobalStats();

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Supprimer un achat
  Future<bool> removePurchase({
    required String buyerId,
    required String purchaseId,
  }) async {
    if (!_validateFarmId()) return false;
    
    try {
      await _buyerService.removePurchaseFromBuyer(
        farmId: _farmId!,
        buyerId: buyerId,
        purchaseId: purchaseId,
      );
      
      await loadBuyers();
      await loadGlobalStats();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Mettre à jour un achat
  Future<bool> updatePurchase({
    required String buyerId,
    required Purchase purchase,
  }) async {
    if (!_validateFarmId()) return false;
    
    try {
      await _buyerService.updatePurchase(
        farmId: _farmId!,
        buyerId: buyerId,
        updatedPurchase: purchase,
      );
      
      await loadBuyers();
      await loadGlobalStats();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Rechercher des acheteurs
  void searchBuyers(String query) {
    _searchQuery = query.toLowerCase();
    _applySearchFilter();
  }

  // Appliquer le filtre de recherche
  void _applySearchFilter() {
    if (_searchQuery.isEmpty) {
      _filteredBuyers = _buyers;
    } else {
      _filteredBuyers = _buyers.where((buyer) {
        return buyer.name.toLowerCase().contains(_searchQuery) ||
               buyer.phone.contains(_searchQuery);
      }).toList();
    }
    notifyListeners();
  }

  // Effacer la recherche
  void clearSearch() {
    _searchQuery = '';
    _filteredBuyers = _buyers;
    notifyListeners();
  }

  // Obtenir un acheteur par ID
  Buyer? getBuyerById(String id) {
    try {
      return _buyers.firstWhere((buyer) => buyer.id == id);
    } catch (e) {
      return null;
    }
  }

  // Trier les acheteurs
  void sortBuyers({
    required String sortBy, // 'name', 'totalWeight', 'totalChickens', 'createdAt'
    bool ascending = true,
  }) {
    switch (sortBy) {
      case 'name':
        _filteredBuyers.sort((a, b) => ascending 
          ? a.name.compareTo(b.name)
          : b.name.compareTo(a.name));
        break;
      case 'totalWeight':
        _filteredBuyers.sort((a, b) => ascending
          ? a.totalWeight.compareTo(b.totalWeight)
          : b.totalWeight.compareTo(a.totalWeight));
        break;
      case 'totalChickens':
        _filteredBuyers.sort((a, b) => ascending
          ? a.totalChickens.compareTo(b.totalChickens)
          : b.totalChickens.compareTo(a.totalChickens));
        break;
      case 'createdAt':
        _filteredBuyers.sort((a, b) => ascending
          ? (a.createdAt ?? DateTime(0)).compareTo(b.createdAt ?? DateTime(0))
          : (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
        break;
    }
    notifyListeners();
  }

  // Actualiser les données
  Future<void> refresh() async {
    await loadBuyers();
    await loadGlobalStats();
  }

  // Effacer l'erreur
  void clearError() {
    _errorMessage = '';
    if (_state == BuyerViewState.error) {
      _setState(BuyerViewState.idle);
    }
  }

  @override
  void dispose() {
    super.dispose();
  }
}