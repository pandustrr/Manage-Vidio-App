import 'package:flutter/material.dart';
import 'tailwind_colors.dart';

class TStyles {
  // Border Radius
  static BorderRadius roundedNone = BorderRadius.zero;
  static BorderRadius roundedSm = BorderRadius.circular(2);
  static BorderRadius rounded = BorderRadius.circular(4);
  static BorderRadius roundedMd = BorderRadius.circular(6);
  static BorderRadius roundedLg = BorderRadius.circular(8);
  static BorderRadius roundedXl = BorderRadius.circular(12);
  static BorderRadius rounded2xl = BorderRadius.circular(16);
  static BorderRadius roundedFull = BorderRadius.circular(9999);

  // Shadows (simulated)
  static List<BoxShadow> shadowSm = [
    BoxShadow(
      color: Colors.black.withOpacity(0.05),
      offset: const Offset(0, 1),
      blurRadius: 2,
    ),
  ];

  static List<BoxShadow> shadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.1),
      offset: const Offset(0, 1),
      blurRadius: 3,
    ),
    BoxShadow(
      color: Colors.black.withOpacity(0.06),
      offset: const Offset(0, 1),
      blurRadius: 2,
    ),
  ];

  static List<BoxShadow> shadowMd = [
    BoxShadow(
      color: Colors.black.withOpacity(0.1),
      offset: const Offset(0, 4),
      blurRadius: 6,
      spreadRadius: -1,
    ),
    BoxShadow(
      color: Colors.black.withOpacity(0.06),
      offset: const Offset(0, 2),
      blurRadius: 4,
      spreadRadius: -1,
    ),
  ];

  // Card Decoration
  static BoxDecoration cardDecoration = BoxDecoration(
    color: Colors.white,
    borderRadius: roundedXl,
    boxShadow: shadowSm,
    border: Border.all(color: TColors.slate200),
  );
}
