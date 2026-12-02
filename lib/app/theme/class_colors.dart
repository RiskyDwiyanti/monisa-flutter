import 'package:flutter/material.dart';
import 'package:monisa/app/theme/app_colors.dart';

/// Aturan warna kelas digital. 
class ClassColors {
  ClassColors._();

  // Hanya warna yang punya aset spiral di KelasCard.
  static const List<Color> palette = [
    AppColors.Blush,
    AppColors.Sky,
    AppColors.Butter,
  ];

  /// Warna kelas berdasarkan id kelas digital (id % 3).
  static Color of(int classId) => palette[classId % palette.length];
}