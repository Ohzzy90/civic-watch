// main.dart
import 'package:citizen_reporter/firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:citizen_reporter/services/auth_service.dart';
import 'package:citizen_reporter/views/pages/login_page.dart';
import 'package:citizen_reporter/views/pages/home_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: Brightness.dark),
      // This StreamBuilder is the secret sauce for a smooth portfolio app
      home: StreamBuilder<User?>(
        stream: AuthService().userStream, 
        builder: (context, snapshot) {
          // While Firebase is checking the session, show a loader
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          // If we have a user, go straight to Home
          if (snapshot.hasData) {
            return const HomePage();
          }
          // Otherwise, show Login
          return const LoginPage();
        },
      ),
    );
  }
}