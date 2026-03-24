// // ignore_for_file: use_build_context_synchronously

// import 'package:carousel_slider/carousel_slider.dart';
// import 'package:flutter/material.dart';
// import 'package:moneytracker/common/color_extension.dart';
// import 'package:moneytracker/common_widget/primary_button.dart';
// import 'package:moneytracker/common_widget/round_dropdown.dart';
// import 'package:moneytracker/common_widget/round_textfield.dart';
// import 'package:moneytracker/view/sqflite/db_helper.dart';
// import '../../common_widget/image_button.dart';

// class AddTransactionView extends StatefulWidget {
//   const AddTransactionView({super.key});

//   @override
//   State<AddTransactionView> createState() => _AddTransactionViewState();
// }

// class _AddTransactionViewState extends State<AddTransactionView> {
//   final TextEditingController txtDescription = TextEditingController();
//   late TextEditingController _amountController;
//   String? selectedTransactionType;
//   String? selectedCategory;
//   int _currentCarouselIndex = 0;
//   String? selectedCategoryImg;

//   final List<Map<String, String>> subCategories = [
//     {"name": "Salary", "icon": "assets/add_icons/salary.png"},
//     {"name": "Freelancing", "icon": "assets/add_icons/freelancer.png"},
//     {"name": "Investments", "icon": "assets/add_icons/investment.png"},
//     {"name": "Entertainment", "icon": "assets/add_icons/popcorn.png"},
//     {"name": "Housing", "icon": "assets/add_icons/mansion.png"},
//     {"name": "Transportation", "icon": "assets/add_icons/commuting.png"},
//     {"name": "Food", "icon": "assets/add_icons/hot-pot.png"},
//     {"name": "Healthcare", "icon": "assets/add_icons/drugs.png"},
//     {"name": "Clothing", "icon": "assets/add_icons/clothes-hanger.png"},
//     {"name": "Personal Care", "icon": "assets/add_icons/personal-hygiene.png"},
//     {"name": "Miscellaneous", "icon": "assets/add_icons/magic-box.png"},
//     {"name": "Others", "icon": "assets/add_icons/application.png"},
//   ];

//   double amountVal = 0.0;

//   @override
//   void initState() {
//     super.initState();

//     _amountController =
//         TextEditingController(text: amountVal.toStringAsFixed(0));
//     print("omega:" + DateTime.now().toIso8601String());
//   }

//   @override
//   void dispose() {
//     txtDescription.dispose();
//     _amountController.dispose();
//     super.dispose();
//   }

//   Future<void> _addTransaction(BuildContext context) async {
//     if (selectedCategory != null &&
//         selectedTransactionType != null &&
//         amountVal != 0 &&
//         txtDescription.text.isNotEmpty) {
//       try {
//         final transactionData = {
//           'description': txtDescription.text,
//           'transaction_type': selectedTransactionType,
//           'amount': amountVal,
//           'date': DateTime.now().toIso8601String(),
//           'category': selectedCategory,
//           'categoryImg': selectedCategoryImg,
//         };

//         final dbHelper = DatabaseHelper();
//         int id = await dbHelper.insertTransaction(transactionData);

//         if (id > 0) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text('Transaction added successfully!')),
//           );
//           Navigator.pop(context);
//         } else {
//           throw Exception("Transaction failed to insert");
//         }
//       } catch (e) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Failed to add transaction: $e")),
//         );
//       }
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please select and Insert all Fields.")),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     var media = MediaQuery.sizeOf(context);
//     return Scaffold(
//       backgroundColor: TColor.gray,
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             _buildHeader(media),
//             _buildCarousel(media),
//             _buildDescriptionField(),
//             _buildTransactionTypeDropdown(),
//             _buildAmountControls(),
//             _buildAddTransactionButton(),
//             const SizedBox(height: 20),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildHeader(Size media) {
//     return Container(
//       decoration: BoxDecoration(
//         color: TColor.gray70.withOpacity(0.5),
//         borderRadius: const BorderRadius.only(
//           bottomLeft: Radius.circular(25),
//           bottomRight: Radius.circular(25),
//         ),
//       ),
//       child: SafeArea(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.start,
//           children: [
//             Stack(
//               alignment: Alignment.center,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.start,
//                   children: [
//                     IconButton(
//                       onPressed: () {
//                         Navigator.pop(context);
//                       },
//                       icon: const Icon(
//                         Icons.chevron_left,
//                         color: Colors.white,
//                         size: 30,
//                       ),
//                     ),
//                   ],
//                 ),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Text(
//                       "New",
//                       style: TextStyle(
//                         color: TColor.gray30,
//                         fontSize: 20,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//             Padding(
//               padding: const EdgeInsets.symmetric(vertical: 20),
//               child: Text(
//                 "Transaction",
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   color: TColor.white,
//                   fontSize: 35,
//                   fontWeight: FontWeight.w700,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildCarousel(Size media) {
//     return SizedBox(
//       width: media.width,
//       height: media.width * 0.6,
//       child: CarouselSlider.builder(
//         options: CarouselOptions(
//           autoPlay: false,
//           aspectRatio: 1,
//           enlargeCenterPage: true,
//           enableInfiniteScroll: true,
//           viewportFraction: 0.65,
//           enlargeFactor: 0.4,
//           enlargeStrategy: CenterPageEnlargeStrategy.zoom,
//           initialPage: _currentCarouselIndex,
//           onPageChanged: (index, reason) {
//             setState(() {
//               _currentCarouselIndex = index;
//               selectedCategory = subCategories[index]["name"];
//               selectedCategoryImg = subCategories[index]["icon"];
//             });
//           },
//         ),
//         itemCount: subCategories.length,
//         itemBuilder: (BuildContext context, int itemIndex, int pageViewIndex) {
//           var category = subCategories[itemIndex];
//           bool isSelected = selectedCategory == category["name"];

//           return TweenAnimationBuilder(
//             tween: ColorTween(
//               begin: Colors.transparent,
//               end: isSelected
//                   ? Colors.blue.withOpacity(0.2)
//                   : Colors.transparent,
//             ),
//             duration: const Duration(milliseconds: 300),
//             builder: (context, color, child) {
//               return GestureDetector(
//                 onTap: () {
//                   setState(() {
//                     selectedCategory = category["name"];
//                     selectedCategoryImg = category["icon"];
//                   });
//                 },
//                 child: Container(
//                   margin: const EdgeInsets.all(10),
//                   decoration: BoxDecoration(
//                     color: color,
//                     borderRadius: BorderRadius.circular(15),
//                   ),
//                   child: Padding(
//                     padding: const EdgeInsets.only(left: 25.0, right: 25.0),
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Image.asset(
//                           category["icon"]!,
//                           width: media.width * 0.4,
//                           height: media.width * 0.4,
//                           fit: BoxFit.fitHeight,
//                         ),
//                         const SizedBox(height: 10),
//                         Text(
//                           category["name"]!,
//                           style: TextStyle(
//                             color: TColor.white,
//                             fontSize: 12,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildDescriptionField() {
//     return Padding(
//       padding: const EdgeInsets.only(top: 30, left: 20, right: 20),
//       child: RoundTextField(
//         title: "Description",
//         titleAlign: TextAlign.center,
//         controller: txtDescription,
//       ),
//     );
//   }

//   Widget _buildTransactionTypeDropdown() {
//     return Padding(
//       padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
//       child: RoundDropdown(
//         title: "Transaction Type",
//         items: const ["Income", "Expense"],
//         selectedValue: selectedTransactionType,
//         onChanged: (String? newValue) {
//           setState(() {
//             selectedTransactionType = newValue;
//           });
//         },
//       ),
//     );
//   }

//   Widget _buildAmountControls() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           ImageButton(
//             image: "assets/img/minus.png",
//             onPressed: () {
//               setState(() {
//                 amountVal -= 1;
//                 if (amountVal < 0) {
//                   amountVal = 0;
//                 }
//                 _amountController.text = amountVal.toStringAsFixed(0);
//               });
//             },
//           ),
//           Expanded(
//             child: Column(
//               children: [
//                 Text(
//                   "Amount",
//                   style: TextStyle(
//                     color: TColor.gray40,
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 8.0),
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 8),
//                     decoration: BoxDecoration(
//                       border: Border.all(color: TColor.gray70),
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: TextField(
//                       keyboardType: TextInputType.number,
//                       style: TextStyle(
//                         color: TColor.white,
//                         fontSize: 30,
//                         fontWeight: FontWeight.w700,
//                       ),
//                       textAlign: TextAlign.center,
//                       controller: _amountController,
//                       decoration: InputDecoration(
//                         border: InputBorder.none,
//                         prefixText: "₦",
//                         prefixStyle: TextStyle(
//                           color: TColor.white,
//                           fontSize: 30,
//                           fontWeight: FontWeight.w700,
//                         ),
//                       ),
//                       onChanged: (value) {
//                         setState(() {
//                           amountVal = double.tryParse(value) ?? amountVal;
//                         });
//                       },
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           ImageButton(
//             image: "assets/img/plus.png",
//             onPressed: () {
//               setState(() {
//                 amountVal += 1;
//                 _amountController.text = amountVal.toStringAsFixed(0);
//               });
//             },
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildAddTransactionButton() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       child: PrimaryButton(
//         title: "Add this transaction",
//         onPressed: () => _addTransaction(context),
//       ),
//     );
//   }
// }

// ignore_for_file: use_build_context_synchronously

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:moneytracker/common/color_extension.dart';
import 'package:moneytracker/common_widget/primary_button.dart';
import 'package:moneytracker/common_widget/round_dropdown.dart';
import 'package:moneytracker/common_widget/round_textfield.dart';
import 'package:moneytracker/view/sqflite/db_helper.dart';
import '../../common_widget/image_button.dart';

class AddTransactionView extends StatefulWidget {
  const AddTransactionView({super.key});

  @override
  State<AddTransactionView> createState() => _AddTransactionViewState();
}

class _AddTransactionViewState extends State<AddTransactionView> {
  final TextEditingController txtDescription = TextEditingController();
  late TextEditingController _amountController;
  String? selectedTransactionType;
  String? selectedCategory;
  int _currentCarouselIndex = 0;
  String? selectedCategoryImg;
  final PageController _pageController = PageController(viewportFraction: 0.8);

  final List<Map<String, String>> subCategories = [
    {"name": "Salary", "icon": "assets/add_icons/salary.png", "color": "0xFF4CAF50"},
    {"name": "Freelancing", "icon": "assets/add_icons/freelancer.png", "color": "0xFF2196F3"},
    {"name": "Investments", "icon": "assets/add_icons/investment.png", "color": "0xFF9C27B0"},
    {"name": "Entertainment", "icon": "assets/add_icons/popcorn.png", "color": "0xFFFF9800"},
    {"name": "Housing", "icon": "assets/add_icons/mansion.png", "color": "0xFF795548"},
    {"name": "Transportation", "icon": "assets/add_icons/commuting.png", "color": "0xFF607D8B"},
    {"name": "Food", "icon": "assets/add_icons/hot-pot.png", "color": "0xFFFF5722"},
    {"name": "Healthcare", "icon": "assets/add_icons/drugs.png", "color": "0xFFE91E63"},
    {"name": "Clothing", "icon": "assets/add_icons/clothes-hanger.png", "color": "0xFF673AB7"},
    {"name": "Personal Care", "icon": "assets/add_icons/personal-hygiene.png", "color": "0xFF00BCD4"},
    {"name": "Miscellaneous", "icon": "assets/add_icons/magic-box.png", "color": "0xFF8BC34A"},
    {"name": "Business/Trading Income", "icon": "assets/add_icons/commuting.png", "color": "0xFF757575"},
    {"name": "Others", "icon": "assets/add_icons/application.png", "color": "0xFF757575"},
  ];

  double amountVal = 0.0;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(text: amountVal.toStringAsFixed(0));
    // Initialize with first category
    selectedCategory = subCategories[0]["name"];
    selectedCategoryImg = subCategories[0]["icon"];
    print("omega:" + DateTime.now().toIso8601String());
  }

  @override
  void dispose() {
    txtDescription.dispose();
    _amountController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  // Future<void> _addTransaction(BuildContext context) async {
  //   if (selectedCategory != null &&
  //       selectedTransactionType != null &&
  //       amountVal != 0 &&
  //       txtDescription.text.isNotEmpty) {
  //     try {
  //       final transactionData = {
  //         'description': txtDescription.text,
  //         'transaction_type': selectedTransactionType,
  //         'amount': amountVal,
  //         'date': DateTime.now().toIso8601String(),
  //         'category': selectedCategory,
  //         'categoryImg': selectedCategoryImg,
  //       };

  //       final dbHelper = DatabaseHelper();
  //       int id = await dbHelper.insertTransaction(transactionData);

  //       if (id > 0) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           SnackBar(
  //             content: const Text('Transaction added successfully!'),
  //             backgroundColor: Colors.green[600],
  //             behavior: SnackBarBehavior.floating,
  //             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  //           ),
  //         );
  //         Navigator.pop(context);
  //       } else {
  //         throw Exception("Transaction failed to insert");
  //       }
  //     } catch (e) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text("Failed to add transaction: $e"),
  //           backgroundColor: Colors.red[600],
  //           behavior: SnackBarBehavior.floating,
  //           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  //         ),
  //       );
  //     }
  //   } else {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: const Text("Please fill in all fields."),
  //         backgroundColor: Colors.orange[600],
  //         behavior: SnackBarBehavior.floating,
  //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  //       ),
  //     );
  //   }
  // }
  Future<void> _addTransaction(BuildContext context) async {
  if (selectedCategory != null &&
      selectedTransactionType != null &&
      amountVal != 0 &&
      txtDescription.text.isNotEmpty) {
    try {
      // Get current user ID
      final currentUser = FirebaseAuth.instance.currentUser;
      final userId = currentUser!.uid;

      // Add userId to the transaction data
      final transactionData = {
        'userId': userId,  // <-- Add this line
        'description': txtDescription.text,
        'transaction_type': selectedTransactionType,
        'amount': amountVal,
        'date': DateTime.now().toIso8601String(),
        'category': selectedCategory,
        'categoryImg': selectedCategoryImg,
      };

      final dbHelper = DatabaseHelper();
      int id = await dbHelper.insertTransaction(transactionData);

      if (id > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Transaction added successfully!'),
            backgroundColor: Colors.green[600],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
        Navigator.pop(context);
      } else {
        throw Exception("Transaction failed to insert");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to add transaction: $e"),
          backgroundColor: Colors.red[600],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("Please fill in all fields."),
        backgroundColor: Colors.orange[600],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.sizeOf(context);
    return Scaffold(
      backgroundColor: const Color(0xFF0D4F3C), // Dark green background
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(media),
            _buildCarousel(media),
            _buildFormFields(),
            _buildAddTransactionButton(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(Size media) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF2E7D32), // Medium green
            const Color(0xFF1B5E20), // Dark green
          ],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      "New Transaction",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48), // Balance the back button
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(
                    Icons.account_balance_wallet_rounded,
                    size: 60,
                    color: Colors.white.withOpacity(0.9),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Add Transaction",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCarousel(Size media) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Text(
            "Select Category",
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 15),
          SizedBox(
            height: media.width * 0.35,
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentCarouselIndex = index;
                  selectedCategory = subCategories[index]["name"];
                  selectedCategoryImg = subCategories[index]["icon"];
                });
              },
              itemCount: subCategories.length,
              itemBuilder: (context, index) {
                var category = subCategories[index];
                bool isSelected = _currentCarouselIndex == index;
                
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: EdgeInsets.symmetric(
                    horizontal: isSelected ? 10 : 20,
                    vertical: isSelected ? 0 : 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? Colors.white.withOpacity(0.15)
                        : Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected 
                          ? Colors.white.withOpacity(0.3)
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Center(
                          child: Image.asset(
                            category["icon"]!,
                            width: 35,
                            height: 35,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.category,
                                size: 35,
                                color: Colors.white.withOpacity(0.8),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        category["name"]!,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 15),
          // Page indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              subCategories.length,
              (index) => Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _currentCarouselIndex == index
                      ? Colors.white.withOpacity(0.8)
                      : Colors.white.withOpacity(0.3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormFields() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          _buildDescriptionField(),
          const SizedBox(height: 20),
          _buildTransactionTypeDropdown(),
          const SizedBox(height: 20),
          _buildAmountControls(),
        ],
      ),
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Description",
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: TextField(
            controller: txtDescription,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: "Enter transaction description",
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionTypeDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Transaction Type",
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: DropdownButtonFormField<String>(
            value: selectedTransactionType,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
              hintText: "Select transaction type",
              hintStyle: TextStyle(color: Colors.white),
            ),
            dropdownColor: const Color(0xFF1B5E20),
            style: const TextStyle(color: Colors.white),
            items: ["Income", "Expense"].map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
            onChanged: (String? newValue) {
              setState(() {
                selectedTransactionType = newValue;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAmountControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Amount",
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            IconButton(
              onPressed: () {
                setState(() {
                  amountVal = (amountVal - 1).clamp(0, double.infinity);
                  _amountController.text = amountVal.toStringAsFixed(0);
                });
              },
              icon: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.remove, color: Colors.white),
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                ),
                child: TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(16),
                    prefixText: "₦",
                    prefixStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      amountVal = double.tryParse(value) ?? amountVal;
                    });
                  },
                ),
              ),
            ),
            IconButton(
              onPressed: () {
                setState(() {
                  amountVal += 1;
                  _amountController.text = amountVal.toStringAsFixed(0);
                });
              },
              icon: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.add, color: Colors.white),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAddTransactionButton() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(20),
      height: 56,
      child: ElevatedButton(
        onPressed: () => _addTransaction(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white.withOpacity(0.9),
          foregroundColor: const Color(0xFF1B5E20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: const Text(
          "Add Transaction",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}