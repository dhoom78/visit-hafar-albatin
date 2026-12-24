// Flutter visuals: category colors and icons for place browsing.
import 'package:flutter/material.dart';

import '../models/category.dart';

IconData categoryIconForKey(String? iconKey) {
  switch (iconKey) {
    case 'restaurant':
      return Icons.restaurant_rounded;
    case 'cafe':
      return Icons.local_cafe_rounded;
    case 'entertainment':
      return Icons.celebration_rounded;
    case 'shopping':
      return Icons.shopping_bag_rounded;
    case 'park':
      return Icons.park_rounded;
    case 'hotel':
    case 'hotels':
      return Icons.hotel_rounded;
    case 'heritage':
      return Icons.account_balance_rounded;
    case 'family':
      return Icons.family_restroom_rounded;
    default:
      return Icons.explore_rounded;
  }
}

List<Color> categoryGradient(Category category) {
  final primary = colorFromHex(category.primaryColorHex);
  final secondary = colorFromHex(category.secondaryColorHex);
  if (primary != null && secondary != null) {
    return [primary, secondary];
  }

  final fallbackPalettes = <List<Color>>[
    const [Color(0xff1F4D2B), Color(0xff3E8A4E)],
    const [Color(0xff3A5A40), Color(0xff588157)],
    const [Color(0xff264133), Color(0xff4F7F65)],
    const [Color(0xff143D2A), Color(0xff2F8F3F)],
    const [Color(0xff1C3A2A), Color(0xff6B9B74)],
    const [Color(0xff2A3F2E), Color(0xff87A878)],
  ];

  final index = category.id.hashCode.abs() % fallbackPalettes.length;
  return fallbackPalettes[index];
}

Color? colorFromHex(String? input) {
  if (input == null || input.trim().isEmpty) return null;
  final cleaned = input.replaceAll('#', '').trim();
  final normalized = cleaned.length == 6 ? 'FF$cleaned' : cleaned;
  final value = int.tryParse(normalized, radix: 16);
  if (value == null) return null;
  return Color(value);
}
