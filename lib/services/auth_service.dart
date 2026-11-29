import 'dart:convert';

import 'package:flutter/cupertino.dart';

import '../core/cache_helper.dart';

class AuthService extends ChangeNotifier {
  AuthService._internal();
  static final AuthService instance =AuthService._internal();
  factory AuthService()=> instance;

  static const String _accountsKey = "accounts";
  static const String _currentUserKey = "currentUser";

  bool get isLoggedIn {
    return Cachehelper.getValue(key: _currentUserKey) != null;
  }

  String? get currentUser {
    return Cachehelper.getValue(key: _currentUserKey);
  }

  Map<String, dynamic> _getAccounts() {
    final accountsJson = Cachehelper.getValue(key: _accountsKey);

    if (accountsJson == null) {
      return {};
    }

    return jsonDecode(accountsJson) as Map<String, dynamic>;
  }

  Future<String?> signUp(String username, String password) async {
    final accounts = _getAccounts();

    final normalizedUsername = username.trim().toLowerCase();

    if (accounts.containsKey(normalizedUsername)) {
      return 'Username already exists';
    }

    accounts[normalizedUsername] = password;

    await Cachehelper.setStringValue(
      key: _accountsKey,
      value: jsonEncode(accounts),
    );

    return 'Account created';
  }


  Future<String?> login(String username, String password) async {
    final accounts = _getAccounts();

    final normalizedUsername = username.trim().toLowerCase();

    if (!accounts.containsKey(normalizedUsername) ||
        accounts[normalizedUsername] != password) {
      return 'Wrong username or password';
    }

    await Cachehelper.setStringValue(
      key: _currentUserKey,
      value: normalizedUsername,
    );

    notifyListeners();

    return null;
  }


  Future<void> logout() async {
    await Cachehelper.removeValue(key: _currentUserKey);

    notifyListeners();
  }
}
