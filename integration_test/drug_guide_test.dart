import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:rosheta_app/main.dart';
import 'package:rosheta_app/screens/drug_encyclopedia_screen.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(const RoshetaApp());
    await tester.pumpAndSettle();
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      if (tester.any(find.text('الأكثر مبيعًا'))) return;
    }
    fail('الرئيسية مظهرتش');
  }

  testWidgets('دليل الأدوية: فتحه من الرئيسية وعرض أدوية حقيقية من openFDA', (tester) async {
    await pumpApp(tester);

    await tester.scrollUntilVisible(
      find.text('دليل الأدوية').first,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('دليل الأدوية').first);
    await tester.pumpAndSettle();

    expect(find.byType(DrugEncyclopediaScreen), findsOneWidget);

    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      if (tester.any(find.byType(CircularProgressIndicator)) == false) break;
    }

    expect(find.text('المصدر: من اللقطة المحلية المرفقة'), findsOneWidget);

    final firstBrand = find.textContaining(RegExp('Panadol|Advil|Amoxil|Nexium|Aspirin'));
    expect(firstBrand, findsWidgets);

    await tester.tap(firstBrand.first);
    await tester.pumpAndSettle();
    expect(find.text('بيانات الدواء'), findsOneWidget);
    expect(find.text('الشركة المصنعة'), findsOneWidget);
  });
}
