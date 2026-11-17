import '../api/api_client.dart';
import '../models/customer_user.dart';

class OtpSendResult {
  const OtpSendResult({
    required this.message,
    required this.expiresIn,
    required this.resendIn,
    required this.isNewUser,
  });
  final String message;
  final int expiresIn, resendIn;
  final bool isNewUser;
  factory OtpSendResult.fromJson(Map<String, dynamic> json) => OtpSendResult(
    message: '${json['message'] ?? 'OTP sent'}',
    expiresIn: (json['expires_in'] as num?)?.toInt() ?? 900,
    resendIn: (json['resend_in'] as num?)?.toInt() ?? 30,
    isNewUser: json['is_new_user'] == true,
  );
}

class AuthResult {
  const AuthResult({
    required this.token,
    required this.user,
    required this.isNewUser,
  });
  final String token;
  final CustomerUser user;
  final bool isNewUser;
  factory AuthResult.fromJson(Map<String, dynamic> json) => AuthResult(
    token: '${json['token']}',
    user: CustomerUser.fromJson(Map<String, dynamic>.from(json['user'] as Map)),
    isNewUser: json['is_new_user'] == true,
  );
}

class AuthService {
  AuthService(this._api);
  final ApiClient _api;
  Future<OtpSendResult> sendOtp(String phone) async => OtpSendResult.fromJson(
    Map<String, dynamic>.from(
      await _api.post(
        '/auth/otp/send',
        body: {'phone': phone, 'app': 'customer'},
      ) as Map,
    ),
  );
  Future<AuthResult> verifyOtp(
    String phone,
    String otp, {
    String deviceName = 'Customer App',
  }) async => AuthResult.fromJson(
    Map<String, dynamic>.from(
      await _api.post(
        '/auth/otp/verify',
        body: {
          'phone': phone,
          'otp': otp,
          'app': 'customer',
          'device_name': deviceName,
        },
      ) as Map,
    ),
  );
  Future<CustomerUser> getMe() async {
    final response = Map<String, dynamic>.from(await _api.get('/me') as Map);
    final user = response['data'] is Map ? response['data'] as Map : response;
    return CustomerUser.fromJson(Map<String, dynamic>.from(user));
  }

  Future<CustomerUser> updateProfile({
    required String name,
    String? email,
  }) async {
    final response = Map<String, dynamic>.from(
      await _api.put(
        '/me',
        body: {
          'name': name,
          if (email != null && email.isNotEmpty) 'email': email,
        },
      ) as Map,
    );
    final user = response['data'] is Map ? response['data'] as Map : response;
    return CustomerUser.fromJson(Map<String, dynamic>.from(user));
  }

  Future<void> registerDevice({
    required String token,
    required String platform,
  }) async => _api.post(
    '/devices',
    body: {'token': token, 'platform': platform, 'app': 'customer'},
  );
  Future<void> unregisterDevice({String? token}) =>
      _api.delete('/devices', body: {'token': ?token});
  Future<void> logout() async => _api.post('/auth/logout');
}
