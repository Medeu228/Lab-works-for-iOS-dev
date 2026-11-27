import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/cart_item.dart';
import 'cart_event.dart';
import 'cart_state.dart';

/// Bloc = events in -> states out.
/// Every event type has its own handler registered with on<Event>().
class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(const CartState.empty()) {
    on<AddProductEvent>(_onAddProduct);
    on<RemoveProductEvent>(_onRemoveProduct);
    on<ClearCartEvent>(_onClearCart);
  }

  void _onAddProduct(AddProductEvent event, Emitter<CartState> emit) {
    final items = [...state.items]; // copy, never mutate the old state
    final index = items.indexWhere((i) => i.product.id == event.product.id);

    if (index == -1) {
      items.add(CartItem(product: event.product));
    } else {
      items[index] = items[index].copyWith(quantity: items[index].quantity + 1);
    }
    emit(CartState.fromItems(items));
  }

  void _onRemoveProduct(RemoveProductEvent event, Emitter<CartState> emit) {
    final items = state.items
        .where((i) => i.product.id != event.productId)
        .toList();
    emit(CartState.fromItems(items));
  }

  void _onClearCart(ClearCartEvent event, Emitter<CartState> emit) {
    emit(const CartState.empty());
  }
}
