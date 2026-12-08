import 'package:flutter/material.dart';
import 'package:djaj/models/poultry_item_model.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomeViewModel extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _searchQuery = '';
  String _villeFilter = '';
  bool _isLoading = false;
  List<PoultryItemModel> _items = [];
  Position? _userPosition;

  String get searchQuery => _searchQuery;
  String get villeFilter => _villeFilter;
  bool get isLoading => _isLoading;
  List<PoultryItemModel> get items => _filteredItems;

  HomeViewModel() {
    _init();
  }

  Future<void> _init() async {
    await _getUserLocation();
    _listenToFirestore();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setVilleFilter(String ville) {
    _villeFilter = ville;
    notifyListeners();
  }

  List<PoultryItemModel> get _filteredItems {
    return _items.where((item) {
      final matchesSearch = item.name.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesVille = _villeFilter.isEmpty ||
          item.ville.toLowerCase().contains(_villeFilter.toLowerCase());

      return matchesSearch && matchesVille;
    }).toList();
  }

  void _listenToFirestore() {
    _isLoading = true;
    notifyListeners();

    _firestore.collection('articles').snapshots().listen((snapshot) {
      _items = snapshot.docs.map((doc) {
        print("📥 Donnée Firestore: ${doc.data()}");
        return PoultryItemModel.fromFirestore(doc);
      }).toList();

      _calculateDistances();

      _isLoading = false;
      notifyListeners();
    }, onError: (e) {
      print("❌ Firestore listening error: $e");
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> _getUserLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          print("❌ Location permission denied");
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        print("❌ Location permission permanently denied");
        return;
      }

      _userPosition = await Geolocator.getCurrentPosition();

      _calculateDistances(); // recalculer distances après localisation
      notifyListeners();
    } catch (e) {
      print("❌ Error getting user location: $e");
    }
  }

  void _calculateDistances() {
    if (_userPosition == null) return;

    // créer nouvelle liste avec distances mises à jour
    final updatedItems = _items.map((item) {
      if (item.latitude != null && item.longitude != null) {
        final distance = Geolocator.distanceBetween(
          _userPosition!.latitude,
          _userPosition!.longitude,
          item.latitude!,
          item.longitude!,
        );

        final distanceInKm = double.parse((distance / 1000).toStringAsFixed(1));
        return item.copyWith(distance: distanceInKm);
      }
      return item;
    }).toList();

    // trier par distance
    updatedItems.sort((a, b) => (a.distance ?? 9999).compareTo(b.distance ?? 9999));

    _items = updatedItems;

    notifyListeners();
  }
}
