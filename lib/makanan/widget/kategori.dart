import 'package:flutter/material.dart';

class CategorySelector extends StatelessWidget {
  const CategorySelector({
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
    super.key,
  });

  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SegmentedButton<String>(
        segments: [
          for (final category in categories)
            ButtonSegment<String>(
              value: category,
              label: Text(category),
              icon: Icon(_iconFor(category)),
            ),
        ],
        selected: {selectedCategory},
        showSelectedIcon: false,
        onSelectionChanged: (selection) => onSelected(selection.first),
      ),
    );
  }

  IconData _iconFor(String category) {
    return switch (category) {
      'Beef' => Icons.lunch_dining_outlined,
      'Chicken' => Icons.set_meal_outlined,
      'Pork' => Icons.dinner_dining_outlined,
      _ => Icons.restaurant_outlined,
    };
  }
}
