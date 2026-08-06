import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// سكربت جلب بيانات الأدوية من openFDA وتخزينها:
///  1) نسخة محلية في assets/data/drugs.json (بدون أي إعدادات)
///  2) اختياري: رفعها إلى Cloud Firestore عبر REST API
///
/// الاستخدام:
///   dart run tool/sync_openfda.dart                                   # ينشئ اللقطة المحلية فقط
///   dart run tool/sync_openfda.dart --firestore PROJECT_ID API_KEY     # يرفع إلى Firestore
///
/// عند الرفع إلى Firestore يتم تسجيل الدخول بحساب Firebase Auth (email/password)
/// عبر متغيرات البيئة: FDA_FS_EMAIL و FDA_FS_PASSWORD
const openFdaBase = 'https://api.fda.gov/drug/ndc.json';
const firestoreBase = 'https://firestore.googleapis.com/v1';
const identityToolkitBase = 'https://identitytoolkit.googleapis.com/v1';

/// أسماء تجارية معروفة (متوفرة في السوق المصري ومعتمدة في قوائم FDA)
const keywords = <String>[
  'Panadol', 'Tylenol', 'Advil', 'Nurofen', 'Aspirin', 'Voltaren',
  'Ponstan', 'Buscopan', 'Amoxil', 'Augmentin', 'Flagyl', 'Zithromax',
  'Keflex', 'Cipro', 'Bactrim', 'Amoxicillin', 'Azithromycin',
  'Telfast', 'Claritin', 'Zyrtec', 'Aerius', 'Xyzal', 'Zaditen',
  'Coldrex', 'Sudafed', 'Mucinex', 'Robitussin', 'Lemsip',
  'Nexium', 'Gaviscon', 'Maalox', 'Pepcid', 'Zantac', 'Imodium',
  'Norvasc', 'Lipitor', 'Atorvastatin', 'Concor', 'Cozaar', 'Plavix',
  'Glucophage', 'Metformin', 'Januvia', 'Lantus',
  'Centrum', 'Berocca', 'Elevit', 'Caltrate', 'Vitamin D3', 'Vitamin C',
  'CeraVe', 'Differin', 'Nizoral', 'Bactroban', 'Eucerin',
  'Otrivin', 'Flonase', 'Rhinocort', 'Delsym', 'Panadol Extra',
];

const fdaDisclaimer =
    'Do not rely on openFDA to make decisions regarding medical care. '
    'Data is provided as-is from the U.S. FDA openFDA database.';

Future<void> main(List<String> args) async {
  final firestoreMode = args.contains('--firestore');
  final project = args.isNotEmpty ? args[args.length - 2] : null;
  final apiKey = args.isNotEmpty ? args.last : null;
  final useFirestore = firestoreMode && project != null && apiKey != null;

  stdout.writeln('جاري جلب البيانات من openFDA...');
  final drugs = <Map<String, dynamic>>[];
  final seen = <String>{};

  for (var i = 0; i < keywords.length; i++) {
    final kw = keywords[i];
    try {
      final uri = Uri.parse(openFdaBase).replace(queryParameters: {
        'search': 'brand_name:$kw',
        'limit': '3',
      });
      final res = await http.get(uri).timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) {
        stdout.writeln('  [${i + 1}/${keywords.length}] $kw -> ${res.statusCode}');
        await Future<void>.delayed(const Duration(milliseconds: 200));
        continue;
      }
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final results = (body['results'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
      for (final r in results) {
        final id = (r['product_ndc'] as String?)?.trim();
        if (id == null || id.isEmpty || seen.contains(id)) continue;
        seen.add(id);
        final packages = (r['packaging'] as List<dynamic>? ?? []);
        drugs.add({
          'id': id,
          'brand': r['brand_name'],
          'generic': r['generic_name'],
          'manufacturer': r['labeler_name'],
          'dosageForm': r['dosage_form'],
          'route': (r['route'] as List<dynamic>? ?? []).cast<String>(),
          'ingredients': ((r['active_ingredients'] as List<dynamic>? ?? [])
                  .cast<Map<String, dynamic>>()
                  .map((ing) =>
                      '${ing['name']}${ing['strength'] != null ? ' (${ing['strength']})' : ''}')
                  .toList()),
          'marketing': r['marketing_category'],
          'productType': r['product_type'],
          'packages': packages.length,
          'firstPackage': packages.isNotEmpty
              ? (packages.first as Map<String, dynamic>)['description']
              : null,
        });
      }
      stdout.writeln('  [${i + 1}/${keywords.length}] $kw -> ${results.length} نتيجة');
    } catch (e) {
      stdout.writeln('  [${i + 1}/${keywords.length}] $kw -> خطأ: $e');
    }
    await Future<void>.delayed(const Duration(milliseconds: 150));
  }

  drugs.sort((a, b) => (a['brand'] as String).compareTo(b['brand'] as String));
  final snapshot = <String, dynamic>{
    'source': 'openFDA (drug/ndc.json)',
    'fetched_at': DateTime.now().toIso8601String(),
    'disclaimer': fdaDisclaimer,
    'count': drugs.length,
    'drugs': drugs,
  };

  final file = File('assets/data/drugs.json');
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(snapshot));
  stdout.writeln('\nاللقطة المحلية جاهزة: ${file.path} (${drugs.length} دواء)');

  if (useFirestore) {
    await _pushToFirestore(project, apiKey, drugs);
  }
}

Future<void> _pushToFirestore(String project, String apiKey, List<Map<String, dynamic>> drugs) async {
  final email = Platform.environment['FDA_FS_EMAIL'];
  final password = Platform.environment['FDA_FS_PASSWORD'];
  if (email == null || password == null) {
    stderr.writeln('لم يتم ضبط FDA_FS_EMAIL / FDA_FS_PASSWORD لتسجيل الدخول إلى Firebase.');
    exitCode = 1;
    return;
  }

  stdout.writeln('تسجيل الدخول إلى Firebase Auth...');
  final signIn = await http.post(
    Uri.parse('$identityToolkitBase/accounts:signInWithPassword?key=$apiKey'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'email': email, 'password': password, 'returnSecureToken': true}),
  ).timeout(const Duration(seconds: 30));
  if (signIn.statusCode != 200) {
    stderr.writeln('فشل تسجيل الدخول: ${signIn.body}');
    exitCode = 1;
    return;
  }
  final idToken = (jsonDecode(signIn.body) as Map<String, dynamic>)['idToken'] as String;
  final headers = {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $idToken',
  };

  var ok = 0;
  var failed = 0;
  for (final drug in drugs) {
    final id = Uri.encodeComponent(drug['id'] as String);
    final fieldPaths = drug.keys.map((k) => 'updateMask.fieldPaths=$k').join('&');
    final url = '$firestoreBase/projects/$project/databases/(default)/documents/drugs/$id?$fieldPaths&key=$apiKey';
    final body = {
      'fields': {
        for (final entry in drug.entries)
          entry.key: _toFirestoreValue(entry.value),
      },
    };
    try {
      final res = await http.patch(Uri.parse(url), headers: headers, body: jsonEncode(body))
          .timeout(const Duration(seconds: 30));
      if (res.statusCode == 200) {
        ok++;
      } else {
        failed++;
        stderr.writeln('  فشل ${drug['id']}: ${res.statusCode} ${res.body}');
      }
    } catch (e) {
      failed++;
      stderr.writeln('  خطأ ${drug['id']}: $e');
    }
  }
  stdout.writeln('الرفع إلى Firestore انتهى: $ok نجح، $failed فشل (collection: drugs)');
}

Map<String, dynamic> _toFirestoreValue(dynamic value) {
  if (value is String) return {'stringValue': value};
  if (value is int) return {'integerValue': '$value'};
  if (value is bool) return {'booleanValue': value};
  if (value is List) return {'arrayValue': {'values': value.map(_toFirestoreValue).toList()}};
  return {'nullValue': null};
}
