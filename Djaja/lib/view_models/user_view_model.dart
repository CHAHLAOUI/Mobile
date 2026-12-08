import 'dart:async';
import 'dart:io';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:djaj/models/user_model.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class UserViewModel extends ChangeNotifier {
  static const String usersCollection = 'users';
  static const String articlesCollection = 'articles';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  UserModel? _currentUser;
  File? _profileImageFile;
  bool _isLoading = false;
  bool _isUploadingImage = false;
  String? _error;

  UserModel? get currentUser => _currentUser;
  File? get profileImageFile => _profileImageFile;
  bool get isLoading => _isLoading;
  bool get isUploadingImage => _isUploadingImage;
  String? get error => _error;

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void setUploadingImage(bool value) {
    _isUploadingImage = value;
    notifyListeners();
  }

  void setError(String? value) {
    _error = value;
    notifyListeners();
  }

  Future<void> pickImageFromGallery() async {
    try {
      final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        _profileImageFile = File(pickedFile.path);
        notifyListeners();
      }
    } catch (e) {
      setError("Erreur lors de la sélection de l'image : $e");
    }
  }

  Future<void> takePhoto() async {
    try {
      final pickedFile = await _picker.pickImage(source: ImageSource.camera);
      if (pickedFile != null) {
        _profileImageFile = File(pickedFile.path);
        notifyListeners();
      }
    } catch (e) {
      setError("Erreur lors de la prise de photo : $e");
    }
  }

  Future<bool> uploadProfileImage() async {
    if (_profileImageFile == null || _currentUser == null) {
      setError("Aucune image ou utilisateur sélectionné");
      return false;
    }

    setUploadingImage(true);

    try {
      final fileName = '${_currentUser!.id}_${DateTime.now().millisecondsSinceEpoch}${path.extension(_profileImageFile!.path)}';
      final ref = _storage.ref().child('profile_images/$fileName');
      final metadata = SettableMetadata(contentType: 'image/jpeg');

      await ref.putFile(_profileImageFile!, metadata).timeout(
        const Duration(seconds: 30),
        onTimeout: () => throw TimeoutException("Délai de téléchargement dépassé"),
      );

      final downloadUrl = await ref.getDownloadURL();

      await _firestore.collection(usersCollection).doc(_currentUser!.id).update({
        'profileImageUrl': downloadUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      _currentUser = _currentUser!.copyWith(profileImageUrl: downloadUrl);
      _profileImageFile = null;
      setError(null);
      await _updateUserArticles();

      setUploadingImage(false);
      notifyListeners();
      return true;
    } catch (e) {
      setUploadingImage(false);
      setError("Erreur lors du téléchargement : $e");
      return false;
    }
  }

  Future<bool> deleteProfileImage() async {
    if (_currentUser == null || _currentUser!.profileImageUrl == null) {
      setError("Aucune image de profil à supprimer");
      return false;
    }

    setUploadingImage(true);

    try {
      final ref = _storage.refFromURL(_currentUser!.profileImageUrl!);
      await ref.delete();

      await _firestore.collection(usersCollection).doc(_currentUser!.id).update({
        'profileImageUrl': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      _currentUser = _currentUser!.copyWith(profileImageUrl: null);
      setError(null);
      await _updateUserArticles();

      setUploadingImage(false);
      notifyListeners();
      return true;
    } catch (e) {
      setUploadingImage(false);
      setError("Erreur lors de la suppression : $e");
      return false;
    }
  }

  Future<void> fetchCurrentUser() async {
    setLoading(true);

    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) throw Exception("Utilisateur non connecté");

      final doc = await _firestore.collection(usersCollection).doc(uid).get();
      if (doc.exists) {
        _currentUser = UserModel.fromFirestore(doc);
      }
    } catch (e) {
      setError("Erreur : $e");
    }

    setLoading(false);
    notifyListeners();
  }

Future<UserModel?> createUserProfile({
  required String firstName,
  required String lastName,
  required String phoneNumber,
  required String role,
}) async {
  setLoading(true);

  try {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception("Utilisateur non connecté");

    // جلب Firebase Messaging Token
    final fcmToken = await FirebaseMessaging.instance.getToken();

    final data = {
      'firstName': firstName,
      'lastName': lastName,
      'phoneNumber': phoneNumber,
      'role': role,
      'fcmToken': fcmToken,  // تخزين التوكن في الداتا
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await _firestore.collection(usersCollection).doc(uid).set(data);

    final newUser = UserModel(
      id: uid,
      firstName: firstName,
      lastName: lastName,
      phoneNumber: phoneNumber,
      role: UserRole.values.firstWhere((e) => e.name == role),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      fcmToken: fcmToken,  // ممكن تضيفه في الموديل ديالك إذا بغيت
    );

    _currentUser = newUser;
    setError(null);
    setLoading(false);
    notifyListeners();
    return newUser;
  } catch (e) {
    setError("Erreur lors de la création du profil : $e");
    setLoading(false);
    return null;
  }
}


  Future<bool> updateUserProfile({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? role,
  }) async {
    if (_currentUser == null) {
      setError("Aucun utilisateur connecté");
      return false;
    }

    setLoading(true);

    try {
      final updatedData = <String, dynamic>{};
      if (firstName != null) updatedData['firstName'] = firstName;
      if (lastName != null) updatedData['lastName'] = lastName;
      if (phoneNumber != null) updatedData['phoneNumber'] = phoneNumber;
      if (role != null) updatedData['role'] = role;

      updatedData['updatedAt'] = FieldValue.serverTimestamp();

      await _firestore.collection(usersCollection).doc(_currentUser!.id).update(updatedData);

      _currentUser = _currentUser!.copyWith(
        firstName: firstName ?? _currentUser!.firstName,
        lastName: lastName ?? _currentUser!.lastName,
        phoneNumber: phoneNumber ?? _currentUser!.phoneNumber,
        role: role != null
            ? UserRole.values.firstWhere(
                (e) => e.name == role,
                orElse: () => _currentUser!.role,
              )
            : _currentUser!.role,
      );

      setError(null);
      await _updateUserArticles();

      setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      setError("Erreur lors de la mise à jour du profil : $e");
      setLoading(false);
      return false;
    }
  }

  Future<void> _updateUserArticles() async {
    if (_currentUser == null) return;

    try {
      final userId = _currentUser!.id;
      final fullName = "${_currentUser!.firstName} ${_currentUser!.lastName}";
      final imageUrl = _currentUser!.profileImageUrl ?? '';

      final snapshot = await _firestore
          .collection(articlesCollection)
          .where('userId', isEqualTo: userId)
          .get();

      for (final doc in snapshot.docs) {
        await doc.reference.update({
          'userFullName': fullName,
          'imageUrl': imageUrl,
        });
      }
    } catch (e) {
      log("Erreur mise à jour des articles utilisateur : $e");
    }
  }
}
