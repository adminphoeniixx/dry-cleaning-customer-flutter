import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../api/app_api.dart';
import '../api/constants/api_constants.dart';
import '../models/customer_user.dart';
import '../services/auth_service.dart';

class AuthController extends ChangeNotifier {
  AuthController({ApiClient? apiClient})
    : _api = apiClient ?? appApiClient,
      _prefs = SharedPreferences.getInstance() {
    _service = AuthService(_api);
  }
  final ApiClient _api;
  final Future<SharedPreferences> _prefs;
  late final AuthService _service;
  CustomerUser? user;
  String? phone;
  String? error;
  int resendIn = 0;
  bool isLoading = false;
  bool get isAuthenticated => user != null;

  Future<void> restoreSession() async {
    final prefs = await _prefs;
    final token = prefs.getString(ApiConstants.tokenKey);
    final rawUser = prefs.getString(ApiConstants.userKey);
    if (token != null && rawUser != null) {
      _api.setToken(token);
      user = CustomerUser.fromJson(
        Map<String, dynamic>.from(jsonDecode(rawUser) as Map),
      );
      notifyListeners();
    }
  }

  Future<bool> sendOtp(String value) async {
    final normalized = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (!RegExp(r'^[6-9][0-9]{9}$').hasMatch(normalized)) {
      error = 'Enter a valid 10-digit Indian mobile number.';
      notifyListeners();
      return false;
    }
    return _run(() async {
      final result = await _service.sendOtp(normalized);
      phone = normalized;
      resendIn = result.resendIn;
    }, messageOnSuccess: '');
  }

  Future<bool> verifyOtp(String otp) async {
    if (phone == null) return false;
    if (!RegExp(r'^\d{4}$').hasMatch(otp)) {
      error = 'Enter the 4-digit OTP.';
      notifyListeners();
      return false;
    }
    return _run(() async {
      final result = await _service.verifyOtp(phone!, otp);
      _api.setToken(result.token);
      user = result.user;
      final prefs = await _prefs;
      await prefs.setString(ApiConstants.tokenKey, result.token);
      await prefs.setString(ApiConstants.userKey, jsonEncode(user!.toJson()));
    });
  }

  Future<bool> updateProfile(String name, String email) => _run(() async {
    user = await _service.updateProfile(name: name, email: email);
    final prefs = await _prefs;
    await prefs.setString(ApiConstants.userKey, jsonEncode(user!.toJson()));
  });
  Future<void> logout() async {
    try {
      await _service.logout();
    } catch (_) {}
    final prefs = await _prefs;
    await prefs.remove(ApiConstants.tokenKey);
    await prefs.remove(ApiConstants.userKey);
    _api.setToken(null);
    user = null;
    notifyListeners();
  }

  Future<bool> _run(
    Future<void> Function() action, {
    String messageOnSuccess = '',
  }) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on ApiException catch (e) {
      error = e.message;
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
