import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Color? backgroundColor;
  final String? text;

  const CustomButton({
    super.key,
    required this.onPressed,
    required this.text,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 5, left: 3),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          // backgroundColor: backgroundColor ?? Colors.black.withOpacity(0.0),
          shape: RoundedRectangleBorder(
            side: const BorderSide(
              color: Colors.black,
              width: 1,
            ), // Active border
            borderRadius: BorderRadius.circular(20),
          ), // Kotak dengan sudut melengkung
          padding: const EdgeInsets.all(7),
          elevation: 5,
        ),
        child: Text(
          text ?? "",
          style: const TextStyle(fontSize: 14, color: Colors.black),
        ),
      ),
    );
  }
}
