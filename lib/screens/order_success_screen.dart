import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../data/models.dart';
import 'orders_screen.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key, required this.order, this.sent = true});

  final Order order;

  /// هل نجح توصيل الطلب للصيدلية عبر واتساب (رسالة أو صورة روشتة)؟
  final bool sent;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutBack,
                builder: (context, value, child) {
                  return Transform.scale(scale: value, child: child);
                },
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.35),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 54,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'تم استلام طلبك! 🎉',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'رقم الطلب #${order.id}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 20),
              _PaymentInstructions(order: order, sent: sent),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const OrdersScreen()),
                  ),
                  icon: const Icon(Icons.receipt_long_outlined, size: 18),
                  label: const Text('متابعة الطلبات'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                  child: const Text('العودة للرئيسية'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentInstructions extends StatelessWidget {
  const _PaymentInstructions({required this.order, this.sent = true});

  final Order order;
  final bool sent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _row('الإجمالي', '${fmtPrice(order.total)} ج', bold: true),
          _row('طريقة الدفع', PaymentMethod.label(order.paymentMethod)),
          if (order.paymentRef != null)
            _row('مرجع الدفع', order.paymentRef!),
          const Divider(height: 18),
          ..._instructions(),
        ],
      ),
    );
  }

  List<Widget> _instructions() {
    switch (order.paymentMethod) {
      case PaymentMethod.whatsapp:
        if (!sent) {
          return [
            const _Step(
              emoji: '⚠️',
              text: 'ما قدرناش نفتح واتساب تلقائيًا — طلبك محفوظ في "طلباتي".',
            ),
            const _Step(
              emoji: '💬',
              text: 'من صفحة الطلبات اضغط زر واتساب لإرسال تفاصيل طلبك.',
            ),
            if (order.hasPrescription)
              const _Step(
                emoji: '📷',
                text: 'أرسل صورة الروشتة مع رسالة الطلب حتى نستطيع صرفه.',
              ),
            const _Step(
              emoji: '🛵',
              text: 'الصيدلي هيتواصل معاك للتأكيد والتوصيل.',
            ),
            const _Step(
              emoji: '💵',
              text: 'ادفع كاش عند الاستلام.',
            ),
          ];
        }
        return [
          const _Step(
            emoji: '💬',
            text: 'رسالة طلبك اتفتحت على واتساب — تأكد إنها اتسجلت.',
          ),
          if (order.hasPrescription)
            const _Step(
              emoji: '📷',
              text: 'صورة الروشتة اتبعتت مع رسالة الطلب للصيدلي.',
            ),
          const _Step(
            emoji: '🛵',
            text: 'الصيدلي هيتواصل معاك للتأكيد والتوصيل.',
          ),
          const _Step(
            emoji: '💵',
            text: 'ادفع كاش عند الاستلام.',
          ),
        ];
      case PaymentMethod.vodafone:
        return [
          const _Step(
            emoji: '📱',
            text: 'حوّل المبلغ على فودافون كاش رقم:',
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '${AppConfig.vodafoneCashNumber} (${AppConfig.vodafoneCashName})',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: AppColors.primary,
              ),
            ),
          ),
          const _Step(
            emoji: '🧾',
            text: 'اكتب رقم مرجع الدفع ده في واتساب:',
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              order.paymentRef ?? '',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: AppColors.accent,
              ),
            ),
          ),
          const _Step(
            emoji: '💬',
            text: 'تفاصيل طلبك اتبعتت للصيدلية عبر واتساب.',
          ),
          if (order.hasPrescription)
            const _Step(
              emoji: '📷',
              text: 'أرسل صورة الروشتة مع رسالة الطلب حتى نستطيع صرفه.',
            ),
          const _Step(
            emoji: '🛵',
            text: 'بعد التأكيد بيبدأ تجهيز وتوصيل طلبك.',
          ),
        ];
      case PaymentMethod.card:
        return const [
          _Step(
            emoji: 'ℹ️',
            text: 'الدفع بالبطاقة غير مفعل حاليًا — تواصل معنا عبر واتساب أو فودافون كاش.',
          ),
        ];
      default:
        return const [];
    }
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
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
              fontSize: bold ? 16 : 13,
              fontWeight: FontWeight.w800,
              color: bold ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.emoji, required this.text});

  final String emoji;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textPrimary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
