import 'package:flutter/material.dart';
import 'views/user_list_screen.dart';
import 'views/login_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Mongo Demo',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: "/login", 
      routes: {
        "/login": (context) => const LoginScreen(),
        "/users": (context) => const UserListScreen(),
      },
    );
  }
}
