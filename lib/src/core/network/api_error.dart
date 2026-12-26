import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:e_commerce_elect/src/core/network/store_connection.dart';

class ShopError implements Exception {
  const ShopError(this.message);
  final String message;
}

class CheckSignIn extends ShopError {
  const CheckSignIn(super.message);
}

// Show only diagnostics from this allowlist. Never display raw response bodies.
String connectionIssue(DioException e) {
  if (localDemo) {
    return 'Local service unavailable [LOCAL]. Restart the local demo launcher.';
  }
  final body = e.response?.data;
  final reason = body is Map ? body['circuitError'] : null;
  if (reason == 'TLS' || e.type == DioExceptionType.badCertificate) {
    return 'Secure connection failed [TLS]. Check the device clock and network.';
  }
  if (reason == 'DNS') {
    return 'Store address not found [DNS]. Check your internet.';
  }
  if (reason == 'TIMEOUT' ||
      e.response?.statusCode == 504 ||
      [
        DioExceptionType.connectionTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.sendTimeout,
      ].contains(e.type)) {
    return 'The store took too long to respond [TIMEOUT].';
  }
  if (reason == 'UPSTREAM') {
    return 'The preview could not reach the store [UPSTREAM]. Check your network.';
  }
  if (reason == 'FORMAT') return 'Unexpected reply from the store [FORMAT].';
  if (e.response?.statusCode != null) {
    return 'The store is unavailable [HTTP ${e.response!.statusCode}]. Try again later.';
  }
  if (e.type == DioExceptionType.unknown) {
    return 'Could not read the store reply [RESPONSE].';
  }
  if (previewMode) {
    return 'No reply from the preview [LOCAL]. Keep start.py running and reopen its link.';
  }
  return kIsWeb
      ? 'Browser received no reply [WEB]. Try the packaged preview using Start-Web.bat.'
      : 'Could not reach the store [NETWORK]. Check your internet connection.';
}

String explain(Object error) {
  if (error is ShopError) return error.message;
  if (error is DioException) {
    final status = error.response?.statusCode;
    if (status == 401 || status == 403) {
      return 'Sign in again to access your account.';
    }
    if (status == 429) return 'Too many requests. Try again in a minute.';
    if (status == null || status >= 500) return connectionIssue(error);
  }
  if (error is StateError) {
    return 'Could not save on this device. Check available storage.';
  }
  return 'Could not complete this request. Please try again.';
}
