import 'package:equatable/equatable.dart';

/// معلومات دواء من قاعدة openFDA (إدارة الغذاء والدواء الأمريكية)
/// ويتم تخزينها ومزامنتها عبر Cloud Firestore أو اللقطة المحلية.
class DrugInfo extends Equatable {
  const DrugInfo({
    required this.id,
    required this.brand,
    required this.generic,
    this.manufacturer,
    this.dosageForm,
    this.route = const [],
    this.ingredients = const [],
    this.marketing,
    this.productType,
    this.packages = 0,
    this.firstPackage,
  });

  final String id;
  final String brand;
  final String generic;
  final String? manufacturer;
  final String? dosageForm;
  final List<String> route;
  final List<String> ingredients;
  final String? marketing;
  final String? productType;
  final int packages;
  final String? firstPackage;

  bool get isRx => productType?.contains('PRESCRIPTION') ?? false;

  String get rxLabel => isRx ? 'بوصفة طبية' : 'بدون وصفة طبية (OTC)';

  factory DrugInfo.fromJson(Map<String, dynamic> json) {
    return DrugInfo(
      id: json['id'] as String? ?? '',
      brand: json['brand'] as String? ?? '',
      generic: json['generic'] as String? ?? '',
      manufacturer: json['manufacturer'] as String?,
      dosageForm: json['dosageForm'] as String?,
      route: (json['route'] as List<dynamic>? ?? []).cast<String>(),
      ingredients: (json['ingredients'] as List<dynamic>? ?? []).cast<String>(),
      marketing: json['marketing'] as String?,
      productType: json['productType'] as String?,
      packages: json['packages'] as int? ?? 0,
      firstPackage: json['firstPackage'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'brand': brand,
      'generic': generic,
      'manufacturer': manufacturer,
      'dosageForm': dosageForm,
      'route': route,
      'ingredients': ingredients,
      'marketing': marketing,
      'productType': productType,
      'packages': packages,
      'firstPackage': firstPackage,
    };
  }

  @override
  List<Object?> get props => [
        id, brand, generic, manufacturer, dosageForm, route,
        ingredients, marketing, productType, packages, firstPackage,
      ];
}
