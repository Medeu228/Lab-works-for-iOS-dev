import 'package:flutter/material.dart';

/// Round icon picked by product category.
class ProductAvatar extends StatelessWidget {
  const ProductAvatar({super.key, required this.category});

  final String category;

  IconData get _icon => switch (category) {
    'Clothing' => Icons.checkroom,
    'Accessories' => Icons.backpack_outlined,
    'Stationery' => Icons.edit_note,
    _ => Icons.shopping_bag_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: 24,
      backgroundColor: scheme.primaryContainer,
      foregroundColor: scheme.onPrimaryContainer,
      child: Icon(_icon),
    );
  }
}
