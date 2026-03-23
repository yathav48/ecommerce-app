import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';

class LoginPage extends StatefulWidget {
  final VoidCallback? onLoginSuccess;
  const LoginPage({this.onLoginSuccess, super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;

  bool _isValidEmail(String email) {
    return RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(email);
  }

  void login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty) {
      Get.snackbar(
        "Error",
        "Please enter email",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }
    if (!_isValidEmail(email)) {
      Get.snackbar(
        "Error",
        "Please enter valid email format",
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (password.isEmpty) {
      Get.snackbar(
        "Error",
        "Please enter password",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }
    if (password.length < 6) {
      Get.snackbar(
        "Error",
        "Password must be at least 6 characters",
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    setState(() {
      isLoading = true;
    });
    try {
      print("========== FIREBASE LOGIN DEBUG ==========");
      print("Email: $email");
      print("Firebase Auth instance: ${FirebaseAuth.instance}");
      print("Firebase app initialized: ${Firebase.apps.isNotEmpty}");

      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      print("Login successful!");
      if (widget.onLoginSuccess != null) widget.onLoginSuccess!();
      Get.snackbar(
        "Success",
        "Logged in successfully",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: Duration(seconds: 2),
        margin: EdgeInsets.only(bottom: 10),
      );
    } on FirebaseAuthException catch (e) {
      print("Firebase Auth Error Code: ${e.code}");
      print("Firebase Auth Error Message: ${e.message}");
      print("Full Error: $e");

      String errorMsg = "Login failed";
      switch (e.code) {
        case 'user-not-found':
          errorMsg = "User not found. Create user in Firebase Console first.";
          print(
            "Action: Go to Firebase Console → Authentication → Add a test user",
          );
          break;
        case 'wrong-password':
          errorMsg = "Wrong password. Please try again.";
          break;
        case 'invalid-email':
          errorMsg = "Invalid email address.";
          break;
        case 'user-disabled':
          errorMsg = "This user account is disabled in Firebase.";
          break;
        case 'too-many-requests':
          errorMsg = "Too many login attempts. Try again later.";
          break;
        default:
          if (e.message?.contains("CONFIGURATION_NOT_FOUND") == true ||
              e.code.contains("configuration")) {
            errorMsg =
                "Firebase auth not enabled.\n\nFix: Enable Email/Password in Firebase Console:\n1. Go to Authentication\n2. Click 'Sign-in method'\n3. Enable 'Email/Password'\n4. Restart the app";
            print(
              "Action: Go to Firebase Console and enable Email/Password auth",
            );
          } else {
            errorMsg = "Error: ${e.message ?? e.code}";
          }
      }
      Get.snackbar(
        "Login Failed",
        errorMsg,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        duration: Duration(seconds: 5),
      );
    } on FirebaseException catch (e) {
      print("Firebase Exception: ${e.code} - ${e.message}");
      String errorMsg = "Firebase error: ${e.message}";
      if (e.message?.contains("CONFIGURATION_NOT_FOUND") == true) {
        errorMsg =
            "Firebase not properly configured. Check Firebase Console setup.";
        print("Make sure Email/Password authentication is enabled in Firebase");
      }
      Get.snackbar(
        "Firebase Error",
        errorMsg,
        snackPosition: SnackPosition.BOTTOM,
        duration: Duration(seconds: 5),
      );
    } catch (e) {
      print("General Error: $e");
      Get.snackbar(
        "Error",
        "Unexpected error: ${e.toString()}",
        snackPosition: SnackPosition.BOTTOM,
        duration: Duration(seconds: 5),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Login")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextSelectionTheme(
              data: TextSelectionThemeData(
                selectionColor: Colors.lightBlue.withOpacity(0.3),
                selectionHandleColor: Colors.blueAccent,
              ),
              child: TextField(
                cursorColor: Colors.blueAccent,
                controller: emailController,
                decoration: InputDecoration(
                  labelText: "Email",
                  hintText: "example@gmail.com",
                  prefixIcon: Icon(Icons.email),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey, width: 1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.blue.withOpacity(0.5),
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  labelStyle: TextStyle(color: Colors.grey),
                  floatingLabelStyle: TextStyle(color: Colors.black),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
            ),
            SizedBox(height: 16),
            TextSelectionTheme(
              data: TextSelectionThemeData(
                selectionHandleColor: Colors.blueAccent,
                selectionColor: Colors.lightBlue.withOpacity(0.3),
              ),
              child: TextField(
                controller: passwordController,
                decoration: InputDecoration(
                  labelText: "Password",
                  hintText: "At least 6 characters",
                  prefixIcon: Icon(Icons.lock),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey, width: 1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.blue.shade200,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  labelStyle: TextStyle(color: Colors.grey),
                  floatingLabelStyle: TextStyle(color: Colors.black),
                ),
                cursorColor: Colors.blueAccent,
                obscureText: true,
              ),
            ),
            SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigoAccent,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: isLoading
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.deepOrangeAccent,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          "Login",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
