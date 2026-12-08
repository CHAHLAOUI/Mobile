import 'package:djaj/services/farm_firestore_service.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/client_data.dart';
import '../models/client_model.dart';

class ClientListViewModel extends ChangeNotifier {
  final ClientFirestoreService _firestoreService = ClientFirestoreService();

  List<ClientData> _allClients = [];
  List<ClientData> _filteredClients = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  // Getters
  List<ClientData> get allClients => _allClients;
  List<ClientData> get filteredClients => _filteredClients;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  // Statistics
  int get totalClients => _allClients.length;
  int get totalOrders => _allClients.fold(0, (sum, client) => sum + client.totalOrders);

  // Initialize data and user document
  Future<void> initializeData() async {
    await _firestoreService.initializeUserDocument();
    await loadClients();
  }

  // Load clients from Firestore
  Future<void> loadClients() async {
    if (!_firestoreService.isUserAuthenticated) {
      _errorMessage = 'يجب تسجيل الدخول أولاً';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _firestoreService.getClients().listen(
        (QuerySnapshot snapshot) {
          _allClients = snapshot.docs.map((doc) {
            // Convert from ClientModel to ClientData
            final clientModel = ClientModel.fromFirestore(doc);
            return ClientData(
              id: clientModel.id,
              name: clientModel.clientName,
              phone: clientModel.clientPhone,
              city: clientModel.ville,
              lastVisit: DateTime.now(),
              totalOrders: 0, // Default value since not in new model
              createdAt: clientModel.createdAt,
              updatedAt: clientModel.updatedAt,
            );
          }).toList();
          
          _applySearchFilter();
          _isLoading = false;
          _errorMessage = null;
          notifyListeners();
        },
        onError: (error) {
          _errorMessage = 'خطأ في تحميل العملاء: $error';
          _isLoading = false;
          notifyListeners();
        },
      );
    } catch (e) {
      _errorMessage = 'خطأ في الاتصال: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add new client
  Future<bool> addClient(ClientData client) async {
    try {
      _errorMessage = null;
      
      final clientWithTimestamps = client.copyWith(
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final clientId = await _firestoreService.addClient(clientWithTimestamps);
      
      if (clientId != null) {
        _errorMessage = null;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'فشل في إضافة العميل';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'خطأ في إضافة العميل: $e';
      notifyListeners();
      return false;
    }
  }

  // Update client
  Future<bool> updateClient(ClientData client) async {
    try {
      _errorMessage = null;
      
      final updatedClient = client.copyWith(
        updatedAt: DateTime.now(),
      );

      final success = await _firestoreService.updateClient(client.id, updatedClient);
      
      if (success) {
        _errorMessage = null;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'فشل في تحديث العميل';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'خطأ في تحديث العميل: $e';
      notifyListeners();
      return false;
    }
  }

  // Delete client
  Future<bool> deleteClient(String clientId) async {
    try {
      _errorMessage = null;
      
      final success = await _firestoreService.deleteClient(clientId);
      
      if (success) {
        _errorMessage = null;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'فشل في حذف العميل';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'خطأ في حذف العميل: $e';
      notifyListeners();
      return false;
    }
  }

  // Search clients
  void searchClients(String query) {
    _searchQuery = query;
    _applySearchFilter();
    notifyListeners();
  }

  // Clear search
  void clearSearch() {
    _searchQuery = '';
    _applySearchFilter();
    notifyListeners();
  }

  // Apply search filter
  void _applySearchFilter() {
    if (_searchQuery.isEmpty) {
      _filteredClients = List.from(_allClients);
    } else {
      _filteredClients = _allClients.where((client) {
        return client.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
               client.phone.contains(_searchQuery) ||
               client.city.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }
  }

  // Get client by ID
  // Future<ClientData?> getClientById(String clientId) async {
  //   return await _firestoreService.getClientById(clientId);
  // }

  // Update client orders
  Future<bool> updateClientOrders(String clientId, int newOrderCount) async {
    try {
      final success = await _firestoreService.updateClientOrders(clientId, newOrderCount);
      if (success) {
        // Refresh the client list to show updated data
        await loadClients();
      }
      return success;
    } catch (e) {
      _errorMessage = 'خطأ في تحديث طلبات العميل: $e';
      notifyListeners();
      return false;
    }
  }

  // Get statistics
  // Future<Map<String, dynamic>> getStatistics() async {
  //   return await _firestoreService.getClientStatistics();
  // }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Clear all data
  void clearData() {
    _allClients.clear();
    _filteredClients.clear();
    _searchQuery = '';
    _errorMessage = null;
    notifyListeners();
  }
}
