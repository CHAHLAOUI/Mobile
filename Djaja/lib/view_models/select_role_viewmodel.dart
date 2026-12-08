import 'package:flutter/material.dart';

class SelectRoleViewModel extends ChangeNotifier {
  String? _selectedRole;
  final String phoneNumber;

  SelectRoleViewModel({required this.phoneNumber});

  String? get selectedRole => _selectedRole;

  void selectRole(String role) {
    _selectedRole = role;
    notifyListeners();
  }

  bool get canContinue => _selectedRole != null;

  void navigateToCreateAccount(BuildContext context) {
    if (!canContinue) return;
    
    Navigator.pushNamed(
      context,
      '/create_account',
      arguments: {
        'phoneNumber': phoneNumber,
        'role': _selectedRole,
      },
    );
  }
}
