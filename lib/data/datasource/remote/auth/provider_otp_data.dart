import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../linkapi.dart';

/// Remote datasource for service provider SMS OTP verification (backed by Twilio on the server).
class ProviderOtpData {
  static const Duration _requestTimeout = Duration(seconds: 20);

  /// Requests the backend to send an SMS OTP via Twilio to [phoneNumber].
  Future<Either<String, Map<String, dynamic>>> sendOtp({
    required String phoneNumber,
    String? userName,
  }) {
    return _postRequest(AppLink.sendProviderOtp, {
      'phoneNumber': phoneNumber,
      if (userName != null && userName.isNotEmpty) 'userName': userName,
    });
  }

  /// Verifies the [otp] code entered by the service provider against the backend.
  Future<Either<String, Map<String, dynamic>>> verifyOtp({
    required String phoneNumber,
    required String otp,
    String? userName,
  }) {
    return _postRequest(AppLink.verifyProviderOtp, {
      'phoneNumber': phoneNumber,
      'otp': otp,
      if (userName != null && userName.isNotEmpty) 'userName': userName,
    });
  }

  Future<Either<String, Map<String, dynamic>>> _postRequest(
    String url,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse(url),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(_requestTimeout);

      Map<String, dynamic> decoded = {};
      if (response.body.isNotEmpty) {
        try {
          final parsed = jsonDecode(response.body);
          if (parsed is Map<String, dynamic>) {
            decoded = parsed;
          }
        } catch (_) {
          // Ignore non-JSON bodies and fall back to generic error message below.
        }
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Right(decoded);
      }

      // Prefer a localized message for known server error codes.
      final errorCode = decoded['error']?.toString();
      if (errorCode != null) {
        final key = 'otp_err_$errorCode';
        final translated = key.tr;
        if (translated != key) return Left(translated);
      }

      final errorMessage = decoded['message']?.toString() ??
          decoded['error']?.toString() ??
          'Request failed (${response.statusCode})';
      return Left(errorMessage);
    } catch (_) {
      return const Left('Unable to connect to the server. Please check your internet connection.');
    }
  }
}
