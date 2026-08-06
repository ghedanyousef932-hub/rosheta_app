import 'package:url_launcher/url_launcher.dart';

import '../core/constants.dart';
import 'models.dart';

/// طبقة الدفع والتواصل — افصل أي تغيير في الأرقام أو البوابات هنا.
class PaymentService {
  PaymentService._();

  static Future<bool> _launch(String url) async {
    final uri = Uri.parse(url);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return true;
      }
    } catch (_) {}
    return false;
  }

  /// فتح محادثة واتساب برسالة طلب جاهزة
  static Future<bool> openWhatsAppOrder(Order order) async {
    return _launch(
      'https://wa.me/${AppConfig.whatsappNumber}'
      '?text=${Uri.encodeComponent(buildOrderMessage(order))}',
    );
  }

  /// فتح محادثة واتساب مباشرة برسالة مخصصة
  static Future<bool> openWhatsAppText(String text) async {
    return _launch(
      'https://wa.me/${AppConfig.whatsappNumber}'
      '?text=${Uri.encodeComponent(text)}',
    );
  }

  /// الاتصال برقم (فروع/دعم)
  static Future<bool> call(String phone) async {
    return _launch('tel:$phone');
  }

  /// فتح الموقع على الخرائط
  static Future<bool> openMaps(double lat, double lng) async {
    final url = 'https://maps.apple.com/?q=$lat,$lng';
    return _launch(url);
  }

  /// بناء رسالة الطلب النهائية
  static String buildOrderMessage(Order order) {
    final buffer = StringBuffer();
    buffer.writeln('🏪 روشتة — طلب جديد');
    buffer.writeln('رقم الطلب: #${order.id}');
    buffer.writeln('─────────────────');
    for (final item in order.items) {
      buffer.writeln('• ${item.name}');
      buffer.writeln('  ${item.qty} × ${item.price} = ${_fmt(item.total)} ج');
    }
    buffer.writeln('─────────────────');
    buffer.writeln('المجموع: ${_fmt(order.subtotal)} ج');
    buffer.writeln(
      order.freeDelivery
          ? 'التوصيل: مجاني 🎉'
          : 'التوصيل: ${_fmt(order.deliveryFee)} ج',
    );
    buffer.writeln('الإجمالي: ${_fmt(order.total)} ج');
    buffer.writeln('─────────────────');
    buffer.writeln('الاسم: ${order.name}');
    buffer.writeln('الهاتف: ${order.phone}');
    buffer.writeln('العنوان: ${order.address}');
    if (order.notes.isNotEmpty) {
      buffer.writeln('ملاحظات: ${order.notes}');
    }
    buffer.writeln('طريقة الدفع: ${PaymentMethod.label(order.paymentMethod)}');
    buffer.writeln(
      order.hasPrescription ? '📷 روشتة طبية مرفقة مع الطلب' : '',
    );
    if (order.paymentRef != null) {
      buffer.writeln('مرجع الدفع: ${order.paymentRef}');
    }
    return buffer.toString().trim();
  }

  /// رقم مرجع للدفع (فودافون كاش)
  static String generatePaymentRef() {
    final ts = DateTime.now().millisecondsSinceEpoch;
    return 'RC${ts % 1000000000}';
  }

  static String _fmt(double v) {
    return v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);
  }
}
