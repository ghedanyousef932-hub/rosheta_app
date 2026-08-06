class StorageKeys {
  StorageKeys._();

  static const cart = 'cart_v1';
  static const favorites = 'favorites_v1';
  static const orders = 'orders_v1';
  static const profile = 'profile_v1';
}

class AppConfig {
  AppConfig._();

  static const appName = 'روشتة';
  static const appTagline = 'صيدليتك في جيبك';

  /// ضع رقم الواتساب هنا (كود الدولة بدون + أو 00)
  static const whatsappNumber = '201000000000';

  /// رقم فودافون كاش للتحويل
  static const vodafoneCashNumber = '01000000000';

  /// اسم رقم فودافون كاش كما يظهر
  static const vodafoneCashName = 'صيدلية روشتة';

  static const deliveryFee = 25.0;
  static const freeDeliveryAbove = 300.0;

  /// ساعات عمل الفروع الافتراضية
  static const defaultHours = 'يعمل على مدار 24 ساعة';

  /// ---- Firebase (Cloud Firestore) ----
  /// املأ معرف مشروع Firebase والمفتاح العام (Web API Key) لتفعيل
  /// قراءة بيانات الأدوية من قاعدة Firestore بدل اللقطة المحلية.
  /// المشروع: console.firebase.google.com → إعدادات المشروع
  ///
  /// قواعد الأمان المقترحة للمزامنة من السكربت:
  ///   rules_version = '2';
  ///   service cloud.firestore {
  ///     match /databases/{database}/documents {
  ///       match /drugs/{doc} {
  ///         allow read: if true;          // قراءة التطبيق (بالمفتاح العام)
  ///         allow write: if request.auth != null; // كتابة السكربت (Auth email/password)
  ///       }
  ///     }
  ///   }
  static const firestoreProjectId = '';
  static const firestoreApiKey = '';
  static const drugsCollection = 'drugs';
}

class PaymentMethod {
  PaymentMethod._();

  static const whatsapp = 'whatsapp';
  static const vodafone = 'vodafone';
  static const card = 'card';

  static String label(String method) {
    switch (method) {
      case whatsapp:
        return 'الطلب عبر واتساب';
      case vodafone:
        return 'فودافون كاش';
      case card:
        return 'بطاقة بنكية';
      default:
        return method;
    }
  }

  static String icon(String method) {
    switch (method) {
      case whatsapp:
        return '💬';
      case vodafone:
        return '📱';
      case card:
        return '💳';
      default:
        return '🛒';
    }
  }
}

class OrderStatus {
  OrderStatus._();

  static const pending = 'pending';
  static const confirmed = 'confirmed';
  static const delivering = 'delivering';
  static const delivered = 'delivered';
  static const canceled = 'canceled';

  static String label(String status) {
    switch (status) {
      case pending:
        return 'بانتظار التأكيد';
      case confirmed:
        return 'تم التأكيد';
      case delivering:
        return 'قيد التوصيل';
      case delivered:
        return 'تم التوصيل';
      case canceled:
        return 'ملغي';
      default:
        return status;
    }
  }
}
