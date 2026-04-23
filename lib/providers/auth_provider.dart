import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final Box _userBox = Hive.box('users');
  final Box _settingsBox = Hive.box('settings');
  
  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  AuthProvider() {
    _seedAdmin();
    _loadSession();
  }

  void _seedAdmin() async {
    if (!_userBox.containsKey('admin')) {
      final admin = UserModel(
        username: 'admin',
        password: _hashPassword('admin123'),
        whatsapp: '081234567890',
        role: 'admin',
      );
      await _userBox.put('admin', admin.toMap());
    }
  }

  void _loadSession() {
    final username = _settingsBox.get('currentUser');
    if (username != null) {
      final userData = _userBox.get(username);
      if (userData != null) {
        _currentUser = UserModel.fromMap(userData);
      }
    }
  }

  String _hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  Future<bool> register(String username, String password, String whatsapp) async {
    if (_userBox.containsKey(username)) return false;
    
    final newUser = UserModel(
      username: username,
      password: _hashPassword(password),
      whatsapp: whatsapp,
    );
    
    await _userBox.put(username, newUser.toMap());
    return true;
  }

  Future<bool> login(String username, String password) async {
    final userData = _userBox.get(username);
    if (userData == null) return false;
    
    final user = UserModel.fromMap(userData);
    if (user.password == _hashPassword(password)) {
      _currentUser = user;
      await _settingsBox.put('currentUser', username);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    _currentUser = null;
    await _settingsBox.delete('currentUser');
    notifyListeners();
  }

  Future<bool> updateProfile({
    required String newUsername,
    required String newWhatsapp,
    String? newPassword,
  }) async {
    if (_currentUser == null) return false;
    
    final oldUsername = _currentUser!.username;
    
    // If username changes, check if new one exists
    if (newUsername != oldUsername && _userBox.containsKey(newUsername)) {
      return false;
    }

    final updatedUser = UserModel(
      username: newUsername,
      password: newPassword != null && newPassword.isNotEmpty 
          ? _hashPassword(newPassword) 
          : _currentUser!.password,
      whatsapp: newWhatsapp,
      role: _currentUser!.role,
    );

    if (newUsername != oldUsername) {
      // Migrate Hive record
      await _userBox.put(newUsername, updatedUser.toMap());
      await _userBox.delete(oldUsername);
      
      // Update session
      await _settingsBox.put('currentUser', newUsername);
    } else {
      await _userBox.put(oldUsername, updatedUser.toMap());
    }

    _currentUser = updatedUser;
    notifyListeners();
    return true;
  }
}
