import 'package:flutter/material.dart';
import 'package:flutter_node/views/task_screen.dart';
import 'user_list_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  final Map user; // nhận từ Login
  final String token;

  const HomeScreen({super.key, required this.user, required this.token});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late String _name;
  late String _email;
  late String _role;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _name = widget.user["name"] ?? "";
    _email = widget.user["email"] ?? "";
    _role = widget.user["role"] ?? "";
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  // ...existing code...
  @override
  Widget build(BuildContext context) {
    final user = widget.user;

    void _showProfileDialog() {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: Colors.blueAccent,
                child: Text(
                  _name.isNotEmpty ? _name[0].toUpperCase() : '',
                  style: const TextStyle(fontSize: 36, color: Colors.white),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () {},
                    icon: Icon(Icons.edit, size: 20, color: Colors.blue),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.email, color: Colors.blue),
                title: Text(_email, style: const TextStyle(fontSize: 16)),
              ),
              ListTile(
                leading: const Icon(Icons.security, color: Colors.blue),
                title: Text(_role, style: const TextStyle(fontSize: 16)),
              ),
              InkWell(
                onTap: _logout,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: EdgeInsets.only(left: 16, top: 8, bottom: 8, right: 16),
                  child: Row(
                    children: [
                      Icon(Icons.logout, color: Colors.red[400]),
                      const SizedBox(width: 12),
                      Text("Logout", style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Home"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.group), text: "Users"),
            Tab(icon: Icon(Icons.tab), text: "Tasks"),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _showProfileDialog,
            icon: CircleAvatar(
              radius: 20,
              backgroundColor: Colors.blueAccent,
              child: Text(
                _name.isNotEmpty ? _name[0].toUpperCase() : '',
                style: const TextStyle(fontSize: 20, color: Colors.white),
              ),
            ),
            tooltip: "Thông tin cá nhân",
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [const UserListScreen(), TaskScreen()],
      ),
    );
  }
}
