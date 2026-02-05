import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../view/auth/login/login_screen.dart';
import '../view/auth/register/register_screen.dart';
import '../view/home/home_screen.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _showLogin = true;

  void _toggleView() {
    setState(() {
      _showLogin = !_showLogin;
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        if (snapshot.hasData) {
          return HomeScreen();
        }

        return _showLogin
            ? LoginScreen(onRegisterTap: _toggleView)
            : RegisterScreen(onLoginTap: _toggleView);
      },
    );
  }
}
