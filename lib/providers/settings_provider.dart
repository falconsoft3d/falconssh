import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider with ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  static const String _pinKey = 'app_pin';
  static const String _pinEnabledKey = 'pin_enabled';
  static const String _privateModeKey = 'private_mode';

  ThemeMode _themeMode = ThemeMode.system;
  String _pin = '';
  bool _pinEnabled = false;
  bool _isPrivateMode = false;
  bool _isInitialized = false;
  bool _isAuthenticated = false;

  ThemeMode get themeMode => _themeMode;
  String get pin => _pin;
  bool get pinEnabled => _pinEnabled;
  bool get isPrivateMode => _isPrivateMode;
  bool get isInitialized => _isInitialized;
  bool get isAuthenticated => _isAuthenticated;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Load Theme
    final themeIndex = prefs.getInt(_themeKey) ?? 0;
    _themeMode = ThemeMode.values[themeIndex];
    
    // Load PIN
    _pin = prefs.getString(_pinKey) ?? '';
    _pinEnabled = prefs.getBool(_pinEnabledKey) ?? false;

    // Load Private Mode
    _isPrivateMode = prefs.getBool(_privateModeKey) ?? false;
    
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeKey, mode.index);
    notifyListeners();
  }

  Future<void> setPin(String newPin) async {
    _pin = newPin;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pinKey, newPin);
    notifyListeners();
  }

  Future<void> setPinEnabled(bool enabled) async {
    _pinEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_pinEnabledKey, enabled);
    notifyListeners();
  }

  Future<void> setPrivateMode(bool enabled) async {
    _isPrivateMode = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_privateModeKey, enabled);
    notifyListeners();
  }

  void authenticate() {
    _isAuthenticated = true;
    notifyListeners();
  }

  void lock() {
    _isAuthenticated = false;
    notifyListeners();
  }
}
