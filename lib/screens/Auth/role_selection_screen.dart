import 'package:flutter/material.dart';
import 'package:cropcare_app/screens/Auth/login.dart';
import 'package:cropcare_app/screens/Auth/register.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade300,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 50),

            const SizedBox(height: 40),

            // Crop ICON
            const Icon(
              Icons.eco,
              size: 90,
              color: Color.fromRGBO(34, 139, 34, 1.0),
            ),

            const SizedBox(height: 20),

            const Text(
              "Welcome to CropCare",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),

            const SizedBox(height: 6),

            const Text(
              "Your smart farming companion",
              style: TextStyle(color: Colors.black),
            ),

            const SizedBox(height: 40),

            // ✅ ADMIN BUTTON
            roleButton(
              text: "REGISTER",
              icon: Icons.admin_panel_settings,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RegisterPage(), // ❌ const nahi
                  ),
                );
              },
            ),

            const SizedBox(height: 16),

            // USER BUTTON
            roleButton(
              text: "LOGIN",
              icon: Icons.person,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget roleButton({
    required String text,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 30),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          color: Color.fromRGBO(34, 139, 34, 1.0),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 10),
            Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
