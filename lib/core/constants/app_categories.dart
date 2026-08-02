import 'package:flutter/material.dart';

/// Fixed set of categories suggested by the assignment brief.
/// Kept as a simple string enum-like list so the AI extraction step
/// can map free-text categories onto a known, closed set.
enum ExpenseCategory {
  food,
  shopping,
  travel,
  utilities,
  entertainment,
  others;

  String get label {
    switch (this) {
      case ExpenseCategory.food:
        return 'Food';
      case ExpenseCategory.shopping:
        return 'Shopping';
      case ExpenseCategory.travel:
        return 'Travel';
      case ExpenseCategory.utilities:
        return 'Utilities';
      case ExpenseCategory.entertainment:
        return 'Entertainment';
      case ExpenseCategory.others:
        return 'Others';
    }
  }

  /// Best-effort mapping from a free-text AI-extracted category
  /// (e.g. "Groceries", "Dining", "Gas") onto our closed category set.
  static ExpenseCategory fromLoose(String? raw) {
    if (raw == null || raw.trim().isEmpty) return ExpenseCategory.others;
    final v = raw.toLowerCase();
    if (_matches(
        v, ['food', 'grocery', 'groceries', 'dining', 'restaurant', 'cafe'])) {
      return ExpenseCategory.food;
    }
    if (_matches(
        v, ['shop', 'shopping', 'clothes', 'clothing', 'retail', 'apparel'])) {
      return ExpenseCategory.shopping;
    }
    if (_matches(v, [
      'travel',
      'flight',
      'taxi',
      'cab',
      'uber',
      'fuel',
      'gas',
      'transport'
    ])) {
      return ExpenseCategory.travel;
    }
    if (_matches(v, [
      'utility',
      'utilities',
      'electric',
      'water',
      'internet',
      'phone',
      'bill'
    ])) {
      return ExpenseCategory.utilities;
    }
    if (_matches(
        v, ['entertainment', 'movie', 'game', 'subscription', 'streaming'])) {
      return ExpenseCategory.entertainment;
    }
    return ExpenseCategory.others;
  }

  static bool _matches(String value, List<String> keywords) =>
      keywords.any((k) => value.contains(k));

  static ExpenseCategory fromStorageValue(String value) {
    return ExpenseCategory.values.firstWhere(
      (c) => c.name == value,
      orElse: () => ExpenseCategory.others,
    );
  }
}

/// The Nocturne category palette. Keep this mapping independent of the
/// Material color scheme so categories retain their meaning in either theme.
Color categoryColor(ExpenseCategory category) {
  switch (category) {
    case ExpenseCategory.food:
      return const Color(0xFFF97316);
    case ExpenseCategory.shopping:
      return const Color(0xFFA855F7);
    case ExpenseCategory.travel:
      return const Color(0xFF0EA5E9);
    case ExpenseCategory.utilities:
      return const Color(0xFFEAB308);
    case ExpenseCategory.entertainment:
      return const Color(0xFFEC4899);
    case ExpenseCategory.others:
      return const Color(0xFF64748B);
  }
}
