import 'package:flutter/material.dart';

class Category {
  final String id;
  final String label;
  final Color color;
  final String icon;

  const Category({
    required this.id,
    required this.label,
    required this.color,
    required this.icon,
  });
}

const List<Category> categories = [
  Category(id: 'food', label: 'Food & Drink', color: Color(0xFFF59E0B), icon: '🍔'),
  Category(id: 'transport', label: 'Transport', color: Color(0xFF6366F1), icon: '🚗'),
  Category(id: 'shopping', label: 'Shopping', color: Color(0xFFEC4899), icon: '🛍️'),
  Category(id: 'health', label: 'Health', color: Color(0xFF22C55E), icon: '💊'),
  Category(id: 'entertainment', label: 'Entertainment', color: Color(0xFF06B6D4), icon: '🎬'),
  Category(id: 'housing', label: 'Housing', color: Color(0xFFF97316), icon: '🏠'),
  Category(id: 'other', label: 'Other', color: Color(0xFF8B5CF6), icon: '📦'),
];

Category getCategoryById(String id) {
  return categories.firstWhere(
    (c) => c.id == id,
    orElse: () => categories.last,
  );
}

// Colors used across the app (same palette as the original React Native app)
const Color kBackground = Color(0xFF0F1117);
const Color kCard = Color(0xFF1A1D2E);
const Color kBorder = Color(0xFF2E3150);
const Color kInput = Color(0xFF242740);
const Color kPrimary = Color(0xFF6366F1);
const Color kText = Color(0xFFE2E8F0);
const Color kMuted = Color(0xFF8892A4);

// Currency symbol. Change it here (e.g. 'Rs ') to change it everywhere.
const String kCurrency = '€';
