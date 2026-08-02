import 'package:flutter/material.dart';
import 'package:expense_tracker/core/constants/app_categories.dart';

IconData categoryIcon(ExpenseCategory category) {
  switch (category) {
    case ExpenseCategory.food:
      return Icons.restaurant;
    case ExpenseCategory.shopping:
      return Icons.shopping_bag_outlined;
    case ExpenseCategory.travel:
      return Icons.flight_takeoff;
    case ExpenseCategory.utilities:
      return Icons.bolt;
    case ExpenseCategory.entertainment:
      return Icons.movie_outlined;
    case ExpenseCategory.others:
      return Icons.category_outlined;
  }
}

class CategoryChip extends StatelessWidget {
  final ExpenseCategory category;
  final bool selected;
  final VoidCallback? onTap;

  const CategoryChip(
      {super.key, required this.category, this.selected = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = categoryColor(category);
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.15) : scheme.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? color : scheme.outline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(categoryIcon(category), size: 16, color: color),
            const SizedBox(width: 6),
            Text(category.label,
                style: TextStyle(
                    color: selected ? color : scheme.onSurface,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
