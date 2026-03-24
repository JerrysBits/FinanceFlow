// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:moneytracker/view/login/welcome_view.dart';
import 'package:moneytracker/view/main_tab/main_tab_view.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkUserStatus();
  }

  // // Function to check if user is logged in
  // void _checkUserStatus() async {
  //   // Simulate a delay for splash screen
  //   await Future.delayed(const Duration(seconds: 3));

  //   // Get current Firebase user
  //   User? user = FirebaseAuth.instance.currentUser;

  //   // Navigate to MainTabView if user is logged in, otherwise WelcomeView
  //   if (user != null) {
  //     Navigator.of(context).pushReplacement(
  //       MaterialPageRoute(builder: (context) => const MainTabView()),
  //     );
  //   } else {
  //     Navigator.of(context).pushReplacement(
  //       MaterialPageRoute(builder: (context) => const WelcomeView()),
  //     );
  //   }
  // }
void _checkUserStatus() async {
  await Future.delayed(const Duration(seconds: 3));

  // Listen to auth state instead of using currentUser directly
  FirebaseAuth.instance.authStateChanges().listen((user) {
    if (user == null) {
      // No user logged in → go to WelcomeView
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const WelcomeView()),
      );
    } else {
      // User is logged in → go to MainTabView
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainTabView()),
      );
    }
  });
}
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Image.asset('assets/logo.png', width: 150, height: 150),
                SizedBox(height: 20),
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.orange), // Set the color to orange
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
