import 'package:flutter/foundation.dart';
import 'package:flutter_node/global.dart';
import 'package:flutter_node/services/HttpService.dart';

class AuthService {
  Future<Map<String, dynamic>?> login(String email, String password) async {
    String url = "$baseUrl/api/auth/login";

    try {
      final response = await httpService.post(url, body: {"email": email, "password": password});

      debugPrint("Login response: $response");

      if (response["status"] == "success") {
        // Trả về full thông tin: token + user
        return {"token": response["token"], "user": response["user"]};
      } else {
        return null;
      }
    } catch (e) {
      debugPrint("Login Error: $e");
      return null;
    }
  }
}

final authService = AuthService();
