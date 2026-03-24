## FinanceFlow
FinanceFlow is a personal finance tracking app built using Flutter. The app uses SQLite for local database storage and Firebase for cloud authentication. It has three main sections, accessible through bottom navigation:

 - Home View: Displays all transactions for the current month along with visual graphs.
 - Transaction Calendar: Displays transactions by day in a calendar format.
 - Settings: Contains minor details like username and app preferences.

# Key Features:
 - Add and delete transactions (editing transactions is not supported currently).
 - Firebase Email/Password authentication.
 - Local storage of transactions using SQLite.
 - Firebase Firestore for cloud-based transaction storage (currently disabled).

# Note:
 - Transaction data is stored locally using SQLite. Cloud storage via Firebase is planned but not yet active.
 - User details such as username are stored in Firebase.

# Screenshots:
<p align="center"> <img src="https://github.com/user-attachments/assets/ebbd7d91-fff7-4456-a715-9f38107b77c0" width="30%" /> <img src="https://github.com/user-attachments/assets/1df3e681-e8b4-4e7f-b0e5-71e651f98f4c" width="30%" /> <img src="https://github.com/user-attachments/assets/57bebc08-6f83-40c5-a11b-28f69a28a6c4" width="30%" /> </p> 

<p align="center"> <img src="https://github.com/user-attachments/assets/0919893e-73df-4519-898a-6bb14bf3a53b" width="30%" /> <img src="https://github.com/user-attachments/assets/f804774f-02f2-4785-97a5-b39609ef838f" width="30%" /> <img src="https://github.com/user-attachments/assets/5c034d36-e88e-4fb3-ba8c-e986640ea809" width="30%" /> </p>

<p align="center"> <img src="https://github.com/user-attachments/assets/87a4eea6-dde7-486b-9742-89a8555962a6" width="30%" /> <img src="https://github.com/user-attachments/assets/91cd437e-e99c-4760-92b0-9d26ce0b1cbf" width="30%" /> <img src="https://github.com/user-attachments/assets/14ed75f2-d27d-4d04-8536-bce68f0e13ca" width="30%" /> </p>

# Getting Started
1. Clone the Project:
bash
Copy code
git clone https://github.com/your-repo/FinanceFlow.git
2. Connect Firebase:
Set up Firebase in the Firebase Console.
Configure Firebase Authentication (Email/Password) and Firestore.
3. Run the App:
Register a new user account.
Log in and start adding your transactions!
Enabling Firebase Cloud for Transactions
To enable Firebase Firestore for transaction storage:

# Uncomment the relevant parts in:
MainViewTab()
DatabaseHelper()
SettingView()
Cloud-based functions are located at the end of the DatabaseHelper() file.
After uncommenting, Firebase Firestore will be enabled for cloud-based transaction storage.


# Resources for Flutter Beginners
Lab: Write your first Flutter app
Cookbook: Useful Flutter samples
For further help with Flutter, view the official Flutter documentation, including tutorials and full API references.

This README includes all necessary sections, images arranged in rows of three, and is formatted for clear readability on GitHub.
