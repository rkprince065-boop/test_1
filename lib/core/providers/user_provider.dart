import 'package:flutter/material.dart';

// ChangeNotifier allows this class to broadcast updates to the UI
class UserProvider extends ChangeNotifier {
  String? _role; // 'student' or 'tutor'
  String? _name;

  // Getters so our UI can read the data
  String? get role => _role;
  String? get name => _name;
  
  // Quick check to see if someone is currently logged in
  bool get isStudent => _role == 'student';
  bool get isTutor => _role == 'tutor';

  // Method to log the user in and update the global state
  void setUser(String role, String name) {
    _role = role;
    _name = name;
    notifyListeners(); // 📢 Tells all connected screens to rebuild with new data!
  }

  // Method to clear data on logout
  void logout() {
    _role = null;
    _name = null;
    notifyListeners();
  }
}