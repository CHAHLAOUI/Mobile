import 'package:djaj/BarNavigation/History_buyer_Page.dart';
import 'package:djaj/BarNavigation/History_farmer_Page.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:djaj/BarNavigation/NotificationsPage.dart';

import 'package:djaj/BarNavigation/client_list_page.dart'; // For client/farm management

import 'package:djaj/view_models/user_view_model.dart';
import 'package:djaj/views/home/NavigationPage.dart';
import 'package:djaj/views/home/search_test.dart'; // Assuming UserSearchScreen is here

import 'package:djaj/view_models/home_view_model.dart';
import 'package:djaj/views/Home/AddPoultryItemScreen.dart';
import 'package:djaj/widgets/profile_menu_dialog.dart';
import 'package:djaj/views/Home/PoultryItemDetailScreen.dart';

// --- Start of HomeScreen ---
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0; // Index pour la navigation

  // Fonction pour déboguer les problèmes d'image (kept as is, but generally not needed in production)
  Widget _buildDebugImage(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      print("❌ URL d'image vide ou null");
      return Image.asset('assets/images/logo.png', fit: BoxFit.cover);
    }
    print("❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌ ");
    print("🔍 Tentative de chargement de l'image: $imageUrl");
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          print("✅ Image chargée avec succès: $imageUrl");
          return child;
        }
        return Center(
          child: CircularProgressIndicator(
            value: loadingProgress.expectedTotalBytes != null
                ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                : null,
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        print("❌ Erreur de chargement de l'image: $error");
        return Image.asset('assets/images/logo.png', fit: BoxFit.cover);
      },
    );
  }

  Widget _infoChip(IconData icon, String label, Color color, int iskg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 4),
          if (iskg == 1) ...[
            Image.asset("assets/images/scale.png", width: 15, height: 15),
          ] else ...[
            Icon(icon, size: 14, color: color),
          ],
        ],
      ),
    );
  }


  Widget _roundedIcon(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final homeViewModel = Provider.of<HomeViewModel>(context);
    final userViewModel = Provider.of<UserViewModel>(context);
    final user = userViewModel.currentUser;

    // Navigation entre les pages
    Widget getCurrentPage() {
      switch (_currentIndex) {
        case 0:
          return _buildHomePage(homeViewModel);
        case 1:
          // HistoryPage now correctly uses the current authenticated farmer's ID
          return const BuyerOrdersPage();
        case 2:
          return const SimpleNotificationsPage();
        case 3:
          // Assuming ClientListPage is your client/management page
          return const ClientListPage();
        default:
          return _buildHomePage(homeViewModel);
      }
    }

    // Titre de l'AppBar
    String getAppBarTitle() {
      switch (_currentIndex) {
        case 0:
          return 'الرئيسية';
        case 1:
          return 'سجل الطلبات'; // History in Arabic
        case 2:
          return 'السوق'; // Notifications in Arabic
        case 3:
          return 'العملاء'; // Clients/Management in Arabic
        default:
          return 'الرئيسية';
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _currentIndex == 0
          ? AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              title: Row(
                children: [
                      Container(
      width: 35,
      height: 35,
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
        width: 25,
        height: 25,
        fit: BoxFit.contain,
      ),
    ),
                  const SizedBox(width: 8),
                  Text(getAppBarTitle(), style: const TextStyle(color: Colors.black)),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.person_search, color: Colors.black),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const UserSearchScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => const ProfileMenuDialog(),
                    );
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.grey[300],
                      border: Border.all(color: Colors.green, width: 2),
                    ),
                    child: user?.profileImageUrl != null
                        ? ClipOval(
                            child: Image.network(
                              user!.profileImageUrl!,
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(Icons.person, size: 30, color: Colors.grey);
                              },
                            ),
                          )
                        : const Icon(Icons.person, size: 30, color: Colors.grey),
                  ),
                ),
                const SizedBox(width: 8),
              ],
            )
          : AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              title: Row(
                children: [
                      Container(
      width: 35,
      height: 35,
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
        width: 25,
        height: 25,
        fit: BoxFit.contain,
      ),
    ),
                  const SizedBox(width: 8),
                  Text(
                    getAppBarTitle(),
                    style: const TextStyle(color: Colors.black),
                  ),
                ],
              ),
            ),
      body: getCurrentPage(),
      // floatingActionButton: _currentIndex == 0
      //     ? FloatingActionButton(
      //         backgroundColor: Colors.green,
      //         foregroundColor: Colors.white,
      //         elevation: 4,
      //         child: const Icon(Icons.add, size: 28),
      //         onPressed: () {
      //           Navigator.push(
      //             context,
      //             MaterialPageRoute(builder: (context) => const AddPoultryItemScreen()),
      //           );
      //         },
      //       )
      //     : null,
      bottomNavigationBar: Container(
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
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          selectedItemColor: Colors.green,
          unselectedItemColor: Colors.grey,
          backgroundColor: Colors.white,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'الرئيسية', // Accueil in Arabic
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.history),
              activeIcon: Icon(Icons.history),
              label: 'السجل', // Historique in Arabic
            ),
            BottomNavigationBarItem(
              icon: Stack(
                children: [
                  const Icon(Icons.campaign),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: const Text(
                        '3', // Placeholder for notification count
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
              activeIcon: Stack(
                children: [
                  const Icon(Icons.campaign),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: const Text(
                        '3', // Placeholder for notification count
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
              label: 'السوق', // Notifications in Arabic
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.people),
              activeIcon: Icon(Icons.people),
              label: 'العملاء', // Gestion/Clients in Arabic
            ),
          ],
        ),
      ),
    );
  }

  // Méthode pour construire la page d'accueil
  Widget _buildHomePage(HomeViewModel homeViewModel) {
    return Column(
      children: [
        // Search Section
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const SizedBox(height: 5),
Directionality(
  textDirection: TextDirection.rtl,  
  child: TextField(
    onChanged: (value) => homeViewModel.setVilleFilter(value),
    decoration: InputDecoration(
      hintText: "ابحث بالمدينة...",
      prefixIcon: Icon(Icons.location_city, color: Colors.grey[600]),
      suffixIcon: IconButton(
        icon: const Icon(Icons.clear, color: Colors.grey),
        onPressed: () {
          homeViewModel.setVilleFilter('');
        },
      ),
      filled: true,
      fillColor: Colors.grey[100],
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.green, width: 2),
      ),
    ),
  ),
),
            ],
          ),
        ),
        // Items List
        homeViewModel.isLoading
            ? const Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: Colors.green),
                      SizedBox(height: 16),
                      Text('Chargement des articles...'),
                    ],
                  ),
                ),
              )
            : homeViewModel.items.isEmpty
                ? const Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'Aucun article trouvé',
                            style: TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                          Text(
                            'Essayez de modifier vos critères de recherche',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  )
                : Expanded(
                    child: ListView.builder(
                      itemCount: homeViewModel.items.length,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      itemBuilder: (context, index) {
                        final item = homeViewModel.items[index];
                        return GestureDetector(
                          onTap: () {
                            print("🟡 ITEM SÉLECTIONNÉ:");
                            print("Description: ${item.description}");
                            print("Fullname: ${item.userFullName}");
                            print("phone: ${item.phoneNumber}");
                            print("Image: ${item.imageUrl}");
                            print("Ville: ${item.ville}");
                            print("TOUT: ${item.toString()}");
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PoultryItemDetailScreen(item: item),
                              ),
                            );
                          },
                          child: Card(
                            elevation: 3,
                            margin: const EdgeInsets.only(bottom: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                                        ? Image.network(
                                            item.imageUrl!,
                                            width: 80,
                                            height: 80,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) {
                                              return Container(
                                                width: 80,
                                                height: 80,
                                                color: Colors.grey[300],
                                                child: const Icon(Icons.image, color: Colors.white, size: 36),
                                              );
                                            },
                                          )
                                        : Container(
                                            width: 80,
                                            height: 80,
                                            color: Colors.grey[300],
                                            child: const Icon(Icons.image, color: Colors.white, size: 36),
                                          ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          // item.userFullName ?? localizations.farmerName,
                                          item.userFullName ?? 'user',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.location_on, size: 14, color: Colors.redAccent),
                                            const SizedBox(width: 4),
                                            Text(
                                              item.ville,
                                              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 6,
                                          children: [
                                            _infoChip(Icons.scale, "${item.stock}/100", Colors.teal, 1),
                                            _infoChip(Icons.directions_walk, "${item.distance?.toStringAsFixed(1) ?? "--"} km", Colors.deepPurple, 0),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      _roundedIcon(Icons.phone, Colors.green, () async {
                                        final Uri uri = Uri(scheme: 'tel', path: item.phoneNumber);
                                        if (await canLaunchUrl(uri)) await launchUrl(uri);
                                      }),
                                      const SizedBox(height: 30),
                                      _roundedIcon(Icons.navigation_outlined, Colors.blueAccent, () {
                                        if (item.latitude != null && item.longitude != null) {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => NavigationPage(
                                                destinationLat: item.latitude!,
                                                destinationLng: item.longitude!,
                                                destinationName: item.name,
                                                farmName: item.farmName ?? 'Ferme ${item.name}',
                                              ),
                                            ),
                                          );
                                        }
                                      }),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),


                        );
                      },
                    ),
                  ),
      ],
    );
  }
}




