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

  testWidgets('probe: مواضع وتصميم شاشة المنتج', (tester) async {
    await tester.pumpWidget(const RoshetaApp());
    await tester.pumpAndSettle();
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      if (tester.any(find.text('الأكثر مبيعًا'))) break;
    }
    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('الأقسام'),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('بانادول أدفانس أقراص').first);
    await tester.pumpAndSettle();

    final sc = find.byType(Scaffold);
    debugPrint('PROBE scaffold rect: ${tester.getRect(sc.last)}');
    final mq = MediaQuery.of(tester.element(sc.last));
    debugPrint('PROBE viewInsets: ${mq.viewInsets}');
    debugPrint('PROBE viewPadding: ${mq.viewPadding}');

    for (final label in ['الإجمالي', '12.5 ج', 'أضف للسلة', 'بانادول أدفانس أقراص']) {
      final f = find.text(label);
      debugPrint('PROBE "$label": ${f.evaluate().length} -> ${f.evaluate().isEmpty ? 'لا يوجد' : tester.getRect(f.first)}');
    }

    final nav = find.byType(NavigationBar);
    debugPrint('PROBE NavigationBar count: ${nav.evaluate().length}');

    final cvs = find.byType(CustomScrollView).first;
    final cvsBox = tester.renderObject(cvs) as RenderBox;
    debugPrint('PROBE cvs hasSize: ${cvsBox.hasSize}, constraints: ${cvsBox.constraints}');

    final addBtn = find.text('أضف للسلة');
    final btn = tester.widget<Text>(addBtn.first);
    debugPrint('PROBE addBtn text style: ${btn.style}');
  });
}
