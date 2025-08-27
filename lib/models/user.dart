import 'package:flutter_node/utils/fields.dart';

class User {
  final String id;
  final String name;
  final String email;
  final int age;

  User({required this.id, required this.name, required this.email, required this.age});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json[F_ID] ?? "",
      name: json[F_NAME] ?? "",
      email: json[F_EMAIL] ?? "",
      age: json[F_AGE] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {F_ID: id, F_NAME: name, F_EMAIL: email, F_AGE: age};
  }
}

class UserResult {
  List<User> users;

  UserResult({required this.users});

  factory UserResult.fromJson(dynamic json) {
    if (json is List) {
      return UserResult(users: json.map((e) => User.fromJson(e)).toList());
    } else if (json is Map && json[F_USERS] != null) {
      return UserResult(users: (json[F_USERS] as List).map((e) => User.fromJson(e)).toList());
    } else {
      return UserResult(users: []);
    }
  }
}
