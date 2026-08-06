import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../data/payment_service.dart';
import '../state/orders_cubit.dart';
import 'branches_screen.dart';
import 'drug_encyclopedia_screen.dart';
import 'favorites_screen.dart';
import 'orders_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('حسابي')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          BlocBuilder<ProfileCubit, UserProfile>(
            builder: (context, profile) {
              final hasData = profile.name.isNotEmpty || profile.phone.isNotEmpty;
              return Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, AppColors.primaryDark],
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Text('🧑‍⚕️', style: TextStyle(fontSize: 30)),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hasData ? profile.name : 'مرحبًا بيك في روشتة',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            profile.phone.isEmpty
                                ? 'سجّل بياناتك لتوصيل أسرع'
                                : profile.phone,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'تعديل البيانات',
                      onPressed: () => _editProfile(context, profile),
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 18),
          _Tile(
            emoji: '🧾',
            title: 'طلباتي',
            subtitle: 'تابع طلباتك وأعد طلبها',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const OrdersScreen()),
            ),
          ),
          _Tile(
            emoji: '🤍',
            title: 'المفضلة',
            subtitle: 'منتجاتك المحفوظة',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const FavoritesScreen()),
            ),
          ),
          _Tile(
            emoji: '💊',
            title: 'دليل الأدوية',
            subtitle: 'بيانات أدوية موثقة من openFDA',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const DrugEncyclopediaScreen()),
            ),
          ),
          _Tile(
            emoji: '📍',
            title: 'فروعنا',
            subtitle: 'كل الفروع تعمل 24 ساعة',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const BranchesScreen()),
            ),
          ),
          _Tile(
            emoji: '💳',
            title: 'طرق الدفع',
            subtitle: 'فودافون كاش وبطاقات بنكية',
            onTap: () => _paymentInfo(context),
          ),
          _Tile(
            emoji: '💬',
            title: 'كلم الصيدلي',
            subtitle: 'استشارة صيدلية فورية',
            onTap: () => PaymentService.openWhatsAppText(
              'أهلاً، عندي استفسار صيدلي 🧑‍⚕️',
            ),
          ),
          _Tile(
            emoji: 'ℹ️',
            title: 'عن التطبيق',
            subtitle: 'نسخة 1.0.0',
            onTap: () => _about(context),
          ),
        ],
      ),
    );
  }

  void _editProfile(BuildContext context, UserProfile profile) {
    final name = TextEditingController(text: profile.name);
    final phone = TextEditingController(text: profile.phone);
    final address = TextEditingController(text: profile.address);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            const Text(
              'بياناتي',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'الاسم'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'رقم الموبايل'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: address,
              decoration: const InputDecoration(labelText: 'العنوان'),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  context.read<ProfileCubit>().update(
                        name: name.text.trim(),
                        phone: phone.text.trim(),
                        address: address.text.trim(),
                      );
                  Navigator.of(context).pop();
                },
                child: const Text('حفظ'),
              ),
            ),
            ],
          ),
        ),
      ),
    );
  }

  void _paymentInfo(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '💳 طرق الدفع',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            const Text(
              'اطلب وشوف طريقة الدفع اللي تناسبك:',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 14),
            const _PayRow(
              emoji: '💵',
              title: 'الدفع عند الاستلام',
              subtitle: 'كاش عند وصول طلبك',
            ),
            _PayRow(
              emoji: '📱',
              title: 'فودافون كاش',
              subtitle: AppConfig.vodafoneCashNumber,
            ),
            const _PayRow(emoji: '💳', title: 'بطاقة بنكية', subtitle: 'فيزا / ماستركارد'),
            const SizedBox(height: 6),
            const Text(
              'ملاحظة: البطاقات بتشغّل حاليًا ببوابة تجريبية للعرض — ربط بوابة الدفع الحقيقية بيتم من فريق التطوير.',
              style: TextStyle(fontSize: 11.5, color: AppColors.textMuted, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  void _about(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('💊 روشتة'),
        content: const Text(
          'تطبيق صيدلية روشتة — اطلب أدوية ومكملات ومستحضرات عناية وأجهزة طبية في دقائق، مع توصيل سريع وطرق دفع متعددة.\n\nالإصدار 1.0.0',
          style: TextStyle(fontSize: 13.5, height: 1.6),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('تمام'),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PayRow extends StatelessWidget {
  const _PayRow({required this.emoji, required this.title, required this.subtitle});

  final String emoji;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
