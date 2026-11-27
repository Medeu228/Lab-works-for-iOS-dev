import 'package:equatable/equatable.dart';

import '../../models/cart_item.dart';

/// Immutable snapshot of the cart. A change = a NEW CartState object.
class CartState extends Equatable {
  final List<CartItem> items;
  final int totalPrice; // sum of price * quantity
  final int count; // total number of units -> AppBar badge

  const CartState({
    required this.items,
    required this.totalPrice,
    required this.count,
  });

  const CartState.empty() : items = const [], totalPrice = 0, count = 0;

  /// Builds a state from items and calculates totalPrice + count once.
  factory CartState.fromItems(List<CartItem> items) {
    var total = 0;
    var units = 0;
    for (final item in items) {
      total += item.lineTotal;
      units += item.quantity;
    }
    return CartState(
      items: List.unmodifiable(items),
      totalPrice: total,
      count: units,
    );
  }

  /// How many units of one product are in the cart (0 if none).
  int quantityOf(int productId) {
    for (final item in items) {
      if (item.product.id == productId) return item.quantity;
    }
    return 0;
  }

  @override
  List<Object?> get props => [items, totalPrice, count];
}
