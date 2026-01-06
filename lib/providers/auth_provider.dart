import 'package:flutter/foundation.dart';

class AuthProvider with ChangeNotifier {
  Map<String, dynamic>? _userData;
  String? _token;

  Map<String, dynamic>? get userData => _userData;
  String? get token => _token;
  bool get isAuthenticated => _userData != null && _token != null;

  void login(Map<String, dynamic> userData, String token) {
    _userData = userData;
    _token = token;
    notifyListeners();
  }

  void logout() {
    _userData = null;
    _token = null;
    notifyListeners();
  }
}

