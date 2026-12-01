import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static const String _family = 'Poppins';

  static TextStyle _base({
    required double size,
    required FontWeight weight,
    Color color = AppColors.primaryText,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: _family,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle get display =>
      _base(size: 37, weight: FontWeight.w800, height: 1.15);
  static TextStyle get h1 =>
      _base(size: 25, weight: FontWeight.w800, height: 1.2);
  static TextStyle get h2 => _base(size: 21, weight: FontWeight.w700);
  static TextStyle get h3 => _base(size: 17, weight: FontWeight.w700);
  static TextStyle get sectionTitle =>
      _base(size: 14, weight: FontWeight.w800, letterSpacing: 0.5);
  static TextStyle get sectionAction =>
      _base(size: 11, weight: FontWeight.w600);
  static TextStyle get body => _base(size: 13, weight: FontWeight.w400);
  static TextStyle get bodySmall => _base(
        size: 11,
        weight: FontWeight.w400,
        color: AppColors.secondaryText,
      );
  static TextStyle get caption => _base(
        size: 10,
        weight: FontWeight.w500,
        color: AppColors.secondaryText,
      );
  static TextStyle get microCaption => _base(
        size: 9,
        weight: FontWeight.w600,
        color: AppColors.secondaryText,
        letterSpacing: 0.3,
      );
  static TextStyle get productName =>
      _base(size: 11, weight: FontWeight.w700);
  static TextStyle get productPrice =>
      _base(size: 12, weight: FontWeight.w800);
  static TextStyle get productBrand => _base(
        size: 9,
        weight: FontWeight.w600,
        color: AppColors.secondaryText,
        letterSpacing: 0.5,
      );
  static TextStyle get button =>
      _base(size: 13, weight: FontWeight.w700, letterSpacing: 0.4);
}