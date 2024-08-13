import 'package:flutter/material.dart';

class SquareTile extends StatelessWidget {
  final String imagePath;
  final Function()? onTap;
  final double height;
  final double width;

  const SquareTile({super.key, required this.imagePath, required this.onTap, required this.height, required this.width});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        width: width, // Ensure width is same as height to maintain a square shape
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10), // Rounded corners
          image: DecorationImage(
            image: AssetImage(imagePath),
            fit: BoxFit.cover, // Ensure the image covers the container
          ),
        ),
      ),
    );
  }
}
