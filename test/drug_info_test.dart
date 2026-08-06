import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rosheta_app/data/drug_info.dart';
import 'package:rosheta_app/data/drug_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('تحميل اللقطة المحلية من openFDA تحتوي على أدوية صالحة', () async {
    final drugs = await DrugRepository.getDrugs();
    expect(drugs.length, greaterThan(50));
    expect(drugs.any((d) => d.brand.isEmpty), isFalse);
    expect(drugs.any((d) => d.generic.isEmpty), isFalse);
    expect(drugs.every((d) => d.id.isNotEmpty), isTrue);
  });

  test('DrugInfo.fromJson يحول الحقول الأساسية', () {
    final drug = DrugInfo.fromJson(const {
      'id': '0135-7011',
      'brand': 'PANADOL Extra Strength',
      'generic': 'acetaminophen',
      'manufacturer': 'Haleon US Holdings LLC',
      'dosageForm': 'TABLET, FILM COATED',
      'route': ['ORAL'],
      'ingredients': ['ACETAMINOPHEN (500 mg/1)'],
      'productType': 'HUMAN OTC DRUG',
      'packages': 3,
    });
    expect(drug.id, '0135-7011');
    expect(drug.ingredients.first, 'ACETAMINOPHEN (500 mg/1)');
    expect(drug.isRx, isFalse);
    expect(drug.rxLabel, contains('بدون وصفة'));
  });

  test('تحديد الدواء الموصوف (Rx) من نوع المنتج', () {
    final rx = DrugInfo.fromJson(const {
      'id': 'x',
      'brand': 'Amoxil',
      'generic': 'amoxicillin',
      'productType': 'HUMAN PRESCRIPTION DRUG',
    });
    expect(rx.isRx, isTrue);
    expect(rx.rxLabel, 'بوصفة طبية');
  });

  test('اللقطة تحمل إخلاء المسؤولية ومصدر openFDA', () async {
    final raw = await rootBundle.loadString(DrugRepository.assetPath);
    final data = jsonDecode(raw) as Map<String, dynamic>;
    expect(data['source'], contains('openFDA'));
    expect(data['disclaimer'], contains('openFDA'));
    expect(data['count'], (data['drugs'] as List).length);
  });
}
