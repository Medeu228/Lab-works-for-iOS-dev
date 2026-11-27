import 'package:equatable/equatable.dart';

import '../../models/product.dart';

/// Events = "what happened" messages the UI sends to CartBloc via add().
sealed class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

/// "Add" button in the catalog.
class AddProductEvent extends CartEvent {
  final Product product;

  const AddProductEvent(this.product);

  @override
  List<Object?> get props => [product];
}

/// Trash button in the cart (removes the whole line).
class RemoveProductEvent extends CartEvent {
  final int productId;

  const RemoveProductEvent(this.productId);

  @override
  List<Object?> get props => [productId];
}

/// "Clear All" button (and logout).
class ClearCartEvent extends CartEvent {
  const ClearCartEvent();
}
