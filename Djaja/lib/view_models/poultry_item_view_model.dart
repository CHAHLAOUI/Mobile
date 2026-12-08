import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:djaj/models/poultry_item_model.dart';
import 'package:djaj/models/user_model.dart'; // Assure-toi que ce modèle existe

class PoultryItemViewModel extends ChangeNotifier {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController farmNameController = TextEditingController();
  final TextEditingController villeController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController stockController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool isLoading = false;
  bool isSuccess = false;
  String? error;

  double? _latitude;
  double? _longitude;

  double? get latitude => _latitude;
  double? get longitude => _longitude;
  bool get hasLocation => _latitude != null && _longitude != null;

  void setLocation(double lat, double lng) {
    _latitude = lat;
    _longitude = lng;
    notifyListeners();
  }

  void clearLocation() {
    _latitude = null;
    _longitude = null;
    notifyListeners();
  }

  void setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  void setSuccess(bool value) {
    isSuccess = value;
    notifyListeners();
  }

  void setError(String? message) {
    error = message;
    notifyListeners();
  }

  bool validateForm() {
    clearError();
    final name = nameController.text.trim();
    final farmName = farmNameController.text.trim();
    final ville = villeController.text.trim();
    final phone = phoneController.text.trim();
    final stock = stockController.text.trim();
    final price = priceController.text.trim();
    final description = descriptionController.text.trim();

    // if (name.isEmpty) return _setAndReturnError("Le nom est obligatoire");
    if (farmName.isEmpty) return _setAndReturnError("Le nom de la ferme est obligatoire");
    if (ville.isEmpty) return _setAndReturnError("La ville est obligatoire");
    // if (phone.isEmpty) return _setAndReturnError("Le numéro de téléphone est obligatoire");
    // if (!RegExp(r'^[0-9]{10}$').hasMatch(phone)) return _setAndReturnError("Le numéro doit contenir 10 chiffres");
    if (stock.isEmpty) return _setAndReturnError("Le stock est obligatoire");
    if (int.tryParse(stock) == null) return _setAndReturnError("Le stock doit être un nombre entier");
    // if (price.isEmpty) return _setAndReturnError("Le prix est obligatoire");
    // if (double.tryParse(price) == null) return _setAndReturnError("Le prix doit être un nombre valide");
    if (description.isEmpty) return _setAndReturnError("La description est obligatoire");
    if (!hasLocation) return _setAndReturnError("Veuillez sélectionner l'emplacement de la ferme");
    return true;
  }

  bool _setAndReturnError(String message) {
    setError(message);
    return false;
  }

  void clearError() => setError(null);

  // 🔄 Récupère les données utilisateur depuis Firestore
  Future<UserModel?> _getCurrentUserData() async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return null;

      final doc = await _firestore.collection('users').doc(currentUser.uid).get();
      return doc.exists ? UserModel.fromFirestore(doc) : null;
    } catch (e) {
      print("❌ Erreur lors de la récupération des données utilisateur: $e");
      return null;
    }
  }

  // 🖼️ Récupère la meilleure image de profil possible
  Future<String?> _getCurrentUserProfileImage() async {
    try {
      final userData = await _getCurrentUserData();
      if (userData?.profileImageUrl != null && userData!.profileImageUrl!.isNotEmpty) {
        return userData.profileImageUrl;
      }

      final user = _auth.currentUser;
      if (user?.photoURL != null && user!.photoURL!.isNotEmpty) {
        return user.photoURL;
      }

      return null;
    } catch (e) {
      print("❌ Erreur image profil: $e");
      return null;
    }
  }

  // ✅ Ajoute l’article dans Firestore
Future<bool> addPoultryItem() async {
  if (!validateForm()) return false;

  setLoading(true);
  setSuccess(false);
  setError(null);

  try {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      setError("Utilisateur non connecté");
      setLoading(false);
      return false;
    }

    final userData = await _getCurrentUserData();
    final profileImageUrl = await _getCurrentUserProfileImage();

    final userFullName = userData != null
        ? "${userData.firstName} ${userData.lastName}"
        : (currentUser.displayName ?? 'Utilisateur');

    final phone = userData?.phoneNumber.trim();

    // Step 1: Create document reference with auto-generated ID
    final docRef = _firestore.collection('articles').doc();

    // Step 2: Build poultryItem with the real itemId
    final poultryItem = PoultryItemModel(
      id: docRef.id, // Ajout du paramètre 'id' requis
      itemId: docRef.id, // ✅ هنا حطينا ID الحقيقي
      farmerId: currentUser.uid,
      name: nameController.text.trim(),
      farmName: farmNameController.text.trim(),
      ville: villeController.text.trim(),
      phoneNumber: phone,
      stock: stockController.text.trim(),
      price: priceController.text.trim(),
      description: descriptionController.text.trim(),
      latitude: _latitude!,
      longitude: _longitude!,
      imageUrl: profileImageUrl ?? '',
      userFullName: userFullName,
    );

    // Step 3: Save the document with set()
    await docRef.set({
      ...poultryItem.toMap(),
      'userId': currentUser.uid,
      'createdAt': FieldValue.serverTimestamp(),
    });

    print("✅ Article ajouté avec succès");
    setSuccess(true);
    resetForm();
    return true;
  } catch (e) {
    print("❌ Erreur lors de l'ajout: $e");
    setError("Erreur: ${e.toString()}");
    return false;
  } finally {
    setLoading(false);
  }
}



  void resetForm() {
    nameController.clear();
    farmNameController.clear();
    villeController.clear();
    phoneController.clear();
    stockController.clear();
    priceController.clear();
    descriptionController.clear();
    clearLocation();
    setSuccess(false);
    notifyListeners();
  }

  @override
  void dispose() {
    nameController.dispose();
    farmNameController.dispose();
    villeController.dispose();
    phoneController.dispose();
    stockController.dispose();
    priceController.dispose();
    descriptionController.dispose();
    super.dispose();
  }
}
