import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/cart/cart_bloc.dart';
import '../models/product.dart';
import '../utils/formatters.dart';
import 'product_avatar.dart';

/// Catalog row: icon, name, category · price, "In cart: N", Add button.
class ProductTile extends StatelessWidget {
  const ProductTile({super.key, required this.product, required this.onAdd});

  final Product product;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    // context.select = rebuild this row only when ITS quantity changes
    final inCart = context.select(
      (CartBloc bloc) => bloc.state.quantityOf(product.id),
    );

    return ListTile(
      leading: ProductAvatar(category: product.category),
      title: Text(product.name),
      subtitle: Text(
        '${product.category} · ${formatPrice(product.price)}'
        '${inCart > 0 ? '\nIn cart: $inCart' : ''}',
      ),
      isThreeLine: inCart > 0,
      trailing: FilledButton.tonalIcon(
        onPressed: onAdd,
        icon: const Icon(Icons.add_shopping_cart, size: 18),
        label: const Text('Add'),
      ),
    );
  }
}
