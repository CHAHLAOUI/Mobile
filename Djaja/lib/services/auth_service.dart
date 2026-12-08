import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  String? _verificationId;
  String? _phoneNumber;
  bool _isLoading = false;
  String? _error;
  int _resendAttempts = 0;
  static const int _maxResendAttempts = 3;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  User? get currentUser => _auth.currentUser;
  bool get canResend => _resendAttempts < _maxResendAttempts;
  int get resendAttempts => _resendAttempts;
  String? get phoneNumber => _phoneNumber;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  // Envoyer le code OTP
  Future<bool> sendOTP(String phoneNumber) async {
    _phoneNumber = phoneNumber;
    _setLoading(true);
    _setError(null);

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 60),
        
        verificationCompleted: (PhoneAuthCredential credential) async {
          print("🔄 Tentative de vérification automatique...");
          await _handleAutoVerification(credential);
        },
        
        verificationFailed: (FirebaseAuthException e) {
          print("❌ Échec de vérification: ${e.code} - ${e.message}");
          _setError(_getErrorMessage(e));
          _setLoading(false);
        },
        
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          _resendAttempts++;
          _setLoading(false);
          print("✅ Code OTP envoyé avec ID: $verificationId");
        },
        
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
          print("⏱️ Timeout de récupération automatique");
        },
      );
      
      return true;
    } catch (e) {
      print("❌ Exception lors de l'envoi: $e");
      _setError("Erreur lors de l'envoi du code");
      _setLoading(false);
      return false;
    }
  }

  // Gestion robuste de la vérification automatique
  Future<void> _handleAutoVerification(PhoneAuthCredential credential) async {
    try {
      await _performSignIn(credential);
      _setLoading(false);
      print("✅ Vérification automatique réussie");
    } catch (e) {
      print("❌ Erreur vérification automatique: $e");
      _setError("Vérification automatique échouée");
      _setLoading(false);
    }
  }

  // Méthode robuste pour la connexion avec gestion des erreurs PigeonUserDetails
  Future<UserCredential?> _performSignIn(PhoneAuthCredential credential) async {
    try {
      // Première tentative
      final userCredential = await _auth.signInWithCredential(credential);
      
      // Vérifier que l'utilisateur est bien connecté
      await _verifyUserConnection();
      
      return userCredential;
    } catch (e) {
      print("⚠️ Première tentative échouée: $e");
      
      // Si c'est l'erreur PigeonUserDetails, on essaie une approche alternative
      if (e.toString().contains('PigeonUserDetails') || 
          e.toString().contains('List<Object?>')) {
        
        print("🔄 Tentative de récupération après erreur PigeonUserDetails...");
        
        // Attendre un peu et vérifier l'état d'authentification
        await Future.delayed(const Duration(milliseconds: 500));
        
        // Forcer un refresh de l'état d'authentification
        await _auth.currentUser?.reload();
        
        // Vérifier si l'utilisateur est maintenant connecté malgré l'erreur
        if (_auth.currentUser != null) {
          print("✅ Utilisateur connecté malgré l'erreur PigeonUserDetails");
          return null; // Pas de UserCredential mais connexion réussie
        }
        
        // Si toujours pas connecté, essayer une deuxième fois
        try {
          await Future.delayed(const Duration(milliseconds: 1000));
          final retryCredential = await _auth.signInWithCredential(credential);
          await _verifyUserConnection();
          return retryCredential;
        } catch (retryError) {
          print("❌ Deuxième tentative échouée: $retryError");
          
          // Dernière vérification de l'état
          if (_auth.currentUser != null) {
            print("✅ Connexion réussie malgré les erreurs");
            return null;
          }
          
          rethrow;
        }
      } else {
        rethrow;
      }
    }
  }

  // Vérifier la connexion utilisateur
  Future<void> _verifyUserConnection() async {
    try {
      await _auth.currentUser?.reload();
      final user = _auth.currentUser;
      
      if (user != null) {
        print("✅ Utilisateur vérifié: ${user.uid}");
        print("📱 AAAAAAAAAAAAA Téléphone: ${user.phoneNumber}");
      } else {
        throw Exception("Utilisateur non connecté après vérification");
      }
    } catch (e) {
      print("❌ Erreur lors de la vérification utilisateur: $e");
      // Ne pas relancer l'erreur ici, juste logger
    }
  }

  // Vérifier le code OTP avec gestion robuste
  Future<bool> verifyOTP(String otpCode) async {
    if (_verificationId == null) {
      _setError("ID de vérification manquant");
      return false;
    }

    _setLoading(true);
    _setError(null);

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otpCode,
      );

      print("🔍 Tentative de vérification du code: $otpCode");
      
      // Utiliser notre méthode robuste
      await _performSignIn(credential);
      
      // Vérification finale de l'état d'authentification
      final isAuthenticated = await _checkFinalAuthState();
      
      _setLoading(false);
      
      if (isAuthenticated) {
        print("✅ Vérification OTP réussie");
        return true;
      } else {
        _setError("Échec de l'authentification");
        return false;
      }
      
    } on FirebaseAuthException catch (e) {
      print("❌ FirebaseAuthException: ${e.code} - ${e.message}");
      _setError(_getErrorMessage(e));
      _setLoading(false);
      return false;
    } catch (e) {
      print("❌ Exception générale lors de la vérification: $e");
      
      // Gestion spéciale pour l'erreur PigeonUserDetails
      if (e.toString().contains('PigeonUserDetails') || 
          e.toString().contains('List<Object?>')) {
        
        print("🔄 Gestion de l'erreur PigeonUserDetails...");
        
        // Attendre et vérifier l'état d'authentification
        await Future.delayed(const Duration(milliseconds: 1000));
        
        final isAuthenticated = await _checkFinalAuthState();
        _setLoading(false);
        
        if (isAuthenticated) {
          print("✅ Authentification réussie malgré l'erreur PigeonUserDetails");
          return true;
        } else {
          _setError("Code de vérification incorrect");
          return false;
        }
      } else {
        _setError("Erreur lors de la vérification");
        _setLoading(false);
        return false;
      }
    }
  }

  // Vérification finale de l'état d'authentification
  Future<bool> _checkFinalAuthState() async {
    try {
      // Attendre un peu pour que Firebase se synchronise
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Forcer un reload
      await _auth.currentUser?.reload();
      
      // Vérifier plusieurs fois si nécessaire
      for (int i = 0; i < 3; i++) {
        final user = _auth.currentUser;
        if (user != null) {
          print("✅ Utilisateur authentifié (tentative ${i + 1}): ${user.uid}");
          return true;
        }
        
        if (i < 2) {
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }
      
      print("❌ Aucun utilisateur trouvé après vérifications");
      return false;
    } catch (e) {
      print("❌ Erreur lors de la vérification finale: $e");
      return _auth.currentUser != null;
    }
  }

  // Renvoyer le code OTP
  Future<bool> resendOTP() async {
    if (!canResend || _phoneNumber == null) {
      _setError("Impossible de renvoyer le code");
      return false;
    }
    
    return await sendOTP(_phoneNumber!);
  }

  // Se déconnecter
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      _verificationId = null;
      _phoneNumber = null;
      _resendAttempts = 0;
      _setError(null);
      print("✅ Déconnexion réussie");
    } catch (e) {
      print("❌ Erreur lors de la déconnexion: $e");
      _setError("Erreur lors de la déconnexion");
    }
  }

  // Obtenir un message d'erreur lisible
  String _getErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-phone-number':
        return 'Le numéro de téléphone n\'est pas valide';
      case 'too-many-requests':
        return 'Trop de tentatives. Réessayez plus tard';
      case 'invalid-verification-code':
        return 'Le code de vérification est incorrect';
      case 'session-expired':
        return 'La session a expiré. Demandez un nouveau code';
      case 'credential-already-in-use':
        return 'Ce numéro est déjà utilisé par un autre compte';
      case 'operation-not-allowed':
        return 'L\'authentification par téléphone n\'est pas activée';
      case 'quota-exceeded':
        return 'Quota de SMS dépassé. Réessayez plus tard';
      case 'app-not-authorized':
        return 'Application non autorisée pour cette opération';
      case 'missing-verification-code':
        return 'Code de vérification manquant';
      case 'invalid-verification-id':
        return 'ID de vérification invalide';
      default:
        print("❌ Code d'erreur non géré: ${e.code}");
        return e.message ?? 'Une erreur est survenue';
    }
  }

  // Réinitialiser les erreurs
  void clearError() {
    _setError(null);
  }

  // Réinitialiser le service
  void reset() {
    _verificationId = null;
    _phoneNumber = null;
    _resendAttempts = 0;
    _isLoading = false;
    _error = null;
    notifyListeners();
  }

  // Vérifier l'état d'authentification (méthode publique)
  Future<bool> checkAuthState() async {
    return await _checkFinalAuthState();
  }
}