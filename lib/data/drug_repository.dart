import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../core/constants.dart';
import 'drug_info.dart';

/// مصدر بيانات الأدوية:
/// 1) Cloud Firestore (عبر REST API) إن كانت إعدادات Firebase موجودة.
/// 2) لقطة محلية مرفقة داخل التطبيق (assets/data/drugs.json) كـ fallback.
/// ويدعم أيضًا بحثًا مباشرًا في openFDA أثناء التشغيل.
class DrugRepository {
  DrugRepository._();

  static const assetPath = 'assets/data/drugs.json';
  static const openFdaBase = 'https://api.fda.gov/drug/ndc.json';
  static const firestoreBase = 'https://firestore.googleapis.com/v1';

  static bool get firestoreConfigured =>
      AppConfig.firestoreProjectId.isNotEmpty &&
      AppConfig.firestoreApiKey.isNotEmpty;

  /// يجلب كل الأدوية: Firestore أولًا ثم اللقطة المحلية.
  static Future<List<DrugInfo>> getDrugs() async {
    if (firestoreConfigured) {
      try {
        final fromFirestore = await _readFromFirestore();
        if (fromFirestore != null && fromFirestore.isNotEmpty) {
          return fromFirestore;
        }
      } catch (_) {
        // لا نُسقط الدليل عند فشل الشبكة — نقع على اللقطة المحلية.
      }
    }
    return _readFromAsset();
  }

  static Future<List<DrugInfo>> _readFromAsset() async {
    final raw = await rootBundle.loadString(assetPath);
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final list = (data['drugs'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>()
        .map(DrugInfo.fromJson)
        .toList();
    return list;
  }

  static Future<List<DrugInfo>?> _readFromFirestore() async {
    final url = '$firestoreBase/projects/${AppConfig.firestoreProjectId}'
        '/databases/(default)/documents/${AppConfig.drugsCollection}'
        '?pageSize=1000&key=${AppConfig.firestoreApiKey}';
    final res = await http
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) return null;
    final docs = (jsonDecode(res.body)['documents'] as List<dynamic>? ?? []);
    return docs
        .map((d) => _fromFirestoreDoc(d as Map<String, dynamic>))
        .toList();
  }

  /// بحث مباشر في openFDA بلا تخزين.
  static Future<List<DrugInfo>> searchOnline(String query) async {
    final uri = Uri.parse(openFdaBase).replace(queryParameters: {
      'search': 'brand_name:$query OR generic_name:$query',
      'limit': '20',
    });
    final res = await http.get(uri).timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw Exception('openFDA غير متاح الآن (${res.statusCode})');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final results = (body['results'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final seen = <String>{};
    final drugs = <DrugInfo>[];
    for (final r in results) {
      final id = (r['product_ndc'] as String?)?.trim() ?? '';
      if (id.isEmpty || seen.contains(id)) continue;
      seen.add(id);
      final packages = (r['packaging'] as List<dynamic>? ?? []);
      drugs.add(DrugInfo(
        id: id,
        brand: r['brand_name'] as String? ?? '',
        generic: r['generic_name'] as String? ?? '',
        manufacturer: r['labeler_name'] as String?,
        dosageForm: r['dosage_form'] as String?,
        route: (r['route'] as List<dynamic>? ?? []).cast<String>(),
        ingredients: ((r['active_ingredients'] as List<dynamic>? ?? [])
                .cast<Map<String, dynamic>>()
                .map((ing) =>
                    '${ing['name']}${ing['strength'] != null ? ' (${ing['strength']})' : ''}')
                .toList()),
        marketing: r['marketing_category'] as String?,
        productType: r['product_type'] as String?,
        packages: packages.length,
        firstPackage: packages.isNotEmpty
            ? (packages.first as Map<String, dynamic>)['description'] as String?
            : null,
      ));
    }
    return drugs;
  }

  static DrugInfo _fromFirestoreDoc(Map<String, dynamic> doc) {
    final fields = (doc['fields'] as Map<String, dynamic>? ?? {});
    String? s(String key) {
      final v = fields[key];
      if (v is Map<String, dynamic>) return v['stringValue'] as String?;
      return null;
    }

    List<String> l(String key) {
      final v = fields[key];
      if (v is Map<String, dynamic> && v['arrayValue'] is Map<String, dynamic>) {
        final values =
            (v['arrayValue'] as Map<String, dynamic>)['values'] as List<dynamic>? ?? [];
        return values
            .map((e) => (e as Map<String, dynamic>)['stringValue'] as String? ?? '')
            .where((e) => e.isNotEmpty)
            .toList();
      }
      return const [];
    }

    int i(String key) {
      final v = fields[key];
      if (v is Map<String, dynamic>) {
        return int.tryParse(v['integerValue'] as String? ?? '') ?? 0;
      }
      return 0;
    }

    return DrugInfo(
      id: s('id') ?? '',
      brand: s('brand') ?? '',
      generic: s('generic') ?? '',
      manufacturer: s('manufacturer'),
      dosageForm: s('dosageForm'),
      route: l('route'),
      ingredients: l('ingredients'),
      marketing: s('marketing'),
      productType: s('productType'),
      packages: i('packages'),
      firstPackage: s('firstPackage'),
    );
  }
}
