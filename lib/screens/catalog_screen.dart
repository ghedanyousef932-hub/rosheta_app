import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/theme.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import '../state/cart_cubit.dart';
import '../state/favorites_cubit.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_card.dart';
import 'product_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, this.initialCategoryId, this.initialQuery});

  final String? initialCategoryId;
  final String? initialQuery;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late String _categoryId;
  String _query = '';
  int _sortIndex = 0;
  final _controller = TextEditingController();

  static const _sortLabels = ['الأكثر صلة', 'السعر: من الأقل', 'السعر: من الأعلى', 'أعلى خصم'];

  @override
  void initState() {
    super.initState();
    _categoryId = widget.initialCategoryId ?? 'all';
    _query = widget.initialQuery ?? '';
    _controller.text = _query;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Product> _visible() {
    List<Product> list;
    if (_categoryId == 'all') {
      list = Catalog.search(_query);
    } else {
      list = Catalog.productsByCategory(_categoryId)
          .where((p) =>
              _query.isEmpty ||
              p.name.toLowerCase().contains(_query.toLowerCase()) ||
              p.tags.any((t) => t.contains(_query.toLowerCase())))
          .toList();
    }
    switch (_sortIndex) {
      case 1:
        list.sort((a, b) => a.price.compareTo(b.price));
      case 2:
        list.sort((a, b) => b.price.compareTo(a.price));
      case 3:
        list.sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible();

    return Scaffold(
      appBar: AppBar(title: const Text('الأقسام والمنتجات')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _controller,
              onChanged: (v) => setState(() => _query = v.trim()),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'ابحث عن منتج…',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: Catalog.categories.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final id = i == 0 ? 'all' : Catalog.categories[i - 1].id;
                final label = i == 0 ? 'الكل' : Catalog.categories[i - 1].name;
                final selected = _categoryId == id;
                return ChoiceChip(
                  label: Text(label),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _categoryId = id),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              children: [
                Text(
                  '${visible.length} منتج',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
                const Spacer(),
                PopupMenuButton<int>(
                  initialValue: _sortIndex,
                  onSelected: (v) => setState(() => _sortIndex = v),
                  itemBuilder: (context) => [
                    for (var i = 0; i < _sortLabels.length; i++)
                      PopupMenuItem(value: i, child: Text(_sortLabels[i])),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.swap_vert_rounded, size: 18, color: AppColors.primary),
                        SizedBox(width: 6),
                        Text(
                          'ترتيب',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? EmptyState(
                    emoji: '🔍',
                    title: 'مفيش نتائج',
                    subtitle: 'جرب كلمة بحث تانية أو اختار قسم مختلف',
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.68,
                    ),
                    itemCount: visible.length,
                    itemBuilder: (context, i) {
                      final product = visible[i];
                      return BlocBuilder<FavoritesCubit, FavoritesState>(
                        builder: (context, fav) {
                          return BlocBuilder<CartCubit, CartState>(
                            builder: (context, cart) {
                              return ProductCard(
                                product: product,
                                isFavorite: fav.contains(product.id),
                                qty: cart.byId(product.id)?.qty ?? 0,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ProductScreen(product: product),
                                  ),
                                ),
                                onFavorite: () => context
                                    .read<FavoritesCubit>()
                                    .toggle(product.id),
                                onAdd: () =>
                                    context.read<CartCubit>().add(product),
                                onIncrement: () => context
                                    .read<CartCubit>()
                                    .increment(product.id),
                                onDecrement: () => context
                                    .read<CartCubit>()
                                    .decrement(product.id),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
