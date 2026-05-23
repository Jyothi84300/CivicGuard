import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  Locale _currentLocale = const Locale('en', 'US');
  
  Locale get currentLocale => _currentLocale;
  
  final Map<String, Locale> _supportedLanguages = {
    'English': const Locale('en', 'US'),
    'हिंदी': const Locale('hi', 'IN'),
    'தமிழ்': const Locale('ta', 'IN'),
    'తెలుగు': const Locale('te', 'IN'),
    'বাংলা': const Locale('bn', 'IN'),
    'ગુજરાતી': const Locale('gu', 'IN'),
    'ಕನ್ನಡ': const Locale('kn', 'IN'),
    'മലയാളം': const Locale('ml', 'IN'),
    'मराठी': const Locale('mr', 'IN'),
    'ਪੰਜਾਬੀ': const Locale('pa', 'IN'),
  };
  
  Map<String, Locale> get supportedLanguages => _supportedLanguages;
  
  LanguageProvider() {
    _loadLanguage();
  }
  
  void _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString('languageCode');
    final countryCode = prefs.getString('countryCode');
    
    if (languageCode != null && countryCode != null) {
      _currentLocale = Locale(languageCode, countryCode);
      notifyListeners();
    }
  }
  
  void setLanguage(Locale locale) async {
    _currentLocale = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('languageCode', locale.languageCode);
    await prefs.setString('countryCode', locale.countryCode ?? '');
    notifyListeners();
  }
  
  String getCurrentLanguageName() {
    return _supportedLanguages.entries
        .firstWhere((entry) => entry.value == _currentLocale)
        .key;
  }
}
