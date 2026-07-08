import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Clean typography definition using Poppins.
class AppTextStyles {
  AppTextStyles._();

  static TextStyle get titleLarge => GoogleFonts.poppins(
        fontSize: 28,
        fontWeight: FontWeight.w900,
        color: AppColors.darkPurple,
        letterSpacing: -0.5,
      );

  static TextStyle get titleMedium => GoogleFonts.poppins(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: AppColors.primary,
        letterSpacing: -0.5,
      );

  static TextStyle get question => GoogleFonts.poppins(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        color: AppColors.darkPurple,
        height: 1.3,
      );

  static TextStyle get storyText => GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.darkPurple,
        height: 1.6,
      );

  static TextStyle get buttonText => GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: Colors.white,
      );

  static TextStyle get bodyLarge => GoogleFonts.poppins(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.darkPurple,
        height: 1.35,
      );

  static TextStyle get bodyMedium => GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textGray,
      );

  static TextStyle get badgeText => GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: AppColors.primary,
        letterSpacing: 1.5,
      );
}
