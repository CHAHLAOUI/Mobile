import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:djaj/view_models/user_view_model.dart';
import 'package:djaj/views/Home/HomePageBuyer.dart';
import 'package:djaj/views/Home/HomeScreenFarmer.dart';
import 'package:firebase_auth/firebase_auth.dart';
 
 import 'package:firebase_messaging/firebase_messaging.dart';

class CreateAccountPage extends StatefulWidget {
  final String phoneNumber;
  final String role;

  const CreateAccountPage({Key? key, required this.phoneNumber, required this.role}) : super(key: key);

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  bool _isLoading = false;
  bool _isNavigating = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Vérifier l'authentification au démarrage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAuthentication();
    });
  }

  Future<void> _checkAuthentication() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      print("⚠️ Utilisateur non authentifié dans CreateAccountPage");
      // Optionnel: rediriger vers l'écran de connexion
    } else {
      print("✅ Utilisateur authentifié dans CreateAccountPage: ${currentUser.uid}");
    }
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    super.dispose();
  }

  // Afficher la boîte de dialogue pour choisir une image
  void _showImageSourceDialog(UserViewModel viewModel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choisir une image de profil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galerie'),
              onTap: () {
                Navigator.pop(context);
                viewModel.pickImageFromGallery();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Caméra'),
              onTap: () {
                Navigator.pop(context);
                viewModel.takePhoto();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
  }




Future<void> _createProfile() async {
  final firstName = firstNameController.text.trim();
  final lastName = lastNameController.text.trim();

  if (firstName.isEmpty || lastName.isEmpty) {
    setState(() {
      _error = "Veuillez remplir tous les champs";
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Veuillez remplir tous les champs")),
    );
    return;
  }

  setState(() {
    _isLoading = true;
    _error = null;
  });

  try {
    final userViewModel = Provider.of<UserViewModel>(context, listen: false);

    // Créer le profil utilisateur et récupérer le UserModel
    print("✅ Profil en cours de création...");
    final user = await userViewModel.createUserProfile(
      firstName: firstName,
      lastName: lastName,
      phoneNumber: widget.phoneNumber,
      role: widget.role,
    );
    print("✅ Profil créé : $user");

    if (user != null && userViewModel.profileImageFile != null) {
    print("📷 Téléchargement de l'image...");
    await userViewModel.uploadProfileImage();
    print("✅ Image téléchargée !");
    }
    // Vérifier si le profil a bien été créé
    // if (user != null && userViewModel.profileImageFile != null) {
    //   await userViewModel.uploadProfileImage();
    // }

    // Navigation si création réussie
    if (user != null && mounted && !_isNavigating) {
      setState(() {
        _isNavigating = true;
      });

      Future.delayed(Duration.zero, () {
        if (!mounted) return;

        if (widget.role == "farmer") {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreenFarmer()),
            (route) => false,
          );
        } else {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
            (route) => false,
          );
        }
      });
    } else if (mounted) {
      setState(() {
        _isLoading = false;
        _error = "Échec de la création du profil";
      });
    }
  } catch (e) {
     print("❌ Erreur lors du téléchargement de l'image : $e");
    print("❌ Erreur lors de la création du profil: $e");

    if (mounted) {
      setState(() {
        _isLoading = false;
        _error = e.toString();
      });
    }
  }
}


  @override
  Widget build(BuildContext context) {
    final userViewModel = Provider.of<UserViewModel>(context);
    
    return WillPopScope(
      // Empêcher le retour arrière pendant la navigation
      onWillPop: () async => !_isNavigating,
      child: Scaffold(
       backgroundColor: Colors.grey.shade100,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  const Row(
                    children: [
                      Icon(Icons.arrow_back),
                      SizedBox(width: 8),
                      Text("WELCOME", style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Section de l'image de profil
                  Center(
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: () => _showImageSourceDialog(userViewModel),
                          child: Stack(
                            children: [
                              Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFF882B2B),
                                    width: 2,
                                  ),
                                ),
                                child: userViewModel.profileImageFile != null
                                    ? ClipOval(
                                        child: Image.file(
                                          userViewModel.profileImageFile!,
                                          width: 120,
                                          height: 120,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.person,
                                        size: 60,
                                        color: Colors.grey,
                                      ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF882B2B),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "Ajouter une photo de profil",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        if (userViewModel.isUploadingImage)
                          const Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  "Téléchargement en cours...",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  const Text(
                    "Bonjour!",
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Créer un compte",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: firstNameController,
                    decoration: const InputDecoration(
                      labelText: 'First name',
                      border: UnderlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: lastNameController,
                    decoration: const InputDecoration(
                      labelText: 'Last name',
                      border: UnderlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_error != null)
                    Text(
                      _error!,
                      style: const TextStyle(color: Colors.red, fontSize: 14),
                    ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _isLoading || _isNavigating ? null : _createProfile,
                      label: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("Create", style: TextStyle(color: Colors.white , fontSize: 16)),
                      icon: const Icon(Icons.arrow_forward),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF882B2B),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}