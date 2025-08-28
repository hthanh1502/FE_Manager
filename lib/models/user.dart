import 'package:flutter_node/utils/fields.dart';

class User {
  final String id;
  final String name;
  final String email;
  final int age;
  final Role role;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.age,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json[F_ID] ?? "",
      name: json[F_NAME] ?? "",
      email: json[F_EMAIL] ?? "",
      age: json[F_AGE] ?? 0,
      role: json[F_ROLE] != null
          ? Role.fromJson(json[F_ROLE])
          : Role(id: '', name: ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      F_ID: id,
      F_NAME: name,
      F_EMAIL: email,
      F_AGE: age,
      F_ROLE: role.toJson(),
    };
  }
}

class UserLogin {
  final String token;
  final User user;

  UserLogin({required this.token, required this.user});

  factory UserLogin.fromJson(Map<String, dynamic> json) {
    return UserLogin(
      token: json[F_TOKEN] ?? "",
      user: User.fromJson(json[F_USERS] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {F_TOKEN: token, F_USERS: user.toJson()};
  }
}

class Role {
  final String id;
  final String name;

  Role({required this.id, required this.name});

  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(
      id: json[F_ID] ?? "",
      name: json[F_NAME] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {F_ID: id, F_NAME: name};
  }
}

class UserResult {
  List<User> users;

  UserResult({required this.users});

  factory UserResult.fromJson(dynamic json) {
    if (json is List) {
      return UserResult(users: json.map((e) => User.fromJson(e)).toList());
    } else if (json is Map && json[F_USERS] != null) {
      return UserResult(
          users: (json[F_USERS] as List).map((e) => User.fromJson(e)).toList());
    } else {
      return UserResult(users: []);
    }
  }
}
