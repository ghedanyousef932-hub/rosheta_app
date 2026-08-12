import 'dart:io' as io;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../core/constants.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../data/payment_service.dart';
import '../state/cart_cubit.dart';
import '../state/orders_cubit.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _notes = TextEditingController();
  final _imagePicker = ImagePicker();

  String _method = PaymentMethod.whatsapp;
  String? _prescriptionPath;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileCubit>().state;
    _name.text = profile.name;
    _phone.text = profile.phone;
    _address.text = profile.address;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickPrescription() async {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined, color: AppColors.primary),
              title: const Text('التقاط صورة'),
              onTap: () => _fromSource(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: AppColors.primary),
              title: const Text('اختيار من المعرض'),
              onTap: () => _fromSource(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _fromSource(ImageSource source) async {
    Navigator.of(context).pop();
    try {
      final file = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (file != null && mounted) {
        setState(() => _prescriptionPath = file.path);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ما قدرناش نفتح الكاميرا أو المعرض')),
      );
    }
  }

  String? _validate() {
    if (_name.text.trim().length < 3) return 'اكتب اسمك بالكامل';
    if (!RegExp(r'^01\d{9}$').hasMatch(_phone.text.trim())) {
      return 'اكتب رقم موبايل مصري صحيح (11 رقم)';
    }
    if (_address.text.trim().length < 8) return 'اكتب عنوان توصيل كامل';
    final cart = context.read<CartCubit>().state;
    final hasRx = cart.items.any((i) => i.requiresRx);
    if (hasRx && _prescriptionPath == null) {
      return 'السلة فيها منتجات تصرف بوصفة — ارفع صورة الروشتة أولًا';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final error = _validate();
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('⚠️ $error')),
      );
      return;
    }

    setState(() => _submitting = true);
    final cart = context.read<CartCubit>().state;
    final ordersCubit = context.read<OrdersCubit>();
    final cartCubit = context.read<CartCubit>();
    final profileCubit = context.read<ProfileCubit>();
    // نقطة تثبيت شيت المشاركة (iPad/تابلت) — تُلتقط قبل أي await.
    final box = context.findRenderObject() as RenderBox?;
    final shareOrigin =
        box != null ? box.localToGlobal(Offset.zero) & box.size : null;

    try {
      final ref = _method == PaymentMethod.vodafone
          ? PaymentService.generatePaymentRef()
          : null;
      final order = _buildOrder(_method, ref, cart.items);
      await ordersCubit.addOrder(order);
      await cartCubit.clear();
      await profileCubit.update(
        name: order.name,
        phone: order.phone,
        address: order.address,
      );

      // توصيل الطلب للصيدلية: واتساب دائمًا، ومع صورة الروشتة عند وجودها.
      final sent = await PaymentService.sendOrderToPharmacist(
        order,
        prescriptionPath: _prescriptionPath,
        sharePositionOrigin: shareOrigin,
      );
      if (!mounted) return;
      _goToSuccess(order, sent: sent);
    } catch (_) {
      setState(() => _submitting = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('حصل خطأ، حاول تاني')),
      );
    }
  }

  Order _buildOrder(String method, String? ref, List<CartItem> items) {
    return Order(
      id: 'R${DateTime.now().millisecondsSinceEpoch}',
      createdAt: DateTime.now(),
      items: items,
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      address: _address.text.trim(),
      notes: _notes.text.trim(),
      paymentMethod: method,
      status: OrderStatus.pending,
      hasPrescription: _prescriptionPath != null,
      paymentRef: ref,
    );
  }

  void _goToSuccess(Order order, {bool sent = true}) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => OrderSuccessScreen(order: order, sent: sent),
      ),
    );
  }

  void _cardComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('الدفع بالبطاقة سيُتاح قريبًا — استخدم واتساب أو فودافون كاش'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartCubit>().state;

    return Scaffold(
      appBar: AppBar(title: const Text('إتمام الطلب')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionTitle('بيانات التوصيل', Icons.local_shipping_outlined),
          const SizedBox(height: 10),
          TextField(
            controller: _name,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'الاسم بالكامل',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'رقم الموبايل',
              prefixIcon: Icon(Icons.phone_outlined),
              hintText: '01xxxxxxxxx',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _address,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'عنوان التوصيل',
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _notes,
            maxLines: 2,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'ملاحظات (اختياري)',
              prefixIcon: Icon(Icons.notes_rounded),
            ),
          ),
          const SizedBox(height: 20),
          _sectionTitle('الروشتة الطبية', Icons.description_outlined),
          const SizedBox(height: 10),
          _PrescriptionCard(
            path: _prescriptionPath,
            onPick: _pickPrescription,
            onRemove: () => setState(() => _prescriptionPath = null),
            required: cart.items.any((i) => i.requiresRx),
          ),
          const SizedBox(height: 20),
          _sectionTitle('طريقة الدفع', Icons.payments_outlined),
          const SizedBox(height: 10),
          _PaymentMethodTile(
            method: PaymentMethod.whatsapp,
            selected: _method == PaymentMethod.whatsapp,
            title: 'الطلب عبر واتساب',
            subtitle: 'نرسل تفاصيل طلبك على واتساب والدفع عند الاستلام',
            onTap: () => setState(() => _method = PaymentMethod.whatsapp),
          ),
          const SizedBox(height: 8),
          _PaymentMethodTile(
            method: PaymentMethod.vodafone,
            selected: _method == PaymentMethod.vodafone,
            title: 'فودافون كاش',
            subtitle: 'تحويل على فودافون كاش والدفع مقدم',
            onTap: () => setState(() => _method = PaymentMethod.vodafone),
          ),
          const SizedBox(height: 8),
          _PaymentMethodTile(
            method: PaymentMethod.card,
            selected: false,
            enabled: false,
            badge: 'قريبًا',
            title: 'بطاقة بنكية',
            subtitle: 'الدفع الفوري بالبطاقة',
            onTap: _cardComingSoon,
          ),
          const SizedBox(height: 20),
          _OrderSummary(cart: cart),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            child: _submitting
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : const Text('تأكيد الطلب'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _PrescriptionCard extends StatelessWidget {
  const _PrescriptionCard({
    required this.path,
    required this.onPick,
    required this.onRemove,
    required this.required,
  });

  final String? path;
  final VoidCallback onPick;
  final VoidCallback onRemove;
  final bool required;

  @override
  Widget build(BuildContext context) {
    if (path != null) {
      return Container(
        height: 130,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primary, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.file(
              io.File(path!),
              fit: BoxFit.cover,
            ),
            Positioned(
              top: 6,
              left: 6,
              child: IconButton.filled(
                style: IconButton.styleFrom(backgroundColor: AppColors.danger),
                tooltip: 'حذف الصورة',
                onPressed: onRemove,
                icon: const Icon(Icons.close_rounded, size: 18),
              ),
            ),
          ],
        ),
      );
    }

    return InkWell(
      onTap: onPick,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: required ? AppColors.accent : AppColors.border,
            width: required ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            const Text('📷', style: TextStyle(fontSize: 30)),
            const SizedBox(height: 8),
            Text(
              required
                  ? 'السلة تحتاج روشتة طبية — ارفع صورة الروشتة'
                  : 'ارفع صورة الروشتة (اختياري)',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: required ? AppColors.accent : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'تصوير أو من المعرض',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  const _PaymentMethodTile({
    required this.method,
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.enabled = true,
    this.badge,
  });

  final String method;
  final bool selected;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool enabled;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.6,
      child: Material(
        color: selected ? AppColors.primaryLight : AppColors.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
                width: selected ? 1.6 : 1,
              ),
            ),
            child: Row(
              children: [
                Text(
                  PaymentMethod.icon(method),
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(width: 12),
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
                if (badge != null)
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accentLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badge!,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected ? AppColors.primary : AppColors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderSummary extends StatelessWidget {
  const _OrderSummary({required this.cart});

  final CartState cart;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _row('عدد المنتجات', '${cart.count}'),
          const Divider(height: 14),
          _row('المجموع', '${fmtPrice(cart.subtotal)} ج'),
          _row(
            'التوصيل',
            cart.freeDelivery ? 'مجاني 🎉' : '${fmtPrice(cart.deliveryFee)} ج',
          ),
          if (cart.savings > 0)
            _row('الخصم', '-${fmtPrice(cart.savings)} ج', accent: true),
          const Divider(height: 14),
          Row(
            children: [
              const Text(
                'الإجمالي',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                '${fmtPrice(cart.total)} ج',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool accent = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: accent ? AppColors.accent : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
