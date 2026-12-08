import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OtpVerificationViewModel extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String? _verificationId;
  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _error = error;
    notifyListeners();
  }

  Future<void> sendCode({
    required String phoneNumber,
    required Function onCodeSent,
    required Function(String) onError,
    required Function onVerified,
  }) async {
    setLoading(true);
    setError(null);

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          try {
            await _auth.signInWithCredential(credential);
            setLoading(false);
            onVerified();
          } catch (e) {
            setLoading(false);
            setError(e.toString());
            onError(e.toString());
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          setLoading(false);
          setError(e.message);
          onError(e.message ?? 'Verification failed');
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          setLoading(false);
          onCodeSent();
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
      );
    } catch (e) {
      setLoading(false);
      setError(e.toString());
      onError(e.toString());
    }
  }

  Future<void> verifyCode({
    required String code,
    required Function onSuccess,
    required Function(String) onError,
  }) async {
    setLoading(true);
    setError(null);

    if (_verificationId == null) {
      setLoading(false);
      setError('Verification ID is null');
      onError('Verification ID is null');
      return;
    }

    final credential = PhoneAuthProvider.credential(
      verificationId: _verificationId!,
      smsCode: code,
    );

    try {
      await _auth.signInWithCredential(credential);
      setLoading(false);
      onSuccess();
    } on FirebaseAuthException catch (e) {
      // Erreur standard Firebase, ex: code invalide
      setLoading(false);
      setError(e.message);
      onError(e.message ?? 'FirebaseAuthException');
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('PigeonUserDetails')) {
        // Ignorer cette erreur spécifique et considérer l'utilisateur connecté
        setLoading(false);
        onSuccess();
      } else {
        // Toute autre erreur
        setLoading(false);
        setError(msg);
        onError(msg);
      }
    }
  }

  // Vérifier si l'utilisateur est déjà connecté
  bool isUserLoggedIn() {
    return _auth.currentUser != null;
  }

  // Obtenir l'ID de l'utilisateur actuel
  String? getCurrentUserId() {
    return _auth.currentUser?.uid;
  }

  void resetState() {
    _isLoading = false;
    _error = null;
    _verificationId = null;
    notifyListeners();
  }

  @override
  void dispose() {
    resetState();
    super.dispose();
  }
}
