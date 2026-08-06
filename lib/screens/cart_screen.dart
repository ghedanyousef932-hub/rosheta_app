import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/constants.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import '../state/cart_cubit.dart';
import '../widgets/empty_state.dart';
import '../widgets/qty_stepper.dart';
import 'catalog_screen.dart';
import 'checkout_screen.dart';
import 'product_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('سلة التسوق'),
        actions: [
          BlocBuilder<CartCubit, CartState>(
            builder: (context, state) {
              if (state.items.isEmpty) return const SizedBox.shrink();
              return IconButton(
                tooltip: 'مسح السلة',
                onPressed: () => _confirmClear(context),
                icon: const Icon(Icons.delete_sweep_outlined),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          if (!state.loaded) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.items.isEmpty) {
            return EmptyState(
              emoji: '🛒',
              title: 'سلتك فاضية',
              subtitle: 'ضيف منتجات من الأقسام أو العروض وهتلاقيها هنا',
              action: FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CatalogScreen()),
                ),
                child: const Text('تصفح المنتجات'),
              ),
            );
          }
          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.items.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return _FreeDeliveryBar(state: state);
                    }
                    final item = state.items[i - 1];
                    return _CartTile(item: item);
                  },
                ),
              ),
              _SummaryBar(state: state),
            ],
          );
        },
      ),
    );
  }

  void _confirmClear(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('مسح السلة؟'),
        content: const Text('هتتفضى كل المنتجات من سلتك'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              Navigator.of(context).pop();
              context.read<CartCubit>().clear();
            },
            child: const Text('مسح'),
          ),
        ],
      ),
    );
  }
}

class _FreeDeliveryBar extends StatelessWidget {
  const _FreeDeliveryBar({required this.state});

  final CartState state;

  @override
  Widget build(BuildContext context) {
    final progress = state.freeDelivery
        ? 1.0
        : (state.subtotal / AppConfig.freeDeliveryAbove).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🚚', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  state.freeDelivery
                      ? 'مبروك! التوصيل مجاني 🎉'
                      : 'أضف ${fmtPrice(state.remainingForFreeDelivery)} ج واحصل على توصيل مجاني',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppColors.primary.withValues(alpha: 0.15),
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final product = Catalog.productById(item.productId);
    final category = Catalog.categoryById(product.categoryId);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => ProductScreen(product: product)),
            ),
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Color(category.colorValue),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(item.emoji, style: const TextStyle(fontSize: 32)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                if (item.isRx)
                  const Text(
                    'يتطلب روشتة',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.rx,
                    ),
                  ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '${fmtPrice(item.price)} ج',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                    const Spacer(),
                    QtyStepper(
                      compact: true,
                      qty: item.qty,
                      onIncrement: () =>
                          context.read<CartCubit>().increment(item.productId),
                      onDecrement: () =>
                          context.read<CartCubit>().decrement(item.productId),
                    ),
                    const SizedBox(width: 10),
                    IconButton(
                      tooltip: 'حذف',
                      onPressed: () =>
                          context.read<CartCubit>().remove(item.productId),
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 20,
                        color: AppColors.danger,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryBar extends StatelessWidget {
  const _SummaryBar({required this.state});

  final CartState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 14, 16, 14 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border(
          top: BorderSide(color: AppColors.border.withValues(alpha: 0.7)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _row('المجموع', state.subtotal),
            _row(
              'التوصيل',
              state.deliveryFee,
              freeLabel: state.freeDelivery ? 'مجاني 🎉' : null,
            ),
            if (state.savings > 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    const Text(
                      'وفّرت',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${fmtPrice(state.savings)} ج 🎉',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                ),
              ),
            const Divider(height: 18),
            _row('الإجمالي', state.total, bold: true),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CheckoutScreen()),
                ),
                icon: const Icon(Icons.lock_outline_rounded, size: 18),
                label: const Text('متابعة الدفع'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, double value,
      {bool bold = false, String? freeLabel}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: freeLabel != null ? AppColors.textMuted : AppColors.textSecondary,
            ),
          ),
          const Spacer(),
          Text(
            freeLabel ?? '${fmtPrice(value)} ج',
            style: TextStyle(
              fontSize: bold ? 18 : 13.5,
              fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
              color: freeLabel != null
                  ? AppColors.primary
                  : bold
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
