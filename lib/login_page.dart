import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  // Helper to check Dark Mode
  bool isDarkMode(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  Future<void> _authAction({required bool isLogin}) async {
    if (_emailController.text.trim().isEmpty || _passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Please enter both email and password!"),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
          )
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      if (isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      } else {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      }
    } on FirebaseAuthException catch (e) {
      String message = "An error occurred";
      if (e.code == 'weak-password') {
        message = "Password must be at least 6 characters.";
      } else if (e.code == 'email-already-in-use') {
        message = "This email is already registered.";
      } else if (e.code == 'invalid-email') {
        message = "Please enter a valid email address.";
      } else {
        message = e.message ?? "Authentication failed";
      }

      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          )
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: Please check your connection and inputs."),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          )
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // DYNAMIC TEXT COLOR
    Color textColor = isDarkMode(context) ? Colors.white : Colors.black87;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            // Darker gradient in dark mode so it's not too bright
            colors: isDarkMode(context)
                ? [Color(0xFF1F1F1F), Color(0xFF121212)]
                : [Colors.deepPurple, Colors.indigo],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.school, size: 80, color: Colors.white),
                SizedBox(height: 10),
                Text(
                  "Student Space",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 40),

                Card(
                  elevation: 8,
                  // DARK MODE FIX: Card color
                  color: isDarkMode(context) ? Color(0xFF1E1E1E) : Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        Text(
                          "Welcome Back",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            // DARK MODE FIX: Text color
                            color: textColor,
                          ),
                        ),
                        SizedBox(height: 20),

                        TextField(
                          controller: _emailController,
                          style: TextStyle(color: textColor), // Input text color
                          decoration: InputDecoration(
                            labelText: "Email",
                            labelStyle: TextStyle(color: isDarkMode(context) ? Colors.white70 : Colors.grey[700]),
                            prefixIcon: Icon(Icons.email_outlined, color: isDarkMode(context) ? Colors.white70 : Colors.grey),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: isDarkMode(context) ? Colors.white24 : Colors.grey),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.deepPurple, width: 2),
                            ),
                          ),
                        ),
                        SizedBox(height: 16),

                        TextField(
                          controller: _passwordController,
                          obscureText: true,
                          style: TextStyle(color: textColor), // Input text color
                          decoration: InputDecoration(
                            labelText: "Password",
                            labelStyle: TextStyle(color: isDarkMode(context) ? Colors.white70 : Colors.grey[700]),
                            prefixIcon: Icon(Icons.lock_outline, color: isDarkMode(context) ? Colors.white70 : Colors.grey),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: isDarkMode(context) ? Colors.white24 : Colors.grey),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.deepPurple, width: 2),
                            ),
                          ),
                        ),
                        SizedBox(height: 24),

                        if (_isLoading)
                          CircularProgressIndicator()
                        else
                          Column(
                            children: [
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.deepPurple,
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12)
                                    ),
                                  ),
                                  onPressed: () => _authAction(isLogin: true),
                                  child: Text(
                                    "LOGIN",
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                ),
                              ),
                              SizedBox(height: 16),

                              TextButton(
                                onPressed: () => _authAction(isLogin: false),
                                child: Text("New here? Create Account", style: TextStyle(color: Colors.deepPurpleAccent)),
                              ),
                            ],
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
    );
  }
}