import 'package:flutter/material.dart';

/// Shared circular icon badge used on password recovery screens.
class AuthIconBadge extends StatelessWidget {
  final IconData icon;

  const AuthIconBadge({super.key, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: const BoxDecoration(
        color: Color(0xFFF3F3F1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 22, color: const Color(0xFF151515)),
    );
  }
}

