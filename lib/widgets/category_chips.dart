import 'package:flutter/material.dart';
import '../models/category.dart';

class CategoryChips extends StatelessWidget {
  final List<Category> categories;
  final String selectedId;
  final Function(String) onSelected;

  const CategoryChips({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: categories.map((c) {
          final isSelected = c.id == selectedId;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(c.name),
              avatar: Icon(c.icon, size: 18),
              selected: isSelected,
              onSelected: (_) => onSelected(c.id),
            ),
          );
        }).toList(),
      ),
    );
  }
}
