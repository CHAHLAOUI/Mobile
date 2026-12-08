import 'package:flutter/material.dart';
import 'package:djaj/views/Auth/OTP.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:djaj/view_models/user_view_model.dart';
import 'package:djaj/views/Home/HomePageBuyer.dart';
import 'package:djaj/views/Home/HomeScreenFarmer.dart';
import 'package:provider/provider.dart';

class SignupViewModel extends ChangeNotifier
{
  final TextEditingController phoneController = TextEditingController();
  String countryCode = '+212';
  BuildContext? _context;

  void setContext(BuildContext context) {
    _context = context;
  }

  void updateCountryCode(String code) {
    countryCode = code;
    notifyListeners();
  }

  String get fullPhoneNumber {
    String phoneNumberOnly = phoneController.text.trim();
    return countryCode + phoneNumberOnly;
  }

  bool validatePhoneNumber()
  {
    String phoneNumberOnly = phoneController.text.trim();

    // Vérification plus stricte du format du numéro de téléphone
    if (phoneNumberOnly.isEmpty) {
      return false;
    }
    
    // Vérifier que le numéro contient exactement 10 chiffres
    if (phoneNumberOnly.length != 10) {
      return false;
    }
    
    // Vérifier que le numéro ne contient que des chiffres

    if (!RegExp(r'^[0-9]+$').hasMatch(phoneNumberOnly))
    {
      return false;
    }
    return true;
  }

  void goToOtpScreen() async {
    if (_context == null) return;
    
if (!validatePhoneNumber()) {
  showModalBottomSheet(
    context: _context!,
    isScrollControlled: false,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => const Padding(
      padding: EdgeInsets.all(20.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: Colors.red, size: 30),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              "يرجى إدخال رقم هاتف صالح مكوّن من 10 أرقام",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    ),
  );
  return;
}




    // Vérifier si l'utilisateur est déjà connecté
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      print("✅ Utilisateur déjà connecté: ${currentUser.uid}");
      
      // Vérifier si l'utilisateur a un profil
      final userViewModel = Provider.of<UserViewModel>(_context!, listen: false);
      await userViewModel.fetchCurrentUser();
      
      if (userViewModel.currentUser != null) {
        // L'utilisateur a un profil, naviguer vers l'écran approprié selon le rôle
        if (userViewModel.currentUser!.isFarmer) {
          Navigator.pushReplacement(
            _context!,
            MaterialPageRoute(builder: (context) => const HomeScreenFarmer()),
          );
        } else {
          Navigator.pushReplacement(
            _context!,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        }
      } else {
        // L'utilisateur est connecté mais n'a pas de profil, naviguer vers SelectRole
        Navigator.pushReplacement(
          _context!,
          MaterialPageRoute(
            builder: (context) => OtpVerificationScreen(
              phoneNumber: fullPhoneNumber,
            ),
          ),
        );
      }
      return;
    }

    // L'utilisateur n'est pas connecté, naviguer vers l'écran OTP
    Navigator.pushReplacement(
      _context!,
      MaterialPageRoute(
        builder: (context) => OtpVerificationScreen(
          phoneNumber: fullPhoneNumber,
        ),
      ),
    );
  }

  @override

  void dispose()
  {
    phoneController.dispose();
    super.dispose();
  }
}


