import 'package:dio/dio.dart';

import 'package:e_commerce_elect/src/core/network/api_client.dart';
import 'package:e_commerce_elect/src/core/network/api_error.dart';
import 'package:e_commerce_elect/src/core/network/store_connection.dart';
import 'package:e_commerce_elect/src/feature/auth/model/shopper_model.dart';

class DataAuth {
  DataAuth(this._client);
  final Dio _client;

  Future<Shopper> authenticate(
    String email,
    String password, {
    String? name,
    String? phone,
  }) async {
    final register = name != null;
    try {
      final response = await _client.post(
        '$baseUrl/v1/auth/${register ? "signup" : "signin"}',
        data: {
          'email': email,
          'password': password,
          if (register) ...{
            'name': name,
            'phone': phone,
            'rePassword': password,
          },
        },
      );
      final data = response.data;
      if (data is! Map ||
          data['token'] is! String ||
          (data['token'] as String).trim().isEmpty) {
        if (register && data is Map && data['message'] == 'success') {
          return authenticate(email, password);
        }
        if (register) {
          throw const CheckSignIn(
            'No session in the store reply [SESSION]. Check sign-in before registering again.',
          );
        }
        throw const ShopError(
          'No sign-in session received [SESSION]. Try signing in again.',
        );
      }
      final profile = data['user'];
      return Shopper(
        profile is Map && profile['name'] is String
            ? profile['name']
            : name ?? email,
        profile is Map && profile['email'] is String ? profile['email'] : email,
        data['token'],
        phone: profile is Map && profile['phone'] is String
            ? profile['phone']
            : phone,
      );
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final body = e.response?.data;
      final details = body is Map ? body['errors'] : null;
      final problem = details is List ? details.firstOrNull : details;
      final field = problem is Map
          ? (problem['param'] ?? problem['path'])
          : null;
      final message = [
        if (body is Map) body['message'],
        if (problem is Map) problem['msg'],
      ].join(' ').toLowerCase();
      if (register &&
          (code == 409 ||
              message.contains('already') ||
              message.contains('exists') ||
              message.contains('in use'))) {
        throw const CheckSignIn(
          'This email is already registered. Sign in with it or use a different email.',
        );
      }
      if (code == null || code >= 500) {
        final issue = connectionIssue(e);
        if (register) {
          throw CheckSignIn(
            '$issue Your account may already exist. Check sign-in before registering again.',
          );
        }
        throw ShopError(issue);
      }
      if (chromeDev && code == 404 && body is! Map) {
        throw const ShopError(
          'Route could not be reached [DEV-404]. Try another network or launch Run-Local-Chrome.bat for a separate demo account.',
        );
      }
      if (code == 403 || (body is! Map && code != 429)) {
        throw ShopError(
          'Store access denied or unavailable [HTTP $code]. Try another network or try later.',
        );
      }
      if ([400, 401, 422].contains(code)) {
        if (!register) throw const ShopError('Incorrect email or password.');
        throw ShopError(switch (field) {
          'phone' =>
            'Mobile rejected. Use an Egyptian mobile starting with 010, 011, 012 or 015.',
          'email' =>
            'Email rejected. Check the spelling or use a different email.',
          'name' =>
            'Name rejected. Enter a full name of at least 3 characters.',
          'rePassword' => 'Passwords do not match.',
          'password' =>
            message.contains('confirmation')
                ? 'Passwords do not match.'
                : 'Password rejected. Try 8 or more characters with letters and numbers.',
          _ =>
            'Registration was rejected. Check the details or sign in if already registered.',
        });
      }
      rethrow;
    }
  }
}
