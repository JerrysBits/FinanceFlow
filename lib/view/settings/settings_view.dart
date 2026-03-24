// import 'package:firebase_database/firebase_database.dart';
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart'; // Add this for Firebase authentication
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:moneytracker/common_widget/editing_username.dart';
// import 'package:moneytracker/common_widget/icon_item_button.dart';
// import 'package:moneytracker/view/lets_get_Started/splash_page.dart';
// import 'package:url_launcher/url_launcher.dart';
// import '../../common/color_extension.dart';
// import '../../common_widget/icon_item_row.dart';
// import 'package:moneytracker/view/sqflite/db_helper.dart'; // Import the DatabaseHelper

// class SettingsView extends StatefulWidget {
//   const SettingsView({super.key});

//   @override
//   State<SettingsView> createState() => _SettingsViewState();
// }

// class _SettingsViewState extends State<SettingsView> {
//   bool isActive = false;
//   final DatabaseHelper _databaseHelper = DatabaseHelper();
//   String username = "";
//   String email = "";
//   int unsyncCount = 0;

//   @override
//   void initState() {
//     super.initState();
//     _loadUserData();
//     someFunction();
//   }

//   Future<void> getUser() async {
//     showToast("Cloud Feature Coming Soon.");
//     // final user = FirebaseAuth.instance.currentUser;
//     // if (user != null && isActive) {
//     //   await syncToFirebase(user.uid);
//     // } else if (!isActive) {
//     //   showToast("Firebase Sync Session Over");
//     // } else {
//     //   showToast("Error occurred. Restart app from memory.");
//     // }
//   }

//   Future<void> _loadUserData() async {
//     final userData = await _databaseHelper.getUser();
//     if (userData != null) {
//       setState(() {
//         username = userData['username'];
//         email = userData['email'];
//       });
//     }
//   }

//   // Future<void> _logout() async {
//   //   try {
//   //     // Truncate the users table before logging out
//   //     await _databaseHelper.truncateUsers();
//   //     await _databaseHelper.truncateTransactions();
//   //     await _databaseHelper.truncateBudgets();

//   //     // Sign out from Firebase
//   //     await FirebaseAuth.instance.signOut();

//   //     // Navigate to the SplashScreen
//   //     Navigator.pushReplacement(
//   //         context, MaterialPageRoute(builder: (context) => SplashScreen()));
//   //   } catch (e) {
//   //     print("Error logging out: $e");
//   //   }
//   // }
//   Future<void> _logout() async {
//   try {
//     // Get current user before signing out
//     final user = FirebaseAuth.instance.currentUser;
//     String? currentUserId = user?.uid;
    
//     // Clear user authentication data
//     await _databaseHelper.truncateUsers();
    
    
    
//     // Sign out from Firebase
//     await FirebaseAuth.instance.signOut();

//     // Navigate to the SplashScreen
//     Navigator.pushReplacement(
//         context, MaterialPageRoute(builder: (context) => SplashScreen()));
//   } catch (e) {
//     print("Error logging out: $e");
//   }
// }

//   void someFunction() async {
//     final unsyncedCount = await DatabaseHelper().countUnsyncedTransactions();
//     unsyncCount = unsyncedCount;
//   }

//   Future<void> openWebView(String url) async {
//     if (!await launchUrl(Uri.parse(url), mode: LaunchMode.inAppWebView)) {
//       throw Exception("Couldn't launch Url");
//     }
//   }

//   Future<void> openBrowserView(String url) async {
//     if (!await launchUrl(Uri.parse(url), mode: LaunchMode.inAppBrowserView)) {
//       throw Exception("Couldn't launch Url");
//     }
//   }

//   Future<void> syncToFirebase(String uid) async {
//     if (!isActive) {
//       showToast("Firebase Sync is not active.");
//       return;
//     }

//     // Get unsynced transactions
//     final unsyncedTransactions =
//         await _databaseHelper.getUnsyncedTransactions();

//     if (unsyncedTransactions.isEmpty) {
//       showToast("No unsynced transactions found.");
//       return;
//     }

//     final database = FirebaseDatabase.instance.ref();

//     try {
//       // Upload each transaction to Firebase under the user ID
//       for (var transaction in unsyncedTransactions) {
//         await database
//             .child('users')
//             .child(uid) // Use the UID here
//             .child('transactions')
//             .push()
//             .set(transaction.toMap());

//         // Optionally update the local database to mark it as synced
//         await _databaseHelper.updateTransactionSyncStatus(transaction.id, true);
//       }

//       // After successful upload, set isActive to false
//       setState(() {
//         isActive = false;
//       });

//       showToast("Sync successful!");
//     } catch (e) {
//       showToast("Sync failed: $e");
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: SingleChildScrollView(
//         child: SafeArea(
//           child: Padding(
//             padding: const EdgeInsets.only(bottom: 70.0),
//             child: Column(
//               children: [
//                 Stack(
//                   alignment: Alignment.center,
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Padding(
//                           padding:
//                               const EdgeInsets.only(top: 35.0, bottom: 15.0),
//                           child: Text(
//                             "Settings",
//                             style: TextStyle(
//                               color: TColor.gray30,
//                               fontSize: 16,
//                               fontFamily: 'assets/font/Inter-Medium.ttf',
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 20),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     // Image.asset(
//                     //   "assets/img/u1.png",
//                     //   width: 70,
//                     //   height: 70,
//                     // ),
//                     Icon(Icons.person, color: Colors.white,size:50,)
//                   ],
//                 ),
//                 const SizedBox(height: 8),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Text(
//                       username.isNotEmpty ? username : "Loading...",
//                       style: TextStyle(
//                         color: TColor.white,
//                         fontSize: 20,
//                         fontWeight: FontWeight.w700,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 4),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Text(
//                       email.isNotEmpty ? email : "Loading...",
//                       style: TextStyle(
//                         color: TColor.gray30,
//                         fontSize: 12,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 15),
//                 InkWell(
//                   borderRadius: BorderRadius.circular(15),
//                   onTap: () async {
//                     bool? isUpdated = await showDialog<bool>(
//                       context: context,
//                       builder: (context) {
//                         return EditUsernameDialog(
//                           currentUsername: username,
//                           currentEmail: email,
//                         );
//                       },
//                     );

//                     if (isUpdated == true) {
//                       setState(() {
//                         _loadUserData();
//                       });
//                     }
//                   },
//                   child: Container(
//                     padding: const EdgeInsets.all(6),
//                     decoration: BoxDecoration(
//                       border: Border.all(
//                         color: TColor.border.withOpacity(0.15),
//                       ),
//                       color: TColor.gray60.withOpacity(0.2),
//                       borderRadius: BorderRadius.circular(15),
//                     ),
//                     child: Text(
//                       "Edit profile",
//                       style: TextStyle(
//                         color: TColor.white,
//                         fontSize: 12,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                 ),
//                 Padding(
//                   padding:
//                       const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
                     
//                       Padding(
//                         padding: const EdgeInsets.only(top: 15, bottom: 8),
//                         child: Text(
//                           "Cloud Storage",
//                           style: TextStyle(
//                             color: TColor.white,
//                             fontSize: 14,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                       Container(
//                         padding: const EdgeInsets.symmetric(vertical: 8),
//                         decoration: BoxDecoration(
//                           border: Border.all(
//                             color: TColor.border.withOpacity(0.1),
//                           ),
//                           color: TColor.gray60.withOpacity(0.2),
//                           borderRadius: BorderRadius.circular(16),
//                         ),
//                         child: Column(
//                           children: [
//                             IconItemRow(
//                               title: "unSync Data",
//                               icon: "assets/img/folder.png",
//                               value: unsyncCount.toString(),
//                             ),
//                             IconItemSButton(
//                               title: "unSync Data",
//                               icon: "assets/img/folder.png",
//                               value: "Sync",
//                               didChange: (newVal) async {
//                                 setState(() {
//                                   someFunction();
//                                   isActive = true;
//                                 });

//                                 await getUser();
//                               },
//                             ),
//                           ],
//                         ),
//                       ),
//                       Padding(
//                         padding: const EdgeInsets.only(top: 20, bottom: 8),
//                         child: Text(
//                           "About",
//                           style: TextStyle(
//                             color: TColor.white,
//                             fontSize: 14,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                       Container(
//                         padding: const EdgeInsets.symmetric(vertical: 8),
//                         decoration: BoxDecoration(
//                           border: Border.all(
//                             color: TColor.border.withOpacity(0.1),
//                           ),
//                           color: TColor.gray60.withOpacity(0.2),
//                           borderRadius: BorderRadius.circular(16),
//                         ),
//                         child: const Column(
//                           children: [
//                             IconItemRow(
//                               title: "App version",
//                               icon: "assets/img/app-development.png",
//                               value: "1.0.0",
//                             ),
//                             IconItemRow(
//                               title: "Theme",
//                               icon: "assets/img/light_theme.png",
//                               value: "Dark",
//                             ),
//                             IconItemRow(
//                               title: "Font",
//                               icon: "assets/img/font.png",
//                               value: "Inter",
//                             ),
//                             IconItemRow(
//                               title: "App icon",
//                               icon: "assets/img/app_icon.png",
//                               value: "Default",
//                             ),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(height: 20),
//                       Center(
//                         child: ElevatedButton(
//                           onPressed: _logout,
//                           style: ElevatedButton.styleFrom(
//                             padding: const EdgeInsets.symmetric(
//                                 horizontal: 20, vertical: 12),
//                             backgroundColor: Colors.red,
//                           ),
//                           child: const Text(
//                             "Logout",
//                             style: TextStyle(color: Colors.white, fontSize: 16),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   void showToast(String message) {
//     Fluttertoast.showToast(
//       msg: message,
//       toastLength: Toast.LENGTH_SHORT,
//       gravity: ToastGravity.BOTTOM,
//     );
//   }
// }

// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:moneytracker/common_widget/editing_username.dart';
// import 'package:moneytracker/common_widget/icon_item_button.dart';
// import 'package:moneytracker/view/lets_get_Started/splash_page.dart';
// import 'package:moneytracker/view/login/welcome_view.dart';
// import '../../common/color_extension.dart';
// import 'package:moneytracker/view/sqflite/db_helper.dart';
// import '../../common_widget/icon_item_row.dart'; // For IconItemRow
// import '../../common_widget/icon_item_button.dart'; // For IconItemSButton

// class SettingsView extends StatefulWidget {
//   const SettingsView({super.key});

//   @override
//   State<SettingsView> createState() => _SettingsViewState();
// }

// class _SettingsViewState extends State<SettingsView> {
//   final DatabaseHelper _databaseHelper = DatabaseHelper();
//   String username = "";
//   String email = "";
//   int unsyncCount = 0;

//   @override
//   void initState() {
//     super.initState();
//     _loadUserData();
//     _loadUnsyncedCount();
//   }

//   Future<void> _loadUserData() async {
//   final user = FirebaseAuth.instance.currentUser;
//   if (user == null) return; // No logged-in user

//   final userData = await _databaseHelper.getUser(user.uid);
//   if (userData != null) {
//     setState(() {
//       username = userData['username'] ?? "";
//       email = userData['email'] ?? "";
//     });
//   }
// }

//   Future<void> _loadUnsyncedCount() async {
//     final count = await _databaseHelper.countUnsyncedTransactions();
//     setState(() {
//       unsyncCount = count;
//     });
//   }

//  Future<void> _logout() async {
//   try {
//     // Sign out from Firebase
//     await FirebaseAuth.instance.signOut();

//     // Optional: clear temporary session data
//     // await _databaseHelper.clearSessionData();

//     if (!mounted) return;
//     Navigator.pushReplacement(
//       context,
//       MaterialPageRoute(builder: (_) => const SplashScreen()),
//     );

//     showToast("Logged out successfully!");
//   } catch (e) {
//     showToast("Error logging out: $e");
//   }
// }

//   Future<void> _editUsername() async {
//     bool? isUpdated = await showDialog<bool>(
//       context: context,
//       builder: (context) {
//         return EditUsernameDialog(
//           currentUsername: username,
//           currentEmail: email,
//         );
//       },
//     );

//     if (isUpdated == true) {
//       await _loadUserData();
//       showToast("Username updated!");
//     }
//   }

//   void showToast(String message) {
//     Fluttertoast.showToast(
//       msg: message,
//       toastLength: Toast.LENGTH_SHORT,
//       gravity: ToastGravity.BOTTOM,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: Padding(
//             padding: const EdgeInsets.only(bottom: 70.0),
//             child: Column(
//               children: [
//                 const SizedBox(height: 35),
//                 Text(
//                   "Settings",
//                   style: TextStyle(
//                     color: TColor.gray30,
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 Icon(Icons.person, color: Colors.white, size: 50),
//                 const SizedBox(height: 8),
//                 Text(
//                   username.isNotEmpty ? username : "Loading...",
//                   style: TextStyle(
//                     color: TColor.white,
//                     fontSize: 20,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   email.isNotEmpty ? email : "Loading...",
//                   style: TextStyle(
//                     color: TColor.gray30,
//                     fontSize: 12,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//                 const SizedBox(height: 15),
//                 InkWell(
//                   borderRadius: BorderRadius.circular(15),
//                   onTap: _editUsername,
//                   child: Container(
//                     padding: const EdgeInsets.all(6),
//                     decoration: BoxDecoration(
//                       border: Border.all(color: TColor.border.withOpacity(0.15)),
//                       color: TColor.gray60.withOpacity(0.2),
//                       borderRadius: BorderRadius.circular(15),
//                     ),
//                     child: Text(
//                       "Edit profile",
//                       style: TextStyle(
//                         color: TColor.white,
//                         fontSize: 12,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 20),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         "Data Storage",
//                         style: TextStyle(
//                           color: TColor.white,
//                           fontSize: 14,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       Container(
//                         padding: const EdgeInsets.symmetric(vertical: 8),
//                         decoration: BoxDecoration(
//                           border: Border.all(color: TColor.border.withOpacity(0.1)),
//                           color: TColor.gray60.withOpacity(0.2),
//                           borderRadius: BorderRadius.circular(16),
//                         ),
//                         child: Column(
//                           children: [
//                             IconItemRow(
//                               title: "Unsynced Transactions",
//                               icon: "assets/img/folder.png",
//                               value: unsyncCount.toString(),
//                             ),
//                             IconItemSButton(
//                               title: "Sync Data",
//                               icon: "assets/img/folder.png",
//                               value: "Sync",
//                               didChange: (newVal) async {
//                                 await _loadUnsyncedCount();
//                                 showToast("Sync feature coming soon.");
//                               },
//                             ),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(height: 20),
//                       Text(
//                         "About",
//                         style: TextStyle(
//                           color: TColor.white,
//                           fontSize: 14,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       Container(
//                         padding: const EdgeInsets.symmetric(vertical: 8),
//                         decoration: BoxDecoration(
//                           border: Border.all(color: TColor.border.withOpacity(0.1)),
//                           color: TColor.gray60.withOpacity(0.2),
//                           borderRadius: BorderRadius.circular(16),
//                         ),
//                         child:  Column(
//                           children: [
//                             IconItemRow(
//                               title: "App version",
//                               icon: "assets/img/app-development.png",
//                               value: "1.0.0",
//                             ),
//                             IconItemRow(
//                               title: "Theme",
//                               icon: "assets/img/light_theme.png",
//                               value: "Dark",
//                             ),
//                             IconItemRow(
//                               title: "Font",
//                               icon: "assets/img/font.png",
//                               value: "Inter",
//                             ),
//                             IconItemRow(
//                               title: "App icon",
//                               icon: "assets/img/app_icon.png",
//                               value: "Default",
//                             ),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(height: 20),
//                       Center(
//                         child: ElevatedButton(
//                           onPressed: _logout,
//                           style: ElevatedButton.styleFrom(
//                             padding: const EdgeInsets.symmetric(
//                                 horizontal: 20, vertical: 12),
//                             backgroundColor: Colors.red,
//                           ),
//                           child: const Text(
//                             "Logout",
//                             style: TextStyle(color: Colors.white, fontSize: 16),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:moneytracker/common_widget/editing_username.dart';
import 'package:moneytracker/view/lets_get_Started/splash_page.dart';
import 'package:moneytracker/view/sqflite/db_helper.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {

  final DatabaseHelper _databaseHelper = DatabaseHelper();

  String username = "";
  String email = "";

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final userData = await _databaseHelper.getUser(user.uid);

    if (userData != null) {
      setState(() {
        username = userData['username'] ?? "";
        email = userData['email'] ?? "";
      });
    }
  }

  Future<void> _logout() async {
    try {
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SplashScreen()),
      );

      showToast("Logged out successfully!");
    } catch (e) {
      showToast("Error logging out");
    }
  }

  Future<void> _editUsername() async {
    bool? isUpdated = await showDialog<bool>(
      context: context,
      builder: (context) {
        return EditUsernameDialog(
          currentUsername: username,
          currentEmail: email,
        );
      },
    );

    if (isUpdated == true) {
      await _loadUserData();
      showToast("Profile updated!");
    }
  }

  void showToast(String message) {
    Fluttertoast.showToast(msg: message);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFF1B5E20), // GREEN BACKGROUND

      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [

              const SizedBox(height: 30),

              /// TITLE
              const Text(
                "Settings",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 25),

              /// PROFILE CARD
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                    )
                  ],
                ),

                child: Column(
                  children: [

                    /// AVATAR
                    const CircleAvatar(
                      radius: 35,
                      backgroundColor: Color(0xFF1B5E20),
                      child: Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 35,
                      ),
                    ),

                    const SizedBox(height: 10),

                    /// USERNAME
                    Text(
                      username.isNotEmpty ? username : "Loading...",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    /// EMAIL
                    Text(
                      email.isNotEmpty ? email : "Loading...",
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 15),

                    /// EDIT BUTTON
                    ElevatedButton(
                      onPressed: _editUsername,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1B5E20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "Edit Profile",
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  ],
                ),
              ),

              const SizedBox(height: 30),

              /// ABOUT SECTION
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Column(
                  children: [

                    _settingsRow(Icons.info_outline, "App Version", "1.0.0"),
                    const Divider(),

                    _settingsRow(Icons.palette, "Theme", "Green"),
                    const Divider(),

                    _settingsRow(Icons.font_download, "Font", "Default"),
                    const Divider(),

                    _settingsRow(Icons.apps, "App Icon", "Default"),

                  ],
                ),
              ),

              const SizedBox(height: 40),

              /// LOGOUT BUTTON
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),

                child: SizedBox(
                  width: double.infinity,

                  child: ElevatedButton(
                    onPressed: _logout,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),

                    child: const Text(
                      "Logout",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),

            ],
          ),
        ),
      ),
    );
  }

  /// SETTINGS ROW WIDGET
  Widget _settingsRow(IconData icon, String title, String value) {

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),

      child: Row(
        children: [

          Icon(icon, color: const Color(0xFF1B5E20)),

          const SizedBox(width: 15),

          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
            ),
          ),

          const Spacer(),

          Text(
            value,
            style: const TextStyle(
              color: Colors.grey,
            ),
          )
        ],
      ),
    );
  }
}