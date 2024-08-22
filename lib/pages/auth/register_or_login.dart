import 'package:flutter/material.dart';
import 'package:fyp/pages/auth/login.dart';
import 'package:fyp/pages/auth/register.dart';

class RegisterOrLogin extends StatefulWidget {
  const RegisterOrLogin({super.key});

  @override
  State<RegisterOrLogin> createState() => _RegisterOrLoginState();
}

class _RegisterOrLoginState extends State<RegisterOrLogin> {
  //initial show login page
  bool showLoginPage = true;

  //toggle between login and register
  void togglePage() {
    setState(() {
      showLoginPage = !showLoginPage;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (showLoginPage) {
      return Login(
        onTap: togglePage,
      );
    } else {
      return Register(
        onTap: togglePage,
      );
    }
  }
}
