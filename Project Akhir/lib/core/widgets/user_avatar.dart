import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Avatar lingkaran: huruf awal nama (atau ikon orang jika nama kosong).
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.name, this.size = 80});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? null : name.trim()[0].toUpperCase();

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.primarySoft,
        shape: BoxShape.circle,
      ),
      child: initial == null
          ? Icon(Icons.person_rounded, size: size * 0.5, color: AppColors.primary)
          : Text(
              initial,
              style: TextStyle(
                fontSize: size * 0.42,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
    );
  }
}