/// طبقة معالجة الدفع بالبطاقة.
///
/// هذه طبقة وهمية للعرض — يتم التحقق من صحة بيانات البطاقة محليًا ثم
/// محاكاة نجاح العملية. لربط بوابة حقيقية (Paymob / Fawry / Vodafone Cash API)
/// استبدل منطق [charge] بنداءات البوابة مع مفاتيح الـ merchant الخاصة بك.
class CardDetails {
  const CardDetails({
    required this.holder,
    required this.number,
    required this.expiry,
    required this.cvv,
  });

  final String holder;
  final String number;
  final String expiry;
  final String cvv;
}

class CardValidationException implements Exception {
  const CardValidationException(this.message);
  final String message;
}

class CardGateway {
  CardGateway._();

  static String? validate(CardDetails card) {
    final number = card.number.replaceAll(' ', '');
    final exp = card.expiry.trim();

    if (card.holder.trim().length < 3) {
      return 'اكتب اسم حامل البطاقة';
    }
    if (number.length < 15 || number.length > 16) {
      return 'رقم البطاقة غير صحيح';
    }
    if (!_luhn(number)) {
      return 'رقم البطاقة غير صحيح (فشل التحقق)';
    }
    final expMatch = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(exp);
    if (expMatch == null) {
      return 'صيغة تاريخ الانتهاء: MM/YY';
    }
    final mm = int.parse(expMatch.group(1)!);
    final yy = int.parse(expMatch.group(2)!);
    if (mm < 1 || mm > 12) {
      return 'شهر غير صحيح';
    }
    final now = DateTime.now();
    final expiry = DateTime(2000 + yy, mm);
    final current = DateTime(now.year, now.month);
    if (expiry.isBefore(current)) {
      return 'البطاقة منتهية الصلاحية';
    }
    if (card.cvv.trim().length < 3) {
      return 'الرمز السري غير مكتمل';
    }
    return null;
  }

  /// محاكاة معالجة الدفع — استبدلها بنداء بوابة حقيقية.
  static Future<String> charge(CardDetails card) async {
    final error = validate(card);
    if (error != null) throw CardValidationException(error);
    await Future.delayed(const Duration(milliseconds: 1500));
    return 'PC${DateTime.now().millisecondsSinceEpoch % 1000000000}';
  }

  static bool _luhn(String digits) {
    var sum = 0;
    var doubleDigit = false;
    for (var i = digits.length - 1; i >= 0; i--) {
      var d = int.parse(digits[i]);
      if (doubleDigit) {
        d *= 2;
        if (d > 9) d -= 9;
      }
      sum += d;
      doubleDigit = !doubleDigit;
    }
    return sum % 10 == 0;
  }
}
