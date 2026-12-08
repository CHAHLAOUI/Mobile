












// // 1. First, add these dependencies to your pubspec.yaml:
// /*
// dependencies:
//   flutter:
//     sdk: tools
//   flutter_localizations:
//     sdk: flutter
//   intl: any

// dev_dependencies:
//   flutter_gen: ^5.3.2

// flutter:
//   generate: true
// */

// // 2. Create l10n.yaml in your project root:
// /*
// arb-dir: lib/l10n
// template-arb-file: intl_en.arb
// output-localization-file: app_localizations.dart
// output-class: S
// */

// // 3. lib/l10n/intl_en.arb
// {
//   "@@locale": "en",
//   "home": "Home",
//   "history": "History",
//   "market": "Market", 
//   "farms": "Farms",
//   "orderHistory": "Order History",
//   "farmsList": "Farms List",
//   "searchByCity": "Search by city...",
//   "loadingArticles": "Loading articles...",
//   "noArticlesFound": "No articles found",
//   "tryModifyingSearch": "Try modifying your search criteria",
//   "farmerName": "Farmer Name"
// }

// // 4. lib/l10n/intl_fr.arb  
// {
//   "@@locale": "fr",
//   "home": "Accueil",
//   "history": "Historique",
//   "market": "Marché",
//   "farms": "Fermes", 
//   "orderHistory": "Historique des commandes",
//   "farmsList": "Liste des fermes",
//   "searchByCity": "Rechercher par ville...",
//   "loadingArticles": "Chargement des articles...",
//   "noArticlesFound": "Aucun article trouvé",
//   "tryModifyingSearch": "Essayez de modifier vos critères de recherche",
//   "farmerName": "Nom du fermier"
// }

// // 5. lib/l10n/intl_ar.arb
// {
//   "@@locale": "ar",
//   "home": "الرئيسية",
//   "history": "السجل", 
//   "market": "السوق",
//   "farms": "المزارع",
//   "orderHistory": "سجل الطلبات",
//   "farmsList": "قائمة المزارع",
//   "searchByCity": "ابحث بالمدينة...",
//   "loadingArticles": "جاري تحميل المقالات...",
//   "noArticlesFound": "لم يتم العثور على مقالات",
//   "tryModifyingSearch": "جرب تعديل معايير البحث",
//   "farmerName": "اسم المزارع"
// }

// 6. Updated HomeScreenFarmer widget:
import 'package:djaj/BarNavigation/History_farmer_Page.dart';
import 'package:djaj/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';// Add this import

// --- Your existing imports ---
import 'package:djaj/BarNavigation/NotificationsPage.dart';
import 'package:djaj/BarNavigation/farm_list_page.dart';
import 'package:djaj/view_models/user_view_model.dart';
import 'package:djaj/views/home/NavigationPage.dart';
import 'package:djaj/views/home/search_test.dart';
import 'package:djaj/view_models/home_view_model.dart';
import 'package:djaj/views/Home/AddPoultryItemScreen.dart';
import 'package:djaj/widgets/profile_menu_dialog.dart';
import 'package:djaj/views/Home/PoultryItemDetailScreen.dart';

class HomeScreenFarmer extends StatefulWidget {
  const HomeScreenFarmer({super.key});

  @override
  _HomeScreenFarmerState createState() => _HomeScreenFarmerState();
}

class _HomeScreenFarmerState extends State<HomeScreenFarmer> {
  int _currentIndex = 0;

  Widget _tagItem(String text, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _circleActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 20),
        onPressed: onPressed,
      ),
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
    final localizations = S.of(context)!; // Get localizations

    Widget getCurrentPage() {
      switch (_currentIndex) {
        case 0:
          return _buildHomePage(homeViewModel);
        case 1:
          return const AllOrdersPage();
        case 2:
          return const SimpleNotificationsPage();
        case 3:
          return const FarmsListScreen();
        default:
          return _buildHomePage(homeViewModel);
      }
    }

    String getAppBarTitle() {
      switch (_currentIndex) {
        case 0:
          return localizations.home;
        case 1:
          return localizations.orderHistory;
        case 2:
          return localizations.market;
        case 3:
          return localizations.farmsList;
        default:
          return localizations.home;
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
                  Image.asset('assets/images/logo.png', width: 24, height: 24),
                  const SizedBox(width: 8),
                  Text(
                    getAppBarTitle(),
                    style: const TextStyle(color: Colors.black),
                  ),
                ],
              ),
            ),
      body: getCurrentPage(),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              elevation: 4,
              child: const Icon(Icons.add, size: 28),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddPoultryItemScreen()),
                );
              },
            )
          : null,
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
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: const Icon(Icons.home),
              label: localizations.home,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.history),
              activeIcon: const Icon(Icons.history),
              label: localizations.history,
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
                        '3',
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
                        minWidth: 10,
                        minHeight: 10,
                      ),
                      child: const Text(
                        '3',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 7,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
              label: localizations.market,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.agriculture),
              activeIcon: const Icon(Icons.agriculture),
              label: localizations.farms,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomePage(HomeViewModel homeViewModel) {
    final localizations = S.of(context)!;
    
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const SizedBox(height: 5),
              TextField(
                onChanged: (value) => homeViewModel.setVilleFilter(value),
                decoration: InputDecoration(
                  hintText: localizations.searchByCity,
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
            ],
          ),
        ),

        homeViewModel.isLoading
            ? Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(color: Colors.green, strokeWidth: 2, ),
                      const SizedBox(height: 16),
                      Text(localizations.loadingArticles),
                    ],
                  ),
                ),
              )
            : homeViewModel.items.isEmpty
                ? Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.search_off, size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          Text(
                            localizations.noArticlesFound,
                            style: const TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                          Text(
                            localizations.tryModifyingSearch,
                            style: const TextStyle(color: Colors.grey),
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
                                          item.userFullName ?? localizations.farmerName,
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
  