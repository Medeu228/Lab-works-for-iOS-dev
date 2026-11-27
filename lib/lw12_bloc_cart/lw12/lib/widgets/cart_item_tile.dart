import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../utils/formatters.dart';
import 'product_avatar.dart';

/// Cart row: name, "2 × 6 990 ₸", line total, remove button.
class CartItemTile extends StatelessWidget {
  const CartItemTile({super.key, required this.item, required this.onRemove});

  final CartItem item;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: ProductAvatar(category: item.product.category),
      title: Text(item.product.name),
      subtitle: Text('${item.quantity} × ${formatPrice(item.product.price)}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            formatPrice(item.lineTotal),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          IconButton(
            tooltip: 'Remove',
            onPressed: onRemove,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}
