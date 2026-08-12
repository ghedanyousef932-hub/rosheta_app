import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rosheta_app/main.dart';
import 'package:rosheta_app/screens/product_screen.dart';
import 'package:rosheta_app/data/catalog.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('شاشة المنتج: حجم الـ body والـ bottomBar', (tester) async {
    tester.view.physicalSize = const Size(402 * 3, 874 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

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
    debugPrint('WT scaffold: ${sc.evaluate().length}');
    final cvs = find.byType(CustomScrollView);
    debugPrint('WT cvs: ${cvs.evaluate().length}');
    if (cvs.evaluate().isNotEmpty) {
      debugPrint('WT cvs rect: ${tester.getRect(cvs.first)}');
      final box = tester.renderObject(cvs.first) as RenderBox;
      debugPrint('WT cvs constraints: ${box.constraints}');
    }
    final addBtn = find.text('أضف للسلة');
    if (addBtn.evaluate().isNotEmpty) {
      debugPrint('WT addBtn rect: ${tester.getRect(addBtn.first)}');
      final rows = find.ancestor(of: addBtn, matching: find.byType(Row));
      debugPrint('WT ancestor Rows: ${rows.evaluate().length}');
      for (var i = 0; i < rows.evaluate().length; i++) {
        debugPrint('WT Row[$i] rect: ${tester.getRect(rows.at(i))}');
      }
      final cols = find.ancestor(of: addBtn, matching: find.byType(Column));
      debugPrint('WT ancestor Columns: ${cols.evaluate().length}');
      for (var i = 0; i < cols.evaluate().length; i++) {
        debugPrint('WT Column[$i] rect: ${tester.getRect(cols.at(i))}');
      }
      final safeAreas = find.ancestor(of: addBtn, matching: find.byType(SafeArea));
      debugPrint('WT ancestor SafeAreas: ${safeAreas.evaluate().length}');
      for (var i = 0; i < safeAreas.evaluate().length; i++) {
        debugPrint('WT SafeArea[$i] rect: ${tester.getRect(safeAreas.at(i))}');
      }
      final texts = find.text('الإجمالي');
      if (texts.evaluate().isNotEmpty) {
        final rows2 = find.ancestor(of: texts, matching: find.byType(Row));
        debugPrint('WT rows above الإجمالي: ${rows2.evaluate().length}');
        for (var i = 0; i < rows2.evaluate().length; i++) {
          debugPrint('WT row2[$i] rect: ${tester.getRect(rows2.at(i))}');
        }
      }
    }
    final appbar = find.byType(SliverAppBar);
    debugPrint('WT sliverAppBar: ${appbar.evaluate().length}');
    final title = find.text('بانادول أدفانس أقراص');
    debugPrint('WT product title: ${title.evaluate().length}');
  });

  testWidgets('شاشة المنتج مباشرة (بدون سبلاش) — نفس الفحص', (tester) async {
    tester.view.physicalSize = const Size(402 * 3, 874 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: ProductScreen(product: Catalog.productById('p1')),
    ));
    await tester.pumpAndSettle();

    final cvs = find.byType(CustomScrollView);
    debugPrint('WT2 cvs rect: ${tester.getRect(cvs.first)}');
    final box = tester.renderObject(cvs.first) as RenderBox;
    debugPrint('WT2 cvs constraints: ${box.constraints}');
    final addBtn = find.text('أضف للسلة');
    debugPrint('WT2 addBtn rect: ${tester.getRect(addBtn.first)}');
    final appbar = find.byType(SliverAppBar);
    debugPrint('WT2 sliverAppBar: ${appbar.evaluate().length}');
  });
}
