import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:food_delivery_app/admin/admin_login.dart';
import 'package:food_delivery_app/firebase_options.dart';
import 'package:food_delivery_app/pages/home.dart';
import 'package:food_delivery_app/pages/onboard.dart';
import 'package:food_delivery_app/admin/home_admin.dart';
import 'package:food_delivery_app/services/shared_pref.dart';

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
      title: "Food Delivery App",
      theme: ThemeData(
        primarySwatch: Colors.orange,
      ),
      home: FutureBuilder<bool?>(
  future: SharedPreferenceHelper().getAdminLogin(),
  builder: (context, adminSnapshot) {
    if (adminSnapshot.connectionState == ConnectionState.waiting) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // Admin Logged In
    if (adminSnapshot.data == true) {
      return const HomeAdmin();
    }

    // User Logged In
    if (FirebaseAuth.instance.currentUser != null) {
      return const Home();
    }

    // No Login
    return const Onboard();
  },
),

      routes: {
        '/home': (context) => const Home(),
        '/adminLogin': (context) => const AdminLogin(),
      },
    );
  }
}