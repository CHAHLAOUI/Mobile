import 'package:flutter/material.dart';

class AuthState extends ChangeNotifier {
  String _phoneNumber = '';
  String _countryCode = '+212';
  
  String get phoneNumber => _phoneNumber;
  String get countryCode => _countryCode;
  String get fullPhoneNumber => _countryCode + _phoneNumber;
  
  void setPhoneNumber(String phone) {
    _phoneNumber = phone;
    notifyListeners();
  }
  
  void setCountryCode(String code) {
    _countryCode = code;
    notifyListeners();
  }
  
  void updateFullPhoneNumber(String country, String phone) {
    _countryCode = country;
    _phoneNumber = phone;
    notifyListeners();
  }
  
  void clearAuthData() {
    _phoneNumber = '';
    _countryCode = '+212';
    notifyListeners();
  }
}
