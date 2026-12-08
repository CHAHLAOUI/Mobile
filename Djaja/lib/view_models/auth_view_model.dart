import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthViewModel extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String? _verificationId;
  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;
  User? get currentUser => _auth.currentUser;
  bool get isAuthenticated => _auth.currentUser != null;

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _error = error;
    notifyListeners();
  }

  Future<void> verifyPhoneNumber({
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
          await _auth.signInWithCredential(credential);
          setLoading(false);
          onVerified();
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

  Future<bool> verifyOTP({
    required String otp,
    required Function onSuccess,
    required Function(String) onError,
  }) async {
    setLoading(true);
    setError(null);

    try {
      if (_verificationId == null) {
        setLoading(false);
        setError('Verification ID is null');
        onError('Verification ID is null');
        return false;
      }

      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otp,
      );

      await _auth.signInWithCredential(credential);
      setLoading(false);
      onSuccess();
      return true;
    } catch (e) {
      setLoading(false);
      setError(e.toString());
      onError(e.toString());
      return false;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    notifyListeners();
  }
}
