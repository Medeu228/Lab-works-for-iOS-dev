import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/cart/cart_bloc.dart';
import '../bloc/cart/cart_state.dart';
import '../screens/cart_screen.dart';

/// Cart icon with a live Badge. Used on BOTH Catalog and Cart screens:
/// each one has its own BlocBuilder listening to the same CartBloc,
/// so both counters always show the same number.
class CartBadgeButton extends StatelessWidget {
  const CartBadgeButton({super.key, this.openCartOnTap = true});

  final bool openCartOnTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      // rebuild only when the number changes, not on every state
      buildWhen: (previous, current) => previous.count != current.count,
      builder: (context, state) {
        final icon = Badge(
          isLabelVisible: state.count > 0,
          label: Text('${state.count}'),
          child: const Icon(Icons.shopping_cart_outlined),
        );

        if (!openCartOnTap) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: icon,
          );
        }
        return IconButton(
          tooltip: 'Cart',
          icon: icon,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const CartScreen()),
          ),
        );
      },
    );
  }
}
