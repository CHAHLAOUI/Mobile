
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:djaj/view_models/poultry_item_view_model.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class AddPoultryItemScreen extends StatelessWidget {
  const AddPoultryItemScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PoultryItemViewModel(),
      child: const AddPoultryItemBody(),
    );
  }
}

class AddPoultryItemBody extends StatefulWidget {
  const AddPoultryItemBody({Key? key}) : super(key: key);

  @override
  State<AddPoultryItemBody> createState() => _AddPoultryItemBodyState();
}

class _AddPoultryItemBodyState extends State<AddPoultryItemBody> {
final List<String> villesMaroc = [
  'الدار البيضاء',       // Casablanca
  'الرباط',              // Rabat
  'فاس',                 // Fès
  'مراكش',               // Marrakech
  'طنجة',                // Tanger
  'أكادير',              // Agadir
  'مكناس',               // Meknès
  'وجدة',                // Oujda
  'الناظور',             // Nador
  'القنيطرة',            // Kenitra
  'تطوان',               // Tétouan
  'آسفي',                // Safi
  'الجديدة',             // El Jadida
  'خريبكة',              // Khouribga
  'بني ملال',            // Beni Mellal
  'المحمدية',            // Mohammedia
  'الرشيدية',            // Errachidia
  'ورزازات',             // Ouarzazate
  'كلميم',               // Guelmim
  'العيون',              // Laâyoune
  'سلا',                 // Salé
  'تمارة',               // Temara
  'تازة',                // Taza
  'بركان',               // Berkane
  'تارودانت',            // Taroudant
  'الصويرة',             // Essaouira
  'الراشيدية',           // Midelt (optionally added as Errachidia surrounds it)
  'زاكورة',              // Zagora
  'الحسيمة',             // Al Hoceima
];

  final _formKey = GlobalKey<FormState>();
  bool _showSuccessMessage = false;
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  bool _isMapReady = false;

  // Position par défaut (Maroc)
  final LatLng _defaultPosition = const LatLng(31.7917, -7.0926);

  @override
  void initState() {
    super.initState();
    _requestLocationPermission();
  }

  Future<void> _requestLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
  }

  Future<Position?> _getCurrentLocation() async {
    try {
      return await Geolocator.getCurrentPosition();
    } catch (e) {
      print("❌ Erreur lors de la récupération de la position: $e");
      return null;
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    setState(() {
      _isMapReady = true;
    });

    // Essayer de récupérer la position actuelle
    _getCurrentLocation().then((position) {
      if (position != null && _mapController != null) {
        _mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(
            LatLng(position.latitude, position.longitude),
            12.0,
          ),
        );
      }
    });
  }

  void _addMarker(LatLng position, PoultryItemViewModel viewModel) {
    setState(() {
      _markers.clear();
      _markers.add(
        Marker(
          markerId: const MarkerId('farm_location'),
          position: position,
          infoWindow: const InfoWindow(title: 'Emplacement de la ferme'),
        ),
      );
    });

    // Mettre à jour le ViewModel avec les coordonnées
    viewModel.setLocation(position.latitude, position.longitude);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<PoultryItemViewModel>(context);

    // Afficher le message de succès temporairement
    if (viewModel.isSuccess && !_showSuccessMessage) {
      setState(() {
        _showSuccessMessage = true;
      });

      // Masquer le message après 3 secondes
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _showSuccessMessage = false;
          });
        }
      });
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Ajouter un article',
          style: TextStyle(color: Colors.black),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image en haut
                Center(
                  child: Container(
                     width: double.infinity,
                     height: 200,
                    decoration: BoxDecoration(
                  
                      // color: const Color(0xFFC6E6EA),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Image.asset(
                      'assets/images/chicken.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Message de succès
                if (_showSuccessMessage)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Article ajouté avec succès!',
                            style: TextStyle(color: Colors.green),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Message d'erreur
                if (viewModel.error != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error, color: Colors.red),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            viewModel.error!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ),

                // const SizedBox(height: 24),

                // // Champ Nom
                // _buildTextField(
                //   controller: viewModel.nameController,
                //   label: 'Nom de l\'article',
                //   hint: 'Ex: Poulets fermiers',
                //   icon: Icons.shopping_bag,
                //   validator: (value) {
                //     if (value == null || value.isEmpty) {
                //       return 'Veuillez entrer un nom';
                //     }
                //     return null;
                //   },
                // ),
                const SizedBox(height: 16),

                // Champ Nom de la ferme
                _buildTextField(
                  controller: viewModel.farmNameController,
                  label: 'Nom de la ferme',
                  hint: 'Ex: Ferme des Oliviers',
                  icon: Icons.home_work,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer le nom de la ferme';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

SizedBox(
  width: double.infinity,
  child: DropdownButtonFormField<String>(
    isDense: true,
    value: viewModel.villeController.text.isNotEmpty
        ? viewModel.villeController.text
        : null,
    decoration: InputDecoration(
      labelText: 'المدينة',
      hintText: 'اختر المدينة',
      prefixIcon: const Icon(Icons.location_city),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    ),
    items: villesMaroc.map((ville) {
      return DropdownMenuItem<String>(
        value: ville,
        child: Row(
          mainAxisSize: MainAxisSize.min, // ⬅️ يجعل العنصر على قد المحتوى
          children: [
            const Icon(Icons.location_on, size: 16, color: Colors.grey), // ✅ أيقونة صغيرة
            const SizedBox(width: 6),
            Text(ville, textAlign: TextAlign.center),
          ],
        ),
      );
    }).toList(),
    onChanged: (value) {
      viewModel.villeController.text = value!;
    },
    validator: (value) {
      if (value == null || value.isEmpty) {
        return 'المرجو اختيار المدينة';
      }
      return null;
    },
  ),
),



                // Champ Ville
                // _buildTextField(
                //   controller: viewModel.villeController,
                //   label: 'Ville',
                //   hint: 'Ex: Casablanca',
                //   icon: Icons.location_city,
                //   validator: (value) {
                //     if (value == null || value.isEmpty) {
                //       return 'Veuillez entrer une ville';
                //     }
                //     return null;
                //   },
                // ),
                // const SizedBox(height: 16),

                // Champ Téléphone
                // _buildTextField(
                //   controller: viewModel.phoneController,
                //   label: 'Numéro de téléphone',
                //   hint: 'Ex: 0612345678',
                //   icon: Icons.phone,
                //   keyboardType: TextInputType.phone,
                //   validator: (value) {
                //     if (value == null || value.isEmpty) {
                //       return 'Veuillez entrer un numéro de téléphone';
                //     }
                //     if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
                //       return 'Le numéro doit contenir 10 chiffres';
                //     }
                //     return null;
                //   },
                // ),
                const SizedBox(height: 16),

                // Champ Stock
                _buildTextField(
                  controller: viewModel.stockController,
                  label: 'Stock disponible',
                  hint: 'Ex: 50',
                  icon: Icons.inventory,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer un stock';
                    }
                    if (int.tryParse(value) == null) {
                      return 'Le stock doit être un nombre entier';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

            
                // Nouveau champ Description
                _buildTextField(
                  controller: viewModel.descriptionController,
                  label: 'Description',
                  hint: 'Décrivez votre article',
                  icon: Icons.description,
                  keyboardType: TextInputType.multiline,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer une description';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 24),
//  <uses-feature android:glEsVersion="0x00030000" android:required="true" />

// Section Carte
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // // Recherche dans la carte
                // TextField(
                //   controller: _searchController,
                //   decoration: InputDecoration(
                //     hintText: 'Chercher un lieu... Ex: Marrakech',
                //     prefixIcon: const Icon(Icons.search),
                //     border: OutlineInputBorder(
                //       borderRadius: BorderRadius.circular(12),
                //     ),
                //   ),
                //   onSubmitted: (value) => _searchAndGoToLocation(value, viewModel),
                // ),
                const SizedBox(height: 16),

                // Carte avec Google Maps
                Container(
                  height: 400,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: GoogleMap(
                      onMapCreated: _onMapCreated,
                      initialCameraPosition: CameraPosition(
                        target: _defaultPosition,
                        zoom: 12.0,
                      ),
                      markers: _markers,
                      myLocationEnabled: true,
                      myLocationButtonEnabled: true,
                      mapType: MapType.hybrid,
                      // mapType: MapType.,
                      compassEnabled: true,
                      trafficEnabled: false,
                      buildingsEnabled: true,
                      zoomControlsEnabled: true,
                      mapToolbarEnabled: false,
                      onTap: (position) {
                        if (_isMapReady) {
                          _addMarker(position, viewModel);
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  viewModel.hasLocation
                      ? 'Emplacement: ${viewModel.latitude?.toStringAsFixed(6)}, ${viewModel.longitude?.toStringAsFixed(6)}'
                      : 'Cliquez ou cherchez pour s\u00e9lectionner un emplacement',
                  style: TextStyle(
                    fontSize: 12,
                    color: viewModel.hasLocation ? Colors.green : Colors.grey.shade700,
                    fontStyle: viewModel.hasLocation ? FontStyle.normal : FontStyle.italic,
                  ),
                ),

                // ... Reste du formulaire (nom ferme, ville, stock, etc.)
              ],
            ),

                const SizedBox(height: 32),

                // Bouton d'ajout
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: viewModel.isLoading
                        ? null
                        : () async {
                            if (_formKey.currentState!.validate()) {
                              await viewModel.addPoultryItem();
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2CA3B8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: viewModel.isLoading
                        ? const CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          )
                        : const Text(
                            'Ajouter',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      ),
    );
  }
}
