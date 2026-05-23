import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppStateProvider extends ChangeNotifier {
  final SharedPreferences _prefs;
  
  AppStateProvider(this._prefs) {
    _loadAppState();
  }
  
  bool _hasSelectedLanguage = false;
  bool _isLoggedIn = false;
  bool _hasCompletedProfile = false;
  String? _userPhoneNumber;
  String? _userName;
  String? _userEmail;
  String? _aadhaarNumber;
  
  // Getters
  bool get hasSelectedLanguage => _hasSelectedLanguage;
  bool get isLoggedIn => _isLoggedIn;
  bool get hasCompletedProfile => _hasCompletedProfile;
  String? get userPhoneNumber => _userPhoneNumber;
  String? get userName => _userName;
  String? get userEmail => _userEmail;
  String? get aadhaarNumber => _aadhaarNumber;
  
  void _loadAppState() {
    _hasSelectedLanguage = _prefs.getBool('hasSelectedLanguage') ?? false;
    _isLoggedIn = _prefs.getBool('isLoggedIn') ?? false;
    _hasCompletedProfile = _prefs.getBool('hasCompletedProfile') ?? false;
    _userPhoneNumber = _prefs.getString('userPhoneNumber');
    _userName = _prefs.getString('userName');
    _userEmail = _prefs.getString('userEmail');
    _aadhaarNumber = _prefs.getString('aadhaarNumber');
  }
  
  void setLanguageSelected() {
    _hasSelectedLanguage = true;
    _prefs.setBool('hasSelectedLanguage', true);
    notifyListeners();
  }
  
  void setLoggedIn(String phoneNumber) {
    _isLoggedIn = true;
    _userPhoneNumber = phoneNumber;
    _prefs.setBool('isLoggedIn', true);
    _prefs.setString('userPhoneNumber', phoneNumber);
    notifyListeners();
  }
  
  void setProfileCompleted({
    required String name,
    required String email,
    String? aadhaarNumber,
  }) {
    _hasCompletedProfile = true;
    _userName = name;
    _userEmail = email;
    _aadhaarNumber = aadhaarNumber;
    
    _prefs.setBool('hasCompletedProfile', true);
    _prefs.setString('userName', name);
    _prefs.setString('userEmail', email);
    if (aadhaarNumber != null) {
      _prefs.setString('aadhaarNumber', aadhaarNumber);
    }
    notifyListeners();
  }
  
  void logout() {
    _isLoggedIn = false;
    _hasCompletedProfile = false;
    _userPhoneNumber = null;
    _userName = null;
    _userEmail = null;
    _aadhaarNumber = null;
    
    _prefs.clear();
    notifyListeners();
  }
}
