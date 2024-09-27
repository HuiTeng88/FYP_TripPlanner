import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/component/button.dart';
import 'package:fyp/component/square_tile.dart';
import 'package:fyp/component/textfield.dart';
import 'package:fyp/pages/auth/auth_google.dart';

class Register extends StatefulWidget {
  final Function()? onTap;

  const Register({super.key, required this.onTap});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  // Text editing controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confrimPasswordController = TextEditingController();

  // Sign up method
  void signUserUp() async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      },
    );

    try {
      // Check password and confirm password
      if (emailController.text.isEmpty || passwordController.text.isEmpty || confrimPasswordController.text.isEmpty) {
        errorMsg('Please fill in all fields');
      } else if (passwordController.text != confrimPasswordController.text) {
        Navigator.pop(context);
        errorMsg('Password not match');
      } else {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailController.text,
          password: passwordController.text,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registered successfully!')),
        );
        Navigator.pop(context);
      }
    } on FirebaseAuthException catch (e) {
      Navigator.pop(context); // Pop the loading dialog
      if (e.code == 'email-already-in-use') {
        errorMsg('The account already exists for that email.');
      } else {
        errorMsg('An error occurred. Please try again.');
      }
    }
  }

 void errorMsg(String text) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color.fromARGB(255, 249, 246, 239),
          title: const Center(
            child: Text(
              'Error',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
          content: Text(text),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Got It', style: TextStyle(color: Color.fromARGB(255, 150, 172, 252))),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 249, 246, 239),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 80),

                  // Logo
                  const Icon(
                    Icons.person,
                    size: 150,
                  ),

                  const SizedBox(height: 10),

                  // Welcome back
                  const Text(
                    'Create a new account',
                    style: TextStyle(
                      color: Color.fromARGB(255, 87, 87, 87),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Email text field
                  MyTextField(
                    controller: emailController,
                    hintText: 'Email',
                    obscureText: false,
                    inputType: TextInputType.text,
                  ),

                  const SizedBox(height: 25),

                  // Password text field
                  MyTextField(
                    controller: passwordController,
                    hintText: 'Password',
                    obscureText: true,
                    inputType: TextInputType.text,
                  ),

                  const SizedBox(height: 25),

                  // Confirm password text field
                  MyTextField(
                    controller: confrimPasswordController,
                    hintText: 'Confirm Password',
                    obscureText: true,
                    inputType: TextInputType.text,
                  ),

                  const SizedBox(height: 35),

                  // Sign up button
                  MyButton(
                    text: 'Sign Up',
                    onTap: signUserUp,
                  ),

                  const SizedBox(height: 25),

                  // Continue with
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Divider(
                            thickness: 0.5,
                            color: Colors.grey[400],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0),
                          child: Text(
                            'Or Continue With',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            thickness: 0.5,
                            color: Colors.grey[400],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // Google sign-in
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SquareTile(
                        onTap: () => AuthGoogle().signInWithGoogle(),
                        imagePath: 'lib/images/google.png',
                        height: 50,
                        width: 300,
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  // Register now
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account?',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      const SizedBox(width: 5),
                      GestureDetector(
                        onTap: widget.onTap,
                        child: const Text(
                          'LOGIN NOW',
                          style: TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
