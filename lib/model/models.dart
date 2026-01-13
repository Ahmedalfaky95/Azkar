// models.dart
import 'package:flutter/material.dart';

// -----------------------------------------------------------
// A. SingleAzkar Model
// -----------------------------------------------------------
class SingleAzkar {
  final int id;
  final String textAr;
  final int repeat;
  final String? virtueAr;
  int currentCount;

  SingleAzkar({
    required this.id,
    required this.textAr,
    required this.repeat,
    this.virtueAr,
    this.currentCount = 0,
  });

  factory SingleAzkar.fromJson(Map<String, dynamic> json) {
    return SingleAzkar(
      id: json['id'] as int,
      textAr: json['text_ar'] as String,
      repeat: json['repeat'] as int,
      virtueAr: json['virtue_ar'] as String?,
    );
  }

  void resetCount() {
    currentCount = 0;
  }
}

// -----------------------------------------------------------
// B. AzkarCategory Model
// -----------------------------------------------------------
class AzkarCategory {
  final String title;
  final IconData icon;
  final Color color;
  final List<SingleAzkar> azkarList;

  const AzkarCategory({
    required this.title,
    required this.icon,
    required this.color,
    required this.azkarList,
  });

  factory AzkarCategory.fromJson(Map<String, dynamic> json) {
    String hexColor = json['color_hex'] as String;
    Color categoryColor = Color(int.parse('0xFF$hexColor'));

    IconData categoryIcon = _getIconData(json['icon'] as String);

    List<SingleAzkar> azkarList = (json['azkar_list'] as List)
        .map((azkarJson) => SingleAzkar.fromJson(azkarJson))
        .toList();

    return AzkarCategory(
      title: json['category_title'] as String,
      icon: categoryIcon,
      color: categoryColor,
      azkarList: azkarList,
    );
  }
}

IconData _getIconData(String iconName) {
  switch (iconName) {
    case 'wb_sunny_outlined':
      return Icons.wb_sunny_outlined;
    case 'nights_stay_outlined':
      return Icons.nights_stay_outlined;
    case 'menu_book':
      return Icons.menu_book;
    case 'king_bed_outlined':
      return Icons.king_bed_outlined;
    case 'mosque_outlined':
      return Icons.mosque_outlined;
    case 'visibility':
      return Icons.visibility;
    default:
      return Icons.category;
  }
}