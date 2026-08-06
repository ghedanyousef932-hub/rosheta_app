import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rosheta_app/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(const RoshetaApp());
    await tester.pumpAndSettle();
    // انتظار ظهور الرئيسية بعد السبلايش
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      if (tester.any(find.text('الأكثر مبيعًا'))) return;
    }
    fail('الرئيسية مظهرتش بعد السبلايش');
  }

  Finder navTab(String label) => find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      );

  Future<void> openCatalog(WidgetTester tester) async {
    await tester.tap(navTab('الأقسام'));
    await tester.pumpAndSettle();
    expect(find.text('الأقسام والمنتجات'), findsOneWidget);
  }

  Future<void> addFirstProductToCart(WidgetTester tester) async {
    await tester.tap(find.text('بانادول أدفانس أقراص').first);
    await tester.pumpAndSettle();
    expect(find.text('أضف للسلة'), findsOneWidget);
    await tester.tap(find.text('أضف للسلة'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
  }

  Future<void> goToCart(WidgetTester tester) async {
    await tester.tap(navTab('السلة'));
    await tester.pumpAndSettle();
    expect(find.text('سلة التسوق'), findsOneWidget);
  }

  Future<void> fillDeliveryData(WidgetTester tester) async {
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'محمد أحمد');
    await tester.enterText(fields.at(1), '01012345678');
    await tester.enterText(fields.at(2), '15 شارع التحرير، الدقي، الجيزة');
    await tester.enterText(fields.at(3), 'يرجى الاتصال قبل الوصول');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  testWidgets('فلو كامل: منتج → سلة → فودافون كاش → نجاح → طلباتي', (tester) async {
    await pumpApp(tester);
    await openCatalog(tester);
    await addFirstProductToCart(tester);
    await goToCart(tester);

    expect(find.text('بانادول أدفانس أقراص'), findsWidgets);
    await tester.tap(find.text('متابعة الدفع'));
    await tester.pumpAndSettle();
    expect(find.text('إتمام الطلب'), findsOneWidget);

    await fillDeliveryData(tester);

    await tester.tap(find.text('فودافون كاش'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تأكيد الطلب'));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));

    expect(find.text('تم استلام طلبك! 🎉'), findsOneWidget);
    expect(find.text('طريقة الدفع'), findsOneWidget);

    await tester.tap(find.text('متابعة الطلبات'));
    await tester.pumpAndSettle();
    expect(find.text('طلباتي'), findsOneWidget);
    expect(find.textContaining('طلب #R'), findsOneWidget);
    expect(find.text('بانادول أدفانس أقراص'), findsOneWidget);
  });

  testWidgets('فلو البطاقة: رقم غلط → رسالة خطأ ثم رقم سليم → نجاح', (tester) async {
    await pumpApp(tester);
    await openCatalog(tester);
    await addFirstProductToCart(tester);
    await goToCart(tester);

    await tester.tap(find.text('متابعة الدفع'));
    await tester.pumpAndSettle();
    await fillDeliveryData(tester);

    await tester.tap(find.text('بطاقة بنكية'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تأكيد الطلب'));
    await tester.pumpAndSettle();

    // شيت البطاقة ظهر
    expect(find.text('الدفع بالبطاقة'), findsOneWidget);

    // رقم بطاقة خاطئ
    final fields = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.at(0), 'Ahmed Ali');
    await tester.enterText(fields.at(1), '4242424242424241');
    await tester.enterText(fields.at(2), '12/30');
    await tester.enterText(fields.at(3), '123');
    await tester.tap(find.text('ادفع الآن'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.textContaining('فشل التحقق'), findsOneWidget);

    // تصحيح الرقم
    await tester.enterText(fields.at(1), '4242424242424242');
    await tester.tap(find.text('ادفع الآن'));
    await tester.pumpAndSettle(const Duration(milliseconds: 2200));

    expect(find.text('تم استلام طلبك! 🎉'), findsOneWidget);
    expect(find.textContaining('مرجع الدفع'), findsOneWidget);
    expect(find.textContaining('PC'), findsOneWidget);
  });

  testWidgets('التحقق من الحقول الفارغة في إتمام الطلب', (tester) async {
    await pumpApp(tester);
    await openCatalog(tester);
    await addFirstProductToCart(tester);
    await goToCart(tester);
    await tester.tap(find.text('متابعة الدفع'));
    await tester.pumpAndSettle();

    // فاضية → رسالة خطأ
    await tester.tap(find.text('تأكيد الطلب'));
    await tester.pumpAndSettle();
    expect(find.textContaining('اكتب اسمك بالكامل'), findsOneWidget);
  });
}
