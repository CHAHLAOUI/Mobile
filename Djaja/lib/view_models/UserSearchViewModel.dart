// import 'package:Djaj/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:djaj/models/user_model.dart';


class UserSearchViewModel extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  List<UserModel> _allUsers = [];
  List<UserModel> _filteredUsers = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _selectedRole = '';
  
  List<UserModel> get users => _filteredUsers;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get selectedRole => _selectedRole;
  
  // Liste des rôles disponibles pour le filtre - MODIFIÉ
  final List<String> availableRoles = ['', 'buyer', 'farmer'];
  
  UserSearchViewModel() {
    loadUsers();
  }
  
  Future<void> loadUsers() async {
    setState(true);
    try {
      final QuerySnapshot snapshot = await _firestore.collection('users').get();
      
      _allUsers = snapshot.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .toList();
      
      _applyFilters();
    } catch (e) {
      print('Erreur lors du chargement des utilisateurs: $e');
      _allUsers = [];
      _filteredUsers = [];
    } finally {
      setState(false);
    }
  }
  
  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
  }
  
  void setRoleFilter(String role) {
    _selectedRole = role;
    _applyFilters();
  }
void _applyFilters() {
  _filteredUsers = _allUsers.where((user) {
    final matchesSearch = _searchQuery.isEmpty ||
        user.firstName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        user.lastName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        user.fullName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        user.phoneNumber.contains(_searchQuery);

    final matchesRole = _selectedRole.isEmpty || user.role.toString().split('.').last == _selectedRole;

    return matchesSearch && matchesRole;
  }).toList();

  notifyListeners();
}

  void clearFilters() {
    _searchQuery = '';
    _selectedRole = '';
    _filteredUsers = List.from(_allUsers);
    notifyListeners();
  }
  
  void setState(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  // Recherche en temps réel dans Firestore
  Future<void> searchUsersRealtime(String query, String role) async {
    setState(true);
    
    try {
      Query usersQuery = _firestore.collection('users');
      
      // Appliquer le filtre de rôle si spécifié
      if (role.isNotEmpty) {
        usersQuery = usersQuery.where('role', isEqualTo: role);
      }
      
      // Limiter le nombre de résultats pour des performances optimales
      usersQuery = usersQuery.limit(20);
      
      final QuerySnapshot snapshot = await usersQuery.get();
      
      final List<UserModel> users = snapshot.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .where((user) {
            // Filtre côté client pour la recherche textuelle
            return query.isEmpty ||
                user.firstName.toLowerCase().contains(query.toLowerCase()) ||
                user.lastName.toLowerCase().contains(query.toLowerCase()) ||
                user.fullName.toLowerCase().contains(query.toLowerCase()) ||
                user.phoneNumber.contains(query);
          })
          .toList();
      
      _filteredUsers = users;
    } catch (e) {
      print('Erreur lors de la recherche en temps réel: $e');
      _filteredUsers = [];
    } finally {
      setState(false);
    }
  }

  // Méthode pour obtenir le nombre d'utilisateurs par rôle
  Map<String, int> getUserCountByRole() {
    final Map<String, int> counts = {'buyer': 0, 'farmer': 0};
    
    for (final user in _allUsers) {
      final roleKey = user.role.toString().split('.').last; // Convert enum to String
      if (counts.containsKey(roleKey)) {
        counts[roleKey] = counts[roleKey]! + 1;
      }
    }
    
    return counts;
  }
}