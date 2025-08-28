import 'package:flutter/foundation.dart';
import 'package:flutter_node/global.dart';
import 'package:flutter_node/services/HttpService.dart';
import 'package:flutter_node/services/responseModels.dart';
import 'package:flutter_node/utils/fields.dart';
import '../models/user.dart';

class UserService {
  /// GET: Lấy danh sách user
  Future<List<User>> listUser() async {
    String url = "$baseUrl/api/users";

    try {
      final response = await httpService.get(url);

      if (response is Map && response[F_STATUS] == F_SUCCESS) {
        final data = response["data"] as List;
        return data.map((e) => User.fromJson(e)).toList();
      } else {
        throw Exception("Invalid response format: $response");
      }
    } catch (e) {
      if (kDebugMode) print("List User Error: $e");
      rethrow;
    }
  }

  /// GET: Lấy user theo ID
  Future<User?> getUserById(String id) async {
    String url = "$baseUrl/api/users/$id";

    try {
      final response = await httpService.get(url);

      if (response is Map && response[F_STATUS] == F_SUCCESS) {
        final data = response["data"];
        return User.fromJson(data);
      } else {
        throw Exception("Invalid response format: $response");
      }
    } catch (e) {
      if (kDebugMode) print("Get User By Id Error: $e");
      return null;
    }
  }

  /// POST: Thêm user mới
  Future<User?> addUser(String name, String email, int age) async {
    String url = "$baseUrl/api/users";

    try {
      final response = await httpService.post(
        url,
        body: {F_NAME: name, F_EMAIL: email, F_AGE: age.toString()},
      );

      debugPrint("====== RAW RESPONSE ======");
      debugPrint(response.toString());

      if (response is Map) {
        debugPrint("Status: ${response[F_STATUS]}");
        debugPrint("Data: ${response["data"]}");
      }

      if (response is Map &&
          response[F_STATUS] == F_SUCCESS &&
          response["data"] != null) {
        return User.fromJson(response["data"]);
      } else {
        debugPrint("addUser - Unexpected format: $response");
        return null;
      }
    } catch (e) {
      if (kDebugMode) print("Add User Error: $e");
      return null;
    }
  }

  /// PUT: Cập nhật user
  Future<User?> updateUser(
      String id, String name, String email, int age) async {
    String url = "$baseUrl/api/users/$id";

    try {
      final response = await httpService.put(
        url,
        body: {F_NAME: name, F_EMAIL: email, F_AGE: age.toString()},
      );
      debugPrint("UpdateUser raw response: $response");

      if (response is Map &&
          response[F_STATUS] == F_SUCCESS &&
          response["data"] != null) {
        return User.fromJson(response["data"]);
      } else {
        debugPrint("updateUser - Unexpected format: $response");
        return null;
      }
    } catch (e) {
      if (kDebugMode) print("Update User Error: $e");
      return null;
    }
  }

  /// DELETE: Xóa user
  Future<ActionResult> deleteUser(String id) async {
    String url = "$baseUrl/api/users/$id";

    try {
      final response = await httpService.delete(url);

      if (response is Map && response[F_STATUS] == F_SUCCESS) {
        return ActionResult("SUCCESS", response["message"] ?? "Deleted");
      } else {
        return ActionResult("ERROR", response.toString());
      }
    } catch (e) {
      if (kDebugMode) print("Delete User Error: $e");
      return ActionResult("ERROR", e.toString());
    }
  }

  // list roles
  Future<List<Role>> listRoles() async {
    String url = "$baseUrl/api/roles";

    try {
      final response = await httpService.get(url);

      if (response is Map && response[F_STATUS] == F_SUCCESS) {
        final data = response["data"] as List;
        return data.map((e) => Role.fromJson(e)).toList();
      } else {
        throw Exception("Invalid response format: $response");
      }
    } catch (e) {
      if (kDebugMode) print("List Roles Error: $e");
      rethrow;
    }
  }
}
