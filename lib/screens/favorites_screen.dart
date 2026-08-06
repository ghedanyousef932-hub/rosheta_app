import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/catalog.dart';
import '../data/models.dart';
import '../state/cart_cubit.dart';
import '../state/favorites_cubit.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_card.dart';
import 'product_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المفضلة')),
      body: BlocBuilder<FavoritesCubit, FavoritesState>(
        builder: (context, fav) {
          if (!fav.loaded) {
            return const Center(child: CircularProgressIndicator());
          }
          final products = fav.ids
              .map((id) => Catalog.products.where((p) => p.id == id).firstOrNull)
              .whereType<Product>()
              .toList();
          if (products.isEmpty) {
            return const EmptyState(
              emoji: '🤍',
              title: 'المفضلة فاضية',
              subtitle: 'اضغط على القلب في أي منتج عشان تحفظه هنا',
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.68,
            ),
            itemCount: products.length,
            itemBuilder: (context, i) {
              final product = products[i];
              return BlocBuilder<CartCubit, CartState>(
                builder: (context, cart) {
                  return ProductCard(
                    product: product,
                    isFavorite: true,
                    qty: cart.byId(product.id)?.qty ?? 0,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProductScreen(product: product),
                      ),
                    ),
                    onFavorite: () =>
                        context.read<FavoritesCubit>().remove(product.id),
                    onAdd: () => context.read<CartCubit>().add(product),
                    onIncrement: () =>
                        context.read<CartCubit>().increment(product.id),
                    onDecrement: () =>
                        context.read<CartCubit>().decrement(product.id),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
