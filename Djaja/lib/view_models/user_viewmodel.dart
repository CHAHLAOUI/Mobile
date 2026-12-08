// import 'package:djaj/services/FirebaseService.dart';
// import 'package:flutter/foundation.dart';
// import '../models/user_model.dart';
// import '../services/firebase_service.dart';

// class UserViewModel extends ChangeNotifier {
//   List<UserModel> _users = [];
//   UserModel? _currentUser;
//   bool _isLoading = false;
//   String? _errorMessage;

//   // Getters
//   List<UserModel> get users => _users;
//   UserModel? get currentUser => _currentUser;
//   bool get isLoading => _isLoading;
//   String? get errorMessage => _errorMessage;

//   // Set current user
//   void setCurrentUser(UserModel? user) {
//     _currentUser = user;
//     notifyListeners();
//   }

//   // Load all users
//   Future<void> loadUsers() async {
//     _setLoading(true);
//     _clearError();

//     try {
//       _users = await FirebaseService.getUsers();
//     } catch (e) {
//       _setError('Erreur lors du chargement des utilisateurs: $e');
//     } finally {
//       _setLoading(false);
//     }
//   }

//   // Load user by ID
//   Future<void> loadUserById(String userId) async {
//     _setLoading(true);
//     _clearError();

//     try {
//       _currentUser = await FirebaseService.getUserById(userId);
//     } catch (e) {
//       _setError('Erreur lors du chargement de l\'utilisateur: $e');
//     } finally {
//       _setLoading(false);
//     }
//   }

//   // Add new user
//   Future<bool> addUser(UserModel user) async {
//     _clearError();

//     try {
//       final userId = await FirebaseService.addUser(user);
//       final newUser = user.copyWith(id: userId);
//       _users.add(newUser);
//       notifyListeners();
//       return true;
//     } catch (e) {
//       _setError('Erreur lors de l\'ajout de l\'utilisateur: $e');
//       return false;
//     }
//   }

//   // Update user
//   Future<bool> updateUser(UserModel user) async {
//     _clearError();

//     try {
//       await FirebaseService.updateUser(user);
//       final index = _users.indexWhere((u) => u.id == user.id);
//       if (index != -1) {
//         _users[index] = user;
//       }
//       if (_currentUser?.id == user.id) {
//         _currentUser = user;
//       }
//       notifyListeners();
//       return true;
//     } catch (e) {
//       _setError('Erreur lors de la mise à jour de l\'utilisateur: $e');
//       return false;
//     }
//   }

//   // Delete user
//   Future<bool> deleteUser(String userId) async {
//     _clearError();

//     try {
//       await FirebaseService.deleteUser(userId);
//       _users.removeWhere((user) => user.id == userId);
//       if (_currentUser?.id == userId) {
//         _currentUser = null;
//       }
//       notifyListeners();
//       return true;
//     } catch (e) {
//       _setError('Erreur lors de la suppression de l\'utilisateur: $e');
//       return false;
//     }
//   }

//   // Helper methods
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
