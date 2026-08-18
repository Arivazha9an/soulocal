import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Placeholder Profile screen reached from the Home header avatar.
/// Replace with the full SouLocal profile module when available.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile'), backgroundColor: AppColors.primary),
      body: const Center(
        child: Text('Profile details go here'),
      ),
    );
  }
}
