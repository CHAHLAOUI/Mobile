import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:djaj/view_models/user_view_model.dart';
import 'package:djaj/views/Home/HomePageBuyer.dart';
import 'package:djaj/views/Home/HomeScreenFarmer.dart';
import 'package:djaj/views/Auth/SelectRole.dart';
import 'package:provider/provider.dart';

class AuthHelper {
  // Vérifier si l'utilisateur est connecté et le rediriger vers l'écran approprié
  static Future<bool> checkAuthAndRedirect(BuildContext context) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    
    if (currentUser != null) {
      print("✅ Utilisateur déjà connecté: ${currentUser.uid}");
      
      // Vérifier si l'utilisateur a un profil
      final userViewModel = Provider.of<UserViewModel>(context, listen: false);
      await userViewModel.fetchCurrentUser();
      
      if (userViewModel.currentUser != null) {
        // L'utilisateur a un profil, naviguer vers l'écran approprié selon le rôle
        if (userViewModel.currentUser!.role == 'farmer') {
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
        return true;
      } else {
        // L'utilisateur est connecté mais n'a pas de profil, naviguer vers SelectRole
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => SelectRoleScreen(
              phoneNumber: currentUser.phoneNumber ?? "",
            ),
          ),
        );
        return true;
      }
    }
    
    // L'utilisateur n'est pas connecté
    return false;
  }

  // Déconnecter l'utilisateur
  static Future<void> signOut(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      // Rediriger vers l'écran de connexion
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    } catch (e) {
      print("❌ Erreur lors de la déconnexion: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur lors de la déconnexion: $e")),
      );
    }
  }
}
