import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_node/utils/fields.dart';
import 'package:flutter_node/utils/stringUtils.dart';
import '../services/user_service.dart';
import '../models/user.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  Future<List<User>>? _futureUsers;
  UserService _userService = UserService();
  List<User> _users = [];
  List<Role> _role = [];
  Timer? _timer;
  String _searchText = '';
  bool _isAscending = true;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRoles();

    // Refresh mỗi 1 giây
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _refreshUsers();
    });
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    });
  }

  Future<void> _refreshUsers() async {
    try {
      final users = await _userService.listUser(); // trả về List<User>
      setState(() {
        _users = users;
      });
    } catch (e) {
      print("Error: $e");
    }
  }

  Future<void> _loadRoles() async {
    try {
      final roles = await _userService.listRoles(); // trả về List<Role>
      setState(() {
        _role = roles;
      });
    } catch (e) {
      print("Error loading roles: $e");
    }
  }

  @override
  void dispose() {
    _timer?.cancel(); // Hủy timer khi rời màn hình
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredUsers = _users
        .where(
          (user) =>
              user.name.toLowerCase().contains(_searchText.toLowerCase()) ||
              user.email.toLowerCase().contains(_searchText.toLowerCase()),
        )
        .toList();

    filteredUsers.sort(
      (a, b) => _isAscending
          ? a.name.toLowerCase().compareTo(b.name.toLowerCase())
          : b.name.toLowerCase().compareTo(a.name.toLowerCase()),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text("User List"),
        actions: [
          IconButton(
            icon: Icon(_isAscending
                ? Icons.sort_by_alpha
                : Icons.sort_by_alpha_outlined),
            tooltip: "Sort by name",
            onPressed: () {
              setState(() {
                _isAscending = !_isAscending;
              });
            },
          ),
          IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: "Refresh",
              onPressed: _refreshUsers),
          IconButton(
              icon: const Icon(Icons.add),
              tooltip: "Add User",
              onPressed: _showUserDialog),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Search by name or email',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() {
                  _searchText = value;
                });
              },
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredUsers.isEmpty
                    ? const Center(
                        child: Text(
                          "No users found.",
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(8),
                        itemCount: filteredUsers.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final user = filteredUsers[index];
                          return Card(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            elevation: 3,
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.blue.shade200,
                                child: Text(
                                  user.name.isNotEmpty
                                      ? user.name[0].toUpperCase()
                                      : "?",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              title: Text(
                                user.name,
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              subtitle: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(user.email),
                                        Text("Age: ${user.age}")
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Center(
                                      child: Text(
                                        user.role.name.isNotEmpty
                                            ? '${user.role.name[0].toUpperCase()}${user.role.name.substring(1)}'
                                            : '',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: user.role.name == "admin"
                                              ? Colors.red
                                              : (user.role.name == "user"
                                                  ? Colors.grey
                                                  : Colors.green),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit,
                                        color: Colors.blueAccent),
                                    onPressed: () => _showUserDialog(
                                        user: user, index: index),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.redAccent),
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (context) {
                                          return AlertDialog(
                                            title: const Text("Confirm Delete"),
                                            content: Text(
                                              "Are you sure you want to delete ${user.name}?",
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.of(context).pop(),
                                                child: const Text("Cancel"),
                                              ),
                                              ElevatedButton(
                                                onPressed: () async {
                                                  Navigator.of(context).pop();
                                                  final result =
                                                      await _userService
                                                          .deleteUser(user.id);
                                                  if (result.errorCode ==
                                                          F_SUCCESS ||
                                                      result.errorCode ==
                                                          "SUCCESS") {
                                                    log("User ${user.name} deleted");
                                                    setState(() {
                                                      _users.removeAt(index);
                                                    });
                                                  } else {
                                                    log(
                                                      "Failed to delete user: ${result.errorMessage}",
                                                    );
                                                    ScaffoldMessenger.of(
                                                            context)
                                                        .showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          "Failed to delete user: ${result.errorMessage}",
                                                        ),
                                                      ),
                                                    );
                                                  }
                                                },
                                                child: const Text("Delete"),
                                              ),
                                            ],
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

//MARK: - Dialog
  Future<void> _showUserDialog({User? user, int? index}) async {
    String name = user?.name ?? '';
    String email = user?.email ?? '';
    String age = user?.age?.toString() ?? '';

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(user == null ? 'Add New User' : 'Update User'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(labelText: 'Name'),
                controller: TextEditingController(text: name),
                onChanged: (value) => name = value,
              ),
              TextField(
                decoration: const InputDecoration(labelText: 'Email'),
                controller: TextEditingController(text: email),
                onChanged: (value) => email = value,
              ),
              TextField(
                decoration: const InputDecoration(labelText: 'Age'),
                keyboardType: TextInputType.number,
                controller: TextEditingController(text: age),
                onChanged: (value) {
                  if (value.isNotEmpty && int.tryParse(value) != null) {
                    int val = int.parse(value);
                    if (val > 100) {
                      age = "100";
                    } else {
                      age = value;
                    }
                  } else {
                    age = value;
                  }
                },
              ),
              Text("Roles: ${user?.role.name ?? "None"}"),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (name.isEmpty || email.isEmpty || age.isEmpty) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(
                      const SnackBar(content: Text("Please fill all fields")));
                  return;
                }

                if (user == null) {
                  // Add user
                  final newUser =
                      await UserService().addUser(name, email, int.parse(age));
                  if (newUser != null) {
                    log("User ${newUser.name} added!");
                    setState(() {
                      _users.add(newUser);
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                              Text("User ${newUser.name} added successfully")),
                    );
                  } else {
                    log("Failed to add user");
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(
                        const SnackBar(content: Text("Failed to add user")));
                  }
                } else {
                  // Update user
                  final updatedUser = await UserService().updateUser(
                    user.id,
                    name,
                    email,
                    int.parse(age),
                  );
                  if (updatedUser != null) {
                    log("User ${updatedUser.name} updated!");
                    setState(() {
                      _users[index!] = updatedUser;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text(
                              "User ${updatedUser.name} updated successfully")),
                    );
                  } else {
                    log("Failed to update user");
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(
                        const SnackBar(content: Text("Failed to update user")));
                  }
                }

                Navigator.of(context).pop();
              },
              child: Text(user == null ? 'Add' : 'Update'),
            ),
          ],
        );
      },
    );
  }
}
