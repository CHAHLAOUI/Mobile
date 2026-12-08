// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:djaj/models/user_model.dart';
// import 'dart:io';
// import 'package:image_picker/image_picker.dart';
// import 'package:path/path.dart' as path;

// class UserViewModel extends ChangeNotifier {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final FirebaseStorage _storage = FirebaseStorage.instance;
//   final ImagePicker _picker = ImagePicker();
  
//   UserModel? _currentUser;
//   bool _isLoading = false;
//   String? _error;
//   File? _profileImageFile;
//   bool _isUploadingImage = false;

//   // Getters
//   UserModel? get currentUser => _currentUser;
//   bool get isLoading => _isLoading;
//   String? get error => _error;
//   File? get profileImageFile => _profileImageFile;
//   bool get isUploadingImage => _isUploadingImage;
//   bool get hasError => _error != null;

//   // Setters privés
//   void setLoading(bool loading) {
//     _isLoading = loading;
//     notifyListeners();
//   }

//   void setError(String? error) {
//     _error = error;
//     notifyListeners();
//   }

//   void setUploadingImage(bool uploading) {
//     _isUploadingImage = uploading;
//     notifyListeners();
//   }

//   // Méthode pour effacer l'erreur
//   void clearError() {
//     _error = null;
//     notifyListeners();
//   }

//   // Sélectionner une image depuis la galerie
//   Future<void> pickImageFromGallery() async {
//     try {
//       clearError();
//       final pickedFile = await _picker.pickImage(
//         source: ImageSource.gallery,
//         maxWidth: 800,
//         maxHeight: 800,
//         imageQuality: 85,
//       );
      
//       if (pickedFile != null) {
//         _profileImageFile = File(pickedFile.path);
//         notifyListeners();
//         print("✅ Image sélectionnée depuis la galerie");
//       }
//     } catch (e) {
//       print("❌ Erreur lors de la sélection de l'image: $e");
//       setError("Impossible de sélectionner l'image: $e");
//     }
//   }

//   // Prendre une photo avec la caméra
//   Future<void> takePhoto() async {
//     try {
//       clearError();
//       final pickedFile = await _picker.pickImage(
//         source: ImageSource.camera,
//         maxWidth: 800,
//         maxHeight: 800,
//         imageQuality: 85,
//       );
      
//       if (pickedFile != null) {
//         _profileImageFile = File(pickedFile.path);
//         notifyListeners();
//         print("✅ Photo prise avec la caméra");
//       }
//     } catch (e) {
//       print("❌ Erreur lors de la prise de photo: $e");
//       setError("Impossible de prendre une photo: $e");
//     }
//   }

//   // Créer le profil utilisateur (DOIT être appelé en premier)
//   Future<bool> createUserProfile({
//     required String firstName,
//     required String lastName,
//     required String phoneNumber,
//     required String role,
//   }) async {
//     setLoading(true);
//     clearError();

//     try {
//       final uid = _auth.currentUser?.uid;
//       if (uid == null) {
//         setLoading(false);
//         setError('Utilisateur non authentifié');
//         return false;
//       }

//       print("✅ Création du profil pour l'utilisateur: $uid");
//       print("✅ Prénom: $firstName, Nom: $lastName, Téléphone: $phoneNumber, Rôle: $role");

//       final userData = {
//         'firstName': firstName,
//         'lastName': lastName,
//         'phoneNumber': phoneNumber,
//         'role': role,
//         'createdAt': FieldValue.serverTimestamp(),
//         // profileImageUrl sera ajouté plus tard si nécessaire
//       };

//       await _firestore.collection('users').doc(uid).set(userData);
      
//       // Mettre à jour le modèle local
//       _currentUser = UserModel(
//         id: uid,
//         firstName: firstName,
//         lastName: lastName,
//         phoneNumber: phoneNumber,
//         role: role,
//         createdAt: DateTime.now(),
//         // profileImageUrl sera null initialement
//       );
      
//       setLoading(false);
//       print("✅ Profil utilisateur créé avec succès");
//       notifyListeners();
//       return true;
//     } catch (e) {
//       print("❌ Erreur lors de la création du profil: $e");
//       setLoading(false);
//       setError("Erreur lors de la création du profil: $e");
//       return false;
//     }
//   }

//   // Télécharger l'image sur Firebase Storage et mettre à jour le profil
//   Future<bool> uploadProfileImage() async {
//     if (_profileImageFile == null) {
//       setError("Aucune image sélectionnée");
//       return false;
//     }

//     if (_currentUser == null) {
//       setError("Profil utilisateur non créé. Créez d'abord le profil.");
//       return false;
//     }

//     setUploadingImage(true);
//     clearError();

//     try {
//       print("🔄 Début du téléchargement de l'image...");
      
//       // Créer un nom de fichier unique
//       final fileName = '${_currentUser!.id}_${DateTime.now().millisecondsSinceEpoch}${path.extension(_profileImageFile!.path)}';
      
//       // Référence au fichier dans Firebase Storage
//       final storageRef = _storage.ref().child('profile_images/$fileName');
      
//       // Télécharger le fichier
//       final uploadTask = storageRef.putFile(_profileImageFile!);
      
//       // Attendre la fin du téléchargement
//       final snapshot = await uploadTask;
      
//       // Obtenir l'URL de téléchargement
//       final downloadUrl = await snapshot.ref.getDownloadURL();
      
//       print("🔄 Mise à jour de l'URL dans Firestore...");
      
//       // Mettre à jour le profil utilisateur dans Firestore
//       await _firestore.collection('users').doc(_currentUser!.id).update({
//         'profileImageUrl': downloadUrl,
//       });
      
//       // Mettre à jour le modèle local
//       _currentUser = _currentUser!.copyWith(profileImageUrl: downloadUrl);
      
//       // Réinitialiser le fichier image local
//       _profileImageFile = null;
      
//       setUploadingImage(false);
//       print("✅ Image téléchargée avec succès: $downloadUrl");
//       notifyListeners();
//       return true;
//     } catch (e) {
//       print("❌ Erreur lors du téléchargement de l'image: $e");
//       setUploadingImage(false);
//       setError("Impossible de télécharger l'image: $e");
//       return false;
//     }
//   }

//   // Supprimer l'image de profil
//   Future<bool> deleteProfileImage() async {
//     if (_currentUser == null || _currentUser!.profileImageUrl == null) {
//       setError("Aucune image de profil à supprimer");
//       return false;
//     }

//     setUploadingImage(true);
//     clearError();

//     try {
//       // Extraire le chemin de l'URL
//       final imageUrl = _currentUser!.profileImageUrl!;
//       final storageRef = _storage.refFromURL(imageUrl);
      
//       // Supprimer l'image de Firebase Storage
//       // await storageRef.delete();
      
//       // Mettre à jour le profil utilisateur dans Firestore
//       await _firestore.collection('users').doc(_currentUser!.id).update({
//         'profileImageUrl': FieldValue.delete(),
//       });
      
//       // Mettre à jour le modèle local
//       _currentUser = _currentUser!.copyWith(profileImageUrl: null);
      
//       setUploadingImage(false);
//       notifyListeners();
//       return true;
//     } catch (e) {
//       print("❌ Erreur lors de la suppression de l'image: $e");
//       setUploadingImage(false);
//       setError("Impossible de supprimer l'image: $e");
//       return false;
//     }
//   }

//   // Vérifier si l'utilisateur est connecté et a un profil
//   Future<bool> checkUserProfile() async {
//     setLoading(true);
//     clearError();

//     try {
//       final uid = _auth.currentUser?.uid;
//       if (uid == null) {
//         setLoading(false);
//         return false;
//       }

//       final doc = await _firestore.collection('users').doc(uid).get();
//       if (!doc.exists) {
//         setLoading(false);
//         return false;
//       }

//       _currentUser = UserModel.fromMap(doc.data()!, uid);
//       setLoading(false);
//       notifyListeners();
//       return true;
//     } catch (e) {
//       setLoading(false);
//       setError(e.toString());
//       return false;
//     }
//   }

//   // Récupérer l'utilisateur actuel
//   Future<void> fetchCurrentUser() async {
//     setLoading(true);
//     clearError();

//     try {
//       final uid = _auth.currentUser?.uid;
//       if (uid == null) {
//         setLoading(false);
//         setError('Utilisateur non authentifié');
//         return;
//       }

//       print("✅ Récupération des données pour l'utilisateur: $uid");
//       final doc = await _firestore.collection('users').doc(uid).get();
//       if (doc.exists) {
//         _currentUser = UserModel.fromMap(doc.data()!, uid);
//         print("✅ Profil récupéré: ${_currentUser?.firstName} ${_currentUser?.lastName}, Rôle: ${_currentUser?.role}");
//       } else {
//         print("⚠️ Aucun profil trouvé pour l'utilisateur: $uid");
//         _currentUser = null;
//       }
      
//       setLoading(false);
//       notifyListeners();
//     } catch (e) {
//       print("❌ Erreur lors de la récupération du profil: $e");
//       setLoading(false);
//       setError(e.toString());
//     }
//   }

//   // Mettre à jour le profil utilisateur
//   Future<bool> updateUserProfile({
//     String? firstName,
//     String? lastName,
//     String? phoneNumber,
//   }) async {
//     if (_currentUser == null) {
//       setError("Utilisateur non connecté");
//       return false;
//     }

//     setLoading(true);
//     clearError();

//     try {
//       final updateData = <String, dynamic>{};
      
//       if (firstName != null && firstName.isNotEmpty) {
//         updateData['firstName'] = firstName;
//       }
      
//       if (lastName != null && lastName.isNotEmpty) {
//         updateData['lastName'] = lastName;
//       }
      
//       if (phoneNumber != null && phoneNumber.isNotEmpty) {
//         updateData['phoneNumber'] = phoneNumber;
//       }
      
//       if (updateData.isEmpty) {
//         setLoading(false);
//         return true; // Rien à mettre à jour
//       }

//       await _firestore.collection('users').doc(_currentUser!.id).update(updateData);
      
//       // Mettre à jour le modèle local
//       _currentUser = _currentUser!.copyWith(
//         firstName: firstName ?? _currentUser!.firstName,
//         lastName: lastName ?? _currentUser!.lastName,
//         phoneNumber: phoneNumber ?? _currentUser!.phoneNumber,
//       );
      
//       setLoading(false);
//       notifyListeners();
//       return true;
//     } catch (e) {
//       print("❌ Erreur lors de la mise à jour du profil: $e");
//       setLoading(false);
//       setError(e.toString());
//       return false;
//     }
//   }

//   // Supprimer l'image sélectionnée localement
//   void removeSelectedImage() {
//     _profileImageFile = null;
//     notifyListeners();
//   }

//   // Réinitialiser toutes les données
//   void reset() {
//     _currentUser = null;
//     _isLoading = false;
//     _error = null;
//     _profileImageFile = null;
//     _isUploadingImage = false;
//     notifyListeners();
//   }
// }