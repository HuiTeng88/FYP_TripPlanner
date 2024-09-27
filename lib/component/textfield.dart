import 'package:flutter/material.dart';

class MyTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final bool obscureText;
  final bool readOnly; // Add readOnly parameter
  final TextInputType inputType;
  final FocusNode? focusNode;

  const MyTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.obscureText,
    this.readOnly = false, // Default to false
    required this.inputType,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        readOnly: readOnly, // Set the readOnly property
        decoration: InputDecoration(
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Color.fromARGB(255, 155, 181, 206)),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Color.fromARGB(255, 0, 55, 255)),
          ),
          fillColor: const Color.fromARGB(255, 220, 228, 255),
          filled: false,
          hintText: hintText,
          hintStyle: TextStyle(color: Colors.grey[500]),
        ),
        keyboardType: inputType,
        focusNode: focusNode,
      ),
    );
  }
}
