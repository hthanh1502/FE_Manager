import 'package:flutter/material.dart';
import 'package:flutter_node/views/home_screen.dart';
import 'views/user_list_screen.dart';
import 'views/login_screen.dart';
import 'package:window_manager/window_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();

  WindowOptions windowOptions =
      const WindowOptions(minimumSize: Size(640, 320));

  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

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
      routes: {"/login": (context) => const LoginScreen()},
      onGenerateRoute: (settings) {
        if (settings.name == "/home") {
          final user = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            builder: (_) => HomeScreen(user: user, token: user["token"]),
          );
        }
        return null;
      },
    );
  }
}
