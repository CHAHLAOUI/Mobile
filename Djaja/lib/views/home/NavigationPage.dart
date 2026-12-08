import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:async';

class NavigationPage extends StatefulWidget {
  final double destinationLat;
  final double destinationLng;
  final String destinationName;
  final String farmName;

  const NavigationPage({
    Key? key,
    required this.destinationLat,
    required this.destinationLng,
    required this.destinationName,
    required this.farmName,
  }) : super(key: key);

  @override
  State<NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage> {
  GoogleMapController? _controller;
  Position? _currentPosition;
  Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  bool _isLoading = true;
  bool _mapReady = false;
  double? _distance;
  String? _duration;
  String? _errorMessage;
  final List<String> _debugLogs = [];

  @override
  void initState() {
    super.initState();
    _addDebugLog("🚀 Initialisation de NavigationPage");
    _addDebugLog("📍 Destination: ${widget.destinationLat}, ${widget.destinationLng}");
    _initializeNavigation();
  }

  void _addDebugLog(String message) {
    print("DEBUG: $message");
    setState(() {
      _debugLogs.add("${DateTime.now().toString().substring(11, 19)}: $message");
      if (_debugLogs.length > 10) {
        _debugLogs.removeAt(0);
      }
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _initializeNavigation() async {
    try {
      _addDebugLog("🔄 Début de l'initialisation");
      await _getCurrentLocation();
      if (_currentPosition != null) {
        await _createMarkersAndRoute();
        _addDebugLog("✅ Initialisation terminée avec succès");
      } else {
        _addDebugLog("❌ Position non obtenue");
      }
    } catch (e) {
      _addDebugLog("❌ Erreur d'initialisation: $e");
      setState(() {
        _errorMessage = "Erreur d'initialisation: $e";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      _addDebugLog("📡 Vérification du service de localisation");
      
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _addDebugLog("❌ Service de localisation désactivé");
        setState(() {
          _errorMessage = "Le service de localisation est désactivé";
        });
        return;
      }
      _addDebugLog("✅ Service de localisation activé");

      _addDebugLog("🔐 Vérification des permissions");
      LocationPermission permission = await Geolocator.checkPermission();
      _addDebugLog("📋 Permission actuelle: $permission");
      
      if (permission == LocationPermission.denied) {
        _addDebugLog("🔄 Demande de permission");
        permission = await Geolocator.requestPermission();
        _addDebugLog("📋 Nouvelle permission: $permission");
        
        if (permission == LocationPermission.denied) {
          _addDebugLog("❌ Permission refusée");
          setState(() {
            _errorMessage = "Permission de localisation refusée";
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _addDebugLog("❌ Permission refusée définitivement");
        setState(() {
          _errorMessage = "Permission de localisation refusée définitivement";
        });
        return;
      }

      _addDebugLog("📍 Obtention de la position GPS");
      _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        // timeLimit: const Duration(seconds: 15),
      );

      _addDebugLog("✅ Position obtenue: ${_currentPosition?.latitude}, ${_currentPosition?.longitude}");

    } catch (e) {
      _addDebugLog("❌ Erreur position: $e");
      setState(() {
        _errorMessage = "Impossible d'obtenir votre position: $e";
      });
    }
  }

  Future<void> _createMarkersAndRoute() async {
    if (_currentPosition == null) {
      _addDebugLog("❌ Position manquante pour créer les marqueurs");
      return;
    }

    try {
      _addDebugLog("📌 Création des marqueurs");
      
      _markers = {
        Marker(
          markerId: const MarkerId('current'),
          position: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          infoWindow: const InfoWindow(
            title: 'Ma position',
            snippet: 'Vous êtes ici',
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        ),
        Marker(
          markerId: const MarkerId('destination'),
          position: LatLng(widget.destinationLat, widget.destinationLng),
          infoWindow: InfoWindow(
            title: widget.farmName,
            snippet: widget.destinationName,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      };

      _addDebugLog("✅ ${_markers.length} marqueurs créés");

      // Calculer la distance
      _distance = Geolocator.distanceBetween(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
        widget.destinationLat,
        widget.destinationLng,
      ) / 1000;

      _addDebugLog("📏 Distance calculée: ${_distance?.toStringAsFixed(2)} km");

      _calculateEstimatedDuration();
      _createStraightLine();

    } catch (e) {
      _addDebugLog("❌ Erreur création marqueurs: $e");
    }
  }

  void _calculateEstimatedDuration() {
    if (_distance == null) return;
    
    double speedKmh;
    if (_distance! < 5) {
      speedKmh = 30;
    } else if (_distance! < 20) {
      speedKmh = 50;
    } else {
      speedKmh = 80;
    }
    
    _duration = (_distance! / speedKmh * 60).round().toString();
    _addDebugLog("⏱️ Durée estimée: $_duration min");
  }

  void _createStraightLine() {
    if (_currentPosition == null) return;

    try {
      _polylines.clear();
      _polylines.add(
        Polyline(
          polylineId: const PolylineId('route'),
          color: Colors.green,
          width: 4,
          patterns: [PatternItem.dash(15), PatternItem.gap(10)],
          points: [
            LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
            LatLng(widget.destinationLat, widget.destinationLng),
          ],
        ),
      );
      _addDebugLog("✅ Ligne de route créée");
    } catch (e) {
      _addDebugLog("❌ Erreur création ligne: $e");
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _addDebugLog("🗺️ Carte Google Maps créée");
    _controller = controller;
    setState(() {
      _mapReady = true;
    });
    
    Future.delayed(const Duration(milliseconds: 1500), () {
      _centerMapOnRoute();
    });
  }

  void _centerMapOnRoute() {
    if (_controller == null || _currentPosition == null) {
      _addDebugLog("❌ Impossible de centrer: controller=${_controller != null}, position=${_currentPosition != null}");
      return;
    }

    try {
      final bounds = LatLngBounds(
        southwest: LatLng(
          _currentPosition!.latitude < widget.destinationLat
              ? _currentPosition!.latitude - 0.01
              : widget.destinationLat - 0.01,
          _currentPosition!.longitude < widget.destinationLng
              ? _currentPosition!.longitude - 0.01
              : widget.destinationLng - 0.01,
        ),
        northeast: LatLng(
          _currentPosition!.latitude > widget.destinationLat
              ? _currentPosition!.latitude + 0.01
              : widget.destinationLat + 0.01,
          _currentPosition!.longitude > widget.destinationLng
              ? _currentPosition!.longitude + 0.01
              : widget.destinationLng + 0.01,
        ),
      );

      _controller!.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 100.0),
      );
      _addDebugLog("✅ Carte centrée sur la route");
    } catch (e) {
      _addDebugLog("❌ Erreur centrage: $e");
    }
  }

  Future<void> _openInGoogleMaps() async {
    try {
      final url = _currentPosition != null
          ? 'https://www.google.com/maps/dir/${_currentPosition!.latitude},${_currentPosition!.longitude}/${widget.destinationLat},${widget.destinationLng}'
          : 'https://www.google.com/maps/search/?api=1&query=${widget.destinationLat},${widget.destinationLng}';
      
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        _addDebugLog("✅ Google Maps ouvert");
      } else {
        _addDebugLog("❌ Impossible d'ouvrir Google Maps");
      }
    } catch (e) {
      _addDebugLog("❌ Erreur Google Maps: $e");
    }
  }

  Future<void> _openInWaze() async {
    try {
      final url = 'https://waze.com/ul?ll=${widget.destinationLat},${widget.destinationLng}&navigate=yes';
      final uri = Uri.parse(url);
      
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        _addDebugLog("✅ Waze ouvert");
      } else {
        _addDebugLog("❌ Waze non installé");
      }
    } catch (e) {
      _addDebugLog("❌ Erreur Waze: $e");
    }
  }

  Widget _buildInfoCard(IconData icon, String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 3,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context)
  {
    return Scaffold(
appBar: AppBar(
  backgroundColor: Colors.grey.shade50,
  foregroundColor: Colors.black,
  elevation: 2,
  title: Row(
    children: [
      //  const SizedBox(width: 8), 
      Container(  
        width: 30,
        height: 30,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Image.asset(
          'assets/images/logo.png',
          fit: BoxFit.contain,
        ),
      ),
      const SizedBox(width: 8),
      Text(widget.farmName),
    ],
  ),
  actions: [
    IconButton(
      icon: const Icon(Icons.center_focus_strong),
      onPressed: _centerMapOnRoute,
      tooltip: 'Centrer la carte',
    ),
    IconButton(
      icon: const Icon(Icons.refresh),
      onPressed: () {
        setState(() {
          _isLoading = true;
          _errorMessage = null;
          _mapReady = false;
          _debugLogs.clear();
        });
        _initializeNavigation();
      },
      tooltip: 'Actualiser',
    ),
  ],
),

      body: Column(
        children: [
          // Informations sur le trajet
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.green.shade50,
            child: Row(
              children: [
                _buildInfoCard(
                  Icons.straighten,
                  '${_distance?.toStringAsFixed(1) ?? '0'} km',
                  'Distance',
                  Colors.green,
                ),
                const SizedBox(width: 12),
                _buildInfoCard(
                  Icons.access_time,
                  '${_duration ?? '0'} min',
                  'Durée estimée',
                  Colors.orange,
                ),
                const SizedBox(width: 12),
                _buildInfoCard(
                  Icons.location_on,
                  widget.farmName.length > 8 
                      ? '${widget.farmName.substring(0, 8)}...'
                      : widget.farmName,
                  'Destination',
                  Colors.red,
                ),
              ],
            ),
          ),
          
          // Carte ou état de chargement/erreur
          Expanded(
            child: _isLoading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: Colors.green,  strokeWidth: 2,),
                        SizedBox(height: 16),
                        Text('Chargement de la navigation...'),
                      ],
                    ),
                  )
                : _errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                            const SizedBox(height: 16),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 32),
                              child: Text(
                                _errorMessage!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton.icon(
                              onPressed: () {
                                setState(() {
                                  _isLoading = true;
                                  _errorMessage = null;
                                  _debugLogs.clear();
                                });
                                _initializeNavigation();
                              },
                              icon: const Icon(Icons.refresh),
                              label: const Text('Réessayer'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      )
                    : Stack(
                        children: [
                          GoogleMap(
                            onMapCreated: _onMapCreated,
                            initialCameraPosition: CameraPosition(
                              target: _currentPosition != null
                                  ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
                                  : LatLng(widget.destinationLat, widget.destinationLng),
                              zoom: 12,
                            ),
                            markers: _markers,
                            polylines: _polylines,
                            myLocationEnabled: true,
                            myLocationButtonEnabled: true,
                            mapType: MapType.hybrid,
                            // mapType: MapType.normal,
                            compassEnabled: true,
                            trafficEnabled: false,
                            buildingsEnabled: true,
                            zoomControlsEnabled: true,
                            mapToolbarEnabled: false,
                          ),
                          if (!_mapReady)
                            Container(
                              color: Colors.white.withOpacity(0.8),
                              child: const Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CircularProgressIndicator(color: Colors.green,  strokeWidth: 2,
                                    ),
                                    SizedBox(height: 16),
                                    Text('Chargement de la carte...'),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
          ),
          
          // Boutons d'action
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _openInGoogleMaps,
                        icon: const Icon(Icons.map),
                        label: const Text('Google Maps'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _openInWaze,
                        icon: const Icon(Icons.navigation),
                        label: const Text('Waze'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Retour'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}