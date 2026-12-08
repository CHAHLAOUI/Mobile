import 'package:djaj/views/admin/AdminDashboardScreen.dart';
import 'package:flutter/material.dart';
import 'package:djaj/views/Auth/SignupScreen.dart';
import 'package:provider/provider.dart';
import 'package:djaj/view_models/user_view_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:djaj/views/Home/HomePageBuyer.dart';
import 'package:djaj/views/Home/HomeScreenFarmer.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    // Utiliser addPostFrameCallback pour éviter les problèmes pendant l'initialisation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkUserAndNavigate();
    });
  }

  Future<void> _checkUserAndNavigate() async {
    await Future.delayed(const Duration(seconds: 2));
  
    if (!mounted) return;
  
    final currentUser = FirebaseAuth.instance.currentUser;

    
    print("🔍 Vérification de l'utilisateur au démarrage");
    

    if (currentUser != null)
    
    {
      print("✅ Utilisateur connecté: ${currentUser.uid}");
      // User is logged in, fetch user data
      if (!mounted) return;
      final userViewModel = Provider.of<UserViewModel>(context, listen: false);
      await userViewModel.fetchCurrentUser();
    
      if (!mounted) return;
      if (userViewModel.currentUser != null) {
        final role = userViewModel.currentUser!.role;
        if (!_isNavigating) {
          setState(() {
            _isNavigating = true;
          });

          Future.delayed(Duration.zero, () {
            if (!mounted) return;

            if (userViewModel.currentUser!.isAdmin) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => AddPricesPage()),
              );
            } else if (userViewModel.currentUser!.isFarmer) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const HomeScreenFarmer()),
              );
            } else {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const HomeScreen()),
              );
            }
          });
        }
        return;
      }

       else {
        print("⚠️ Utilisateur connecté mais sans profil, redirection vers la sélection du rôle");
        // L'utilisateur est connecté mais n'a pas de profil, rediriger vers SelectRole
        if (!_isNavigating) {
          setState(() {
            _isNavigating = true;
          });
          
          Future.delayed(Duration.zero, () {
            if (!mounted) return;
            
            
        print("⚠️ ⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️a sélection du rôle");
            Navigator.pushReplacement(

              context,
              MaterialPageRoute(
                builder: (context) => const SignupScreen(),
                // builder: (context) => SelectRoleScreen(
                //   phoneNumber: currentUser.phoneNumber ?? "",
                // ),
              ),
            );
          });
        }
        return;
      }
    } else {
      print("⚠️ Aucun utilisateur connecté, redirection vers l'inscription");
    }
  
          print("🔄🔄🔄🔄🔄🔄🔄 Redirection vers l'écran d'inscription");
    if (!mounted || _isNavigating) return;
  
    // No user or no user data, go to signup
    setState(() {
      _isNavigating = true;
    });
    
    // Utiliser Future.delayed pour éviter les problèmes de navigation pendant le build
    Future.delayed(Duration.zero, () {
      if (!mounted) return;
      
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const SignupScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/logo.png',
              width: 100,
              height: 100,
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(
                      color: Colors.green,
                      strokeWidth: 2, 
                    ),
          ],
        ),
      ),
    );
  }
}
