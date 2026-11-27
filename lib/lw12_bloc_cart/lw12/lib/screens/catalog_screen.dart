import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth/auth_cubit.dart';
import '../bloc/auth/auth_state.dart';
import '../bloc/cart/cart_bloc.dart';
import '../bloc/cart/cart_event.dart';
import '../data/catalog_data.dart';
import '../widgets/cart_badge_button.dart';
import '../widgets/product_tile.dart';
import 'login_screen.dart';

/// Screen 2: product list. "Add" dispatches AddProductEvent.
class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  void _logout(BuildContext context) {
    context.read<CartBloc>().add(const ClearCartEvent());
    context.read<AuthCubit>().logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (route) => false, // remove every old route
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthCubit>().state;
    final username = auth is AuthSuccess ? auth.username : 'Guest';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Catalog'),
            Text(
              'Hi, $username',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
        actions: [
          const CartBadgeButton(), // live counter (BlocBuilder inside)
          IconButton(
            tooltip: 'Logout',
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: catalogProducts.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final product = catalogProducts[index];
          return ProductTile(
            product: product,
            onAdd: () {
              context.read<CartBloc>().add(AddProductEvent(product));
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text('${product.name} added to cart'),
                    behavior: SnackBarBehavior.floating,
                    duration: const Duration(milliseconds: 900),
                  ),
                );
            },
          );
        },
      ),
    );
  }
}
