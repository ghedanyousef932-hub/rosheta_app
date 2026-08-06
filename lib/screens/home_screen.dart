import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import '../data/payment_service.dart';
import '../state/cart_cubit.dart';
import '../state/favorites_cubit.dart';
import '../widgets/product_card.dart';
import '../widgets/section_header.dart';
import 'branches_screen.dart';
import 'catalog_screen.dart';
import 'drug_encyclopedia_screen.dart';
import 'product_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          const _Header(),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                const _OfferCarousel(),
                BlocBuilder<CartCubit, CartState>(
                  builder: (context, state) {
                    if (!state.loaded || state.savings <= 0) {
                      return const SizedBox.shrink();
                    }
                    return _SavingsBanner(
                      amount: state.savings,
                      subtotal: state.subtotal,
                    );
                  },
                ),
                _ProductOfTheDay(
                  onTap: (p) => _openProduct(context, p),
                ),
                const _DrugGuideBanner(),
                const SectionHeader(
                  title: 'الأكثر مبيعًا',
                  subtitle: 'اختيارات عملاء روشتة',
                  emoji: '🔥',
                ),
                _ProductStrip(products: Catalog.bestSellers),
                const SectionHeader(
                  title: 'الأقسام',
                  subtitle: 'كل اللي محتاجه من صيدليتك',
                  emoji: '🗂️',
                ),
                const _CategoriesGrid(),
                const SectionHeader(
                  title: 'عروض اليوم',
                  subtitle: 'خصومات لفترة محدودة',
                  emoji: '🏷️',
                ),
                _ProductStrip(products: Catalog.offers),
                const _HealthTip(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openProduct(BuildContext context, Product product) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ProductScreen(product: product)),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      backgroundColor: AppColors.primary,
      surfaceTintColor: Colors.transparent,
      expandedHeight: 208,
      collapsedHeight: 64,
      titleSpacing: 12,
      title: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: _SearchField(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, AppColors.primaryDark],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      _LogoMark(),
                      SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'روشتة',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'صيدليتك في جيبك',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Row(
                    children: [
                      _QuickAction(emoji: '🛵', label: 'اطلب دواء', color: 0x33FFFFFF),
                      SizedBox(width: 10),
                      _QuickAction(emoji: '📷', label: 'صوّر الروشتة', color: 0x33FFFFFF),
                      SizedBox(width: 10),
                      _QuickAction(emoji: '💬', label: 'كلم الصيدلي', color: 0x33FFFFFF),
                      SizedBox(width: 10),
                      _QuickAction(emoji: '📍', label: 'الفروع', color: 0x33FFFFFF),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LogoMark extends StatelessWidget {
  const _LogoMark();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.asset(
        'assets/icon/app_icon.png',
        width: 48,
        height: 48,
        fit: BoxFit.cover,
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CatalogScreen()),
        ),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: const Row(
            children: [
              Icon(Icons.search_rounded, color: AppColors.textMuted),
              SizedBox(width: 10),
              Text(
                'ابحث عن دواء، مكمل، مستحضر…',
                style: TextStyle(fontSize: 14, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.emoji,
    required this.label,
    required this.color,
  });

  final String emoji;
  final String label;
  final int color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Color(color),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: () {
            if (label == 'صوّر الروشتة') {
              _prescriptionSheet(context);
            } else if (label == 'كلم الصيدلي') {
              PaymentService.openWhatsAppText(
                'أهلاً بك، عندي استفسار صيدلي 🧑‍⚕️',
              );
            } else if (label == 'الفروع') {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const BranchesScreen()),
              );
            } else {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CatalogScreen()),
              );
            }
          },
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            child: Column(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 20)),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _prescriptionSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('📷', style: TextStyle(fontSize: 44)),
              const SizedBox(height: 12),
              const Text(
                'صوّر الروشتة وابعتها',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              const Text(
                'التقط صورة للروشتة الطبية وأرسلها على واتساب\nوهنحضّر طلبك ونوصله لباب البيت',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary, height: 1.5),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  PaymentService.openWhatsAppText(
                    'أهلاً، عايز أبعث لكم صورة روشتة للطلب 📷',
                  );
                },
                icon: const Icon(Icons.camera_alt_rounded),
                label: const Text('افتح واتساب'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OfferCarousel extends StatelessWidget {
  const _OfferCarousel();

  @override
  Widget build(BuildContext context) {
    final offers = Catalog.offers;
    final top = offers
        .where((o) => o.discountPercent >= 15)
        .toList()
      ..sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
    final slides = top.length >= 2 ? top.take(2).toList() : (offers.isNotEmpty ? [offers.first] : const <Product>[]);
    if (slides.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: slides.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final p = slides[i];
          return SizedBox(
            width: 300,
            child: _OfferCard(product: p),
          );
        },
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.accent, Color(0xFFF97700)],
          ),
        ),
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => ProductScreen(product: product)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'خصم ${product.discountPercent}%',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: AppColors.accent,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${fmtPrice(product.price)} ج بدلاً من ${fmtPrice(product.oldPrice!)} ج',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(product.emoji, style: const TextStyle(fontSize: 54)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SavingsBanner extends StatelessWidget {
  const _SavingsBanner({required this.amount, required this.subtotal});

  final double amount;
  final double subtotal;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.accentLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Text('💰', style: TextStyle(fontSize: 22)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'وفّرت ${fmtPrice(amount)} ج في طلبك الحالي',
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Text(
              'إجمالي ${fmtPrice(subtotal)} ج',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductOfTheDay extends StatelessWidget {
  const _ProductOfTheDay({required this.onTap});

  final ValueChanged<Product> onTap;

  @override
  Widget build(BuildContext context) {
    if (Catalog.products.isEmpty) return const SizedBox.shrink();
    final day = DateTime.now().dayOfYear;
    final pick = Catalog.products[day % Catalog.products.length];
    final category = Catalog.categoryById(pick.categoryId);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Material(
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(category.colorValue),
                Color(category.colorValue).withValues(alpha: 0.55),
              ],
            ),
          ),
          child: InkWell(
            onTap: () => onTap(pick),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Text(pick.emoji, style: const TextStyle(fontSize: 40)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '⭐ ترشيح اليوم',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          pick.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              '${fmtPrice(pick.price)} ج',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_back_ios_rounded, size: 14),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DrugGuideBanner extends StatelessWidget {
  const _DrugGuideBanner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Material(
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const DrugEncyclopediaScreen()),
          ),
          child: Ink(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.rx, Color(0xFF9D4EDD)],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text('💊', style: TextStyle(fontSize: 24)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'دليل الأدوية',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 8),
                            Text(
                              '🇺🇸 FDA',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 3),
                        Text(
                          'ابحث في بيانات أدوية حقيقية موثقة من openFDA\nالمواد الفعالة، الشركة المصنعة، وتصنيف الوصفة',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white70,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_back_ios_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductStrip extends StatelessWidget {
  const _ProductStrip({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 232,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final product = products[i];
          return BlocBuilder<FavoritesCubit, FavoritesState>(
            builder: (context, fav) {
              return BlocBuilder<CartCubit, CartState>(
                builder: (context, cart) {
                  return ProductCard(
                    product: product,
                    width: 168,
                    isFavorite: fav.contains(product.id),
                    qty: cart.byId(product.id)?.qty ?? 0,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProductScreen(product: product),
                      ),
                    ),
                    onFavorite: () =>
                        context.read<FavoritesCubit>().toggle(product.id),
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

class _CategoriesGrid extends StatelessWidget {
  const _CategoriesGrid();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 104,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: Catalog.categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final c = Catalog.categories[i];
          return Material(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CatalogScreen(initialCategoryId: c.id),
                ),
              ),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: 96,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Color(c.colorValue),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(c.emoji, style: const TextStyle(fontSize: 22)),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        c.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HealthTip extends StatelessWidget {
  const _HealthTip();

  static const tips = [
    'اشرب من 8 إلى 10 أكواب ماء يوميًا لتحافظ على ترطيب جسمك 💧',
    'أفضل وقت للفيتامينات الدهنية (أوميجا 3، فيتامين د) هو بعد الأكل 🍽️',
    'لا تكسر أقراص الكبسولات إلا إذا كتب طبيبك ذلك صراحةً 💊',
    'احفظ الأدوية بعيدًا عن الحرارة والرطوبة وبعيدًا عن متناول الأطفال 🔒',
    'ممارسة 30 دقيقة مشي يوميًا تقوي قلبك وتحسّن مزاجك 🚶',
    'تجنب تناول المضادات الحيوية إلا بوصفة طبية — مناعة صحية أهم ⚠️',
  ];

  @override
  Widget build(BuildContext context) {
    final tip = tips[DateTime.now().dayOfYear % tips.length];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('💡', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'نصيحة اليوم',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tip,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textPrimary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension _DayOfYear on DateTime {
  int get dayOfYear {
    final start = DateTime(year);
    return difference(start).inDays;
  }
}
