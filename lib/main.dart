import "package:flutter/material.dart";
import "package:get/get.dart";
import "pages/product_page.dart";
import "pages/login_page.dart";
import "controllers/cart_controller.dart";
import "controllers/wishlist_controller.dart";
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

String getEnv(String key) {
  final value = dotenv.env[key];
  if (value == null || value.isEmpty) {
    throw Exception("$key is missing in .env file");
  }
  return value;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");

  final apiKey = getEnv('API_KEY');
  final appId = getEnv('APP_ID');

  try {
    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        messagingSenderId: getEnv('MESSAGING_SENDER_ID'),
        projectId: getEnv('PROJECT_ID'),
        storageBucket: getEnv('STORAGE_BUCKET'),
      ),
    );
    print("Firebase initialized successfully");
    print("Project ID: ecommerce-2c60f");
  } catch (e) {
    print("Firebase init error: $e");
    print("Firebase may fail - check console errors below");
  }

  Get.put(CartController(), permanent: true);
  Get.put(WishlistController(), permanent: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      home: AuthWrapper(),
    );
  }
}

// This widget checks if user is logged in
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        // User is logged in
        if (snapshot.hasData) {
          return ProductPage();
        }
        // User not logged in - show login page
        return LoginPage();
      },
    );
  }
}
