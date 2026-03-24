
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';
import 'package:moneytracker/view/login/sign_up_view.dart';
import 'package:moneytracker/view/main_tab/main_tab_view.dart';
import 'package:moneytracker/view/sqflite/db_helper.dart';

class TColor {
  static Color get primaryGreen => const Color(0xff1A6A42);
  static Color get secondaryGreen => const Color(0xff2A7E55);
  static Color get textFielBG => const Color(0xff398D62);

  // Existing colors from your project
  static Color get gray => const Color(0xff212121); // Example
  static Color get white => Colors.white;
  static Color get gray50 => Colors.white70; // Example
}

class SignInView extends StatefulWidget {
  const SignInView({super.key});

  @override
  State<SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<SignInView> {
  TextEditingController txtEmail = TextEditingController();
  TextEditingController txtPassword = TextEditingController();
  bool isLoading = false;
  bool isObsecure = true;

  Future<void> signInUser() async {
  setState(() => isLoading = true);

  try {
    final credential =
        await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: txtEmail.text.trim(),
      password: txtPassword.text.trim(),
    );

    final user = credential.user!;
    final uid = user.uid;

    // Fetch local user
    final localUser = await DatabaseHelper().getUser(uid);

    // If user exists → update timestamp
    if (localUser != null) {
      await DatabaseHelper().insertOrUpdateUser({
        ...localUser,
        'dataChange': DateTime.now().toIso8601String(),
      });
    }

    Fluttertoast.showToast(
      msg: "Login successful",
      backgroundColor: Colors.green,
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainTabView()),
    );
  } catch (e) {
    Fluttertoast.showToast(
      msg: "Invalid email or password",
      backgroundColor: Colors.red,
    );
  } finally {
    setState(() => isLoading = false);
  }
}

  Future<String> getUsernameFromFirebase(String uid) async {
    final userDoc =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();

    if (userDoc.exists) {
      return userDoc.data()?['username'] ?? '';
    }
    return '';
  }

  // --- The build method is completely redesigned for the new UI ---
  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.sizeOf(context);
    return Scaffold(
      backgroundColor: TColor.primaryGreen,
      body: SingleChildScrollView(
        child: SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: media.height - kToolbarHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(), // Spacer for top
                  Column(
                    children: [
                       CircleAvatar(
                        radius: 35,
                        backgroundColor: TColor.secondaryGreen,
                        child: Icon(
                          Icons.person,
                          color: TColor.white.withOpacity(0.5),
                          size: 45,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "Welcome Back!",
                        style: TextStyle(
                            color: TColor.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Sign in to access your account",
                        style: TextStyle(
                          color: TColor.white.withOpacity(0.8),
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 30),
                      // --- Main Form Container ---
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: TColor.secondaryGreen,
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(color: TColor.white.withOpacity(0.1)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Email Address",
                              style: TextStyle(color: TColor.white, fontSize: 14),
                            ),
                            const SizedBox(height: 8),
                            _buildTextField(
                              controller: txtEmail,
                              hintText: "Enter your Email Address",
                              icon: Icons.email_outlined,
                            ),
                            const SizedBox(height: 20),
                            Text(
                              "Password",
                              style: TextStyle(color: TColor.white, fontSize: 14),
                            ),
                            const SizedBox(height: 8),
                            _buildTextField(
                              controller: txtPassword,
                              hintText: "Enter your password",
                              icon: Icons.lock_outline,
                              isPassword: true,
                            ),
                            const SizedBox(height: 30),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: isLoading ? null : signInUser,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: TColor.white,
                                  foregroundColor: TColor.primaryGreen,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                child: isLoading
                                    ? SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: CircularProgressIndicator(
                                          color: TColor.primaryGreen,
                                          strokeWidth: 3,
                                        ),
                                      )
                                    : const Text(
                                        "Sign In",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                 
                  // --- Secondary Action Container ---
                  Padding(
                    padding: const EdgeInsets.only(top: 20.0),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: TColor.secondaryGreen,
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(color: TColor.white.withOpacity(0.1)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Don't have an account?",
                            style: TextStyle(
                                color: TColor.white.withOpacity(0.8),
                                fontSize: 14),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => const SignUpView()),
                              );
                            },
                            child: Text(
                              "Sign Up",
                              style: TextStyle(
                                color: TColor.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Helper widget to build the text fields consistently
  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool isPassword = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: TColor.textFielBG,
        borderRadius: BorderRadius.circular(15),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword ? isObsecure : false,
        style: TextStyle(color: TColor.white),
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(vertical: 15.0),
          border: InputBorder.none,
          hintText: hintText,
          hintStyle: TextStyle(color: TColor.white.withOpacity(0.5)),
          prefixIcon: Icon(icon, color: TColor.white.withOpacity(0.7)),
          suffixIcon: isPassword
              ? IconButton(
                  onPressed: () {
                    setState(() {
                      isObsecure = !isObsecure;
                    });
                  },
                  icon: Icon(
                    isObsecure ? Icons.visibility_off : Icons.visibility,
                    color: TColor.white.withOpacity(0.7),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}